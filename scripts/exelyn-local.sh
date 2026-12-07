#!/data/data/com.termux/files/usr/bin/bash
# exelyn-local — on-device Exelyn-0.7B runtime manager.
#
# Downloads the Q4_K_M GGUF on first use, starts llama-server with a 2 GB-safe
# profile, and stops it when OpenCode exits. Designed for Termux; no browser,
# no external app, no cloud round-trip.
set -euo pipefail

PREFIX="${PREFIX:-/data/data/com.termux/files/usr}"
MODEL_DIR="${EXELYN_MODEL_DIR:-$HOME/.exelyn/models}"
MODEL="$MODEL_DIR/exelyn-0.7b-q4_k_m.gguf"
RUN_DIR="${EXELYN_RUN_DIR:-$HOME/.exelyn/run}"
PID_FILE="$RUN_DIR/llama-server.pid"
LOG_FILE="$RUN_DIR/llama-server.log"
HOST="${EXELYN_LOCAL_HOST:-127.0.0.1}"
PORT="${EXELYN_LOCAL_PORT:-18080}"
CTX="${EXELYN_LOCAL_CTX:-2048}"
THREADS="${EXELYN_LOCAL_THREADS:-4}"
NPREDICT="${EXELYN_LOCAL_NPREDICT:-512}"
MODEL_ID="${EXELYN_LOCAL_MODEL_ID:-exelyn-0.7b}"
# Qwen's official GGUF repo publishes Q8_0 only; this is the direct Q4_K_M
# artifact from the community mirror used by the Termux build.
MODEL_URL="${EXELYN_MODEL_URL:-https://huggingface.co/unsloth/Qwen3-0.6B-GGUF/resolve/main/Qwen3-0.6B-Q4_K_M.gguf?download=true}"
# Exact byte count of the pinned Q4_K_M artifact; set to 0 when overriding the
# URL with a file that has a different size.
EXPECTED_BYTES="${EXELYN_MODEL_BYTES:-396705472}"
MIN_BYTES="${EXELYN_MODEL_MIN_BYTES:-300000000}"
MODEL_SHA256="${EXELYN_MODEL_SHA256-ac2d97712095a558e31573f62f466a3f9d93990898b0ec79d7c974c1780d524a}"

log() { printf '[exelyn-local] %s\n' "$*" >&2; }
die() { log "$*"; exit 1; }

have() { command -v "$1" >/dev/null 2>&1; }

llama_server() {
        if have llama-server; then command -v llama-server; return; fi
        if [ -x "$PREFIX/bin/llama-server" ]; then printf '%s\n' "$PREFIX/bin/llama-server"; return; fi
        return 1
}

ensure_deps() {
        local need=0
        have curl || need=1
        llama_server >/dev/null || need=1
        if [ "$need" -eq 1 ]; then
                if have pkg; then
                        log "installing llama-cpp and curl via pkg..."
                        pkg install -y llama-cpp curl
                else
                        die "llama-server/curl missing; install them with: pkg install llama-cpp curl"
                fi
        fi
        have curl || die "curl is required"
        llama_server >/dev/null || die "llama-server not found after pkg install (expected from llama-cpp)"
}

size_ok() {
        local size="$1"
        [ "$size" -ge "$MIN_BYTES" ] || return 1
        [ "$EXPECTED_BYTES" -eq 0 ] || [ "$size" -eq "$EXPECTED_BYTES" ]
}

model_ok() {
        [ -s "$MODEL" ] || return 1
        size_ok "$(wc -c < "$MODEL" | tr -d ' ')"
}

model_ok_for_part() {
        [ -s "$MODEL.part" ] || return 1
        size_ok "$(wc -c < "$MODEL.part" | tr -d ' ')"
}

ensure_model() {
        mkdir -p "$MODEL_DIR"
        if model_ok; then return 0; fi
        log "downloading Exelyn-0.7B Q4_K_M (~397 MB) to $MODEL"
        if ! curl -L --fail --retry 3 --retry-delay 2 --progress-bar -C - -o "$MODEL.part" "$MODEL_URL"; then
                log "resume failed; retrying from the beginning"
                rm -f "$MODEL.part"
                curl -L --fail --retry 3 --retry-delay 2 --progress-bar -o "$MODEL.part" "$MODEL_URL"
        fi
        if ! model_ok_for_part; then
                rm -f "$MODEL.part"
                die "download incomplete or wrong size; check network and retry"
        fi
        if [ -n "$MODEL_SHA256" ] && have sha256sum; then
                if ! printf '%s  %s\n' "$MODEL_SHA256" "$MODEL.part" | sha256sum -c - >/dev/null 2>&1; then
                        rm -f "$MODEL.part"
                        die "checksum mismatch; delete the partial file and retry"
                fi
        fi
        mv -f "$MODEL.part" "$MODEL"
        log "model ready: $MODEL"
}

