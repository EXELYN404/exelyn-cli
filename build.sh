#!/bin/bash
echo "📦 Compiling EXELYN CLI ke single binary..."

# Cek dependencies
command -v node >/dev/null 2>&1 || { echo "Node.js required!"; exit 1; }

# Install pkg globally
npm install -g pkg 2>/dev/null || npm install --save-dev pkg

# Compile
npx pkg . --targets node18-linux-arm64 --output bin/exelyn

if [ -f bin/exelyn ]; then
    chmod +x bin/exelyn
    echo "✅ Single binary created: bin/exelyn"
    echo "   Size: $(du -h bin/exelyn | cut -f1)"
    echo "   Run: ./bin/exelyn"
else
    echo "❌ Compilation failed"
fi
