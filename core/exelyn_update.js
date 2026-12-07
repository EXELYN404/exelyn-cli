'use strict';

const { execSync } = require('child_process');
const path = require('path');
const fs = require('fs');

const PROJECT_ROOT = path.join(__dirname, '..');
const VERSION_FILE = path.join(PROJECT_ROOT, '.version');

// EXELYN CLI hanya menarik update dari repositori resminya sendiri.
const UPSTREAM_URL = 'https://github.com/EXELYN404/exelyn-cli.git';
const UPSTREAM_BRANCH = 'main';

function getVersion() {
  try {
    return fs.readFileSync(VERSION_FILE, 'utf8').trim();
  } catch {
    return 'dev';
  }
}

function ensureRemote() {
  try {
    const current = execSync('git remote get-url origin', {
      cwd: PROJECT_ROOT,
      encoding: 'utf8',
      timeout: 10000,
    }).trim();
    if (!current.includes('EXELYN404/exelyn-cli')) {
      execSync(`git remote set-url origin ${UPSTREAM_URL}`, {
        cwd: PROJECT_ROOT,
        timeout: 10000,
      });
    }
  } catch {
    execSync(`git remote add origin ${UPSTREAM_URL}`, {
      cwd: PROJECT_ROOT,
      timeout: 10000,
    });
  }
}

function checkForUpdates() {
  try {
    ensureRemote();
    console.log('[UPDATE] Checking for updates...');
    execSync(`git fetch origin ${UPSTREAM_BRANCH} 2>&1`, {
      cwd: PROJECT_ROOT,
      timeout: 15000,
    });

    const local = execSync('git rev-parse HEAD', {
      cwd: PROJECT_ROOT,
      encoding: 'utf8',
    }).trim();
    const remote = execSync(`git rev-parse origin/${UPSTREAM_BRANCH}`, {
      cwd: PROJECT_ROOT,
      encoding: 'utf8',
    }).trim();
    // Hanya tawarkan update kalau remote benar-benar punya commit baru.
    const behind = Number(
      execSync(`git rev-list --count HEAD..origin/${UPSTREAM_BRANCH}`, {
        cwd: PROJECT_ROOT,
        encoding: 'utf8',
      }).trim()
    );

    if (behind > 0) {
      console.log('[UPDATE] New version available!');
      return {
        updateAvailable: true,
        local: local.slice(0, 8),
        remote: remote.slice(0, 8),
      };
    }

    return { updateAvailable: false };
  } catch (e) {
    return { updateAvailable: false, error: e.message };
  }
}

function applyUpdate() {
  try {
    ensureRemote();
    console.log('[UPDATE] Downloading update...');
    execSync(`git pull origin ${UPSTREAM_BRANCH} 2>&1`, {
      cwd: PROJECT_ROOT,
      timeout: 30000,
    });

    console.log('[UPDATE] Installing dependencies...');
    execSync('npm install --no-audit --no-fund 2>&1', {
      cwd: PROJECT_ROOT,
      timeout: 60000,
    });

    const newVersion = getVersion();
    console.log('[UPDATE] Updated to version:', newVersion);

    return { success: true, version: newVersion };
  } catch (e) {
    return { success: false, error: e.message };
  }
}

function getChangelog() {
  try {
    const log = execSync('git log --oneline -5', {
      cwd: PROJECT_ROOT,
      encoding: 'utf8',
    });
    return log.split('\n').filter(Boolean).join('\n');
  } catch {
    return 'Changelog not available';
  }
}

module.exports = {
  getVersion,
  checkForUpdates,
  applyUpdate,
  getChangelog,
  UPSTREAM_URL,
  UPSTREAM_BRANCH,
};