pid_alive() {
        [ -f "$PID_FILE" ] || return 1
        local pid
        pid="$(cat "$PID_FILE" 2>/dev/null || true)"
        [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null
}

healthy() {
        curl -fsS --max-time 2 "http://$HOST:$PORT/health" >/dev/null 2>&1
}

wait_health() {
        local i
        for i in $(seq 1 240); do
                healthy && return 0
                pid_alive || return 1
                sleep 0.5
        done
        return 1
}

start_server() {
        ensure_deps
        ensure_model
        if healthy; then
                log "llama-server already healthy on $HOST:$PORT"
                return 0
        fi
        if pid_alive; then
                log "waiting for existing llama-server..."
                wait_health || { log "existing server did not become healthy"; stop_server; }
                healthy && return 0
        fi

        local bin args=() help
        bin="$(llama_server)" || die "llama-server not found"
        mkdir -p "$RUN_DIR"
        help="$("$bin" --help 2>&1 || true)"
        args=(--model "$MODEL" --host "$HOST" --port "$PORT" --ctx-size "$CTX" --threads "$THREADS" --n-predict "$NPREDICT" --parallel 1)
        grep -q -- '--jinja' <<<"$help" && args+=(--jinja)
        grep -q -- '--threads-batch' <<<"$help" && args+=(--threads-batch "$THREADS")
        grep -q -- '--batch-size' <<<"$help" && args+=(--batch-size 256)
        grep -q -- '--ubatch-size' <<<"$help" && args+=(--ubatch-size 256)
        grep -q -- '--no-warmup' <<<"$help" && args+=(--no-warmup)
        grep -q -- '--no-webui' <<<"$help" && args+=(--no-webui)
        grep -q -- '--alias' <<<"$help" && args+=(--alias "$MODEL_ID")
        # mlock is deliberately OFF: omitting --mlock leaves pages reclaimable
        # under Android's Low Memory Killer instead of pinning ~400 MB.

        log "starting llama-server ($MODEL_ID, ctx=$CTX, threads=$THREADS, mlock=off)"
        nohup "$bin" "${args[@]}" >"$LOG_FILE" 2>&1 &
        echo "$!" >"$PID_FILE"
        if ! wait_health; then
                log "llama-server failed to become healthy; last log lines:"
                tail -n 30 "$LOG_FILE" >&2 || true
                stop_server
                return 1
        fi
        log "llama-server ready: http://$HOST:$PORT/v1"
}

stop_server() {
        local pid
        if [ ! -f "$PID_FILE" ]; then return 0; fi
        pid="$(cat "$PID_FILE" 2>/dev/null || true)"
        if [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null; then
                kill "$pid" 2>/dev/null || true
                local i
                for i in $(seq 1 50); do
                        kill -0 "$pid" 2>/dev/null || break
                        sleep 0.1
                done
                kill -0 "$pid" 2>/dev/null && kill -9 "$pid" 2>/dev/null || true
                log "stopped llama-server (pid $pid)"
        fi
        rm -f "$PID_FILE"
}

status_server() {
        printf 'model=%s\n' "$MODEL"
        printf 'endpoint=http://%s:%s/v1\n' "$HOST" "$PORT"
        if healthy; then printf 'server=running\n'; else printf 'server=stopped\n'; fi
        if pid_alive; then printf 'pid=%s\n' "$(cat "$PID_FILE")"; fi
}

local_is_default() {
        local f m
        for f in "$HOME/.config/opencode/opencode.json" "$HOME/.config/opencode/opencode.jsonc" \
                 "$PREFIX/etc/opencode/opencode.json" "$PREFIX/etc/opencode/opencode.jsonc"; do
                [ -f "$f" ] || continue
                m="$(grep -oE '"model"[[:space:]]*:[[:space:]]*"[^"]+"' "$f" 2>/dev/null | head -n1 | sed -E 's/.*"([^"]+)"$/\1/')"
                if [ -n "$m" ]; then
                        case "$m" in exelyn-local/*) return 0 ;; *) return 1 ;; esac
                fi
        done
        return 1
}

prepare() {
        case "${EXELYN_LOCAL_AUTOSTART:-auto}" in
                0|false|no) return 0 ;;
                1|true|yes) ;;
                *) local_is_default || return 0 ;;
        esac
        ensure_deps
        ensure_model
}

case "${1:-}" in
        prepare) prepare ;;
        install) ensure_deps; ensure_model ;;
        start) start_server ;;
        stop) stop_server ;;
        restart) stop_server; start_server ;;
        status) status_server ;;
        path) printf '%s\n' "$MODEL" ;;
        run)
                shift
                [ "$#" -gt 0 ] || die "run requires a command"
                start_server
                trap 'stop_server' EXIT INT TERM HUP
                "$@"
                ;;
        ""|-h|--help|help)
                cat <<'USAGE'
Usage: exelyn-local <command>

  prepare   download the model only when Exelyn-0.7B is the configured default
  install   install llama-cpp/curl and download the model now
  start     start llama-server (2 GB profile) and wait for /health
  stop      stop llama-server and release its RAM
  restart   stop then start
  status    show model path, endpoint and server state
  path      print the model file path

Environment:
  EXELYN_LOCAL_AUTOSTART=0|1|auto   (default auto)
  EXELYN_MODEL_URL=...              override the direct GGUF URL
  EXELYN_MODEL_BYTES=...            expected size (0 to skip)
  EXELYN_MODEL_SHA256=...           expected hash (empty to skip)
  EXELYN_LOCAL_CTX=2048             context size
  EXELYN_LOCAL_THREADS=4            CPU threads
  EXELYN_LOCAL_PORT=18080           local OpenAI-compatible port
USAGE
                ;;
        *) die "unknown command: $1" ;;
esac
