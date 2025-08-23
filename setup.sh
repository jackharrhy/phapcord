#!/bin/bash

set -e

echo "Setting up phapcord dependencies..."

# Download sodium-compat.phar if it doesn't exist
if [ ! -f "sodium-compat.phar" ]; then
    echo "Downloading sodium-compat.phar..."
    curl -L -o sodium-compat.phar "https://github.com/paragonie/sodium_compat/releases/download/v1.21.0/sodium-compat.phar"
    echo "✅ Downloaded sodium-compat.phar"
else
    echo "✅ sodium-compat.phar already exists"
fi

echo "✅ Setup completed successfully!"
