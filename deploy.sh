#!/bin/bash

set -e

if [ -f ".env" ]; then
    echo "Loading environment variables from .env file..."
    export $(grep -v '^#' .env | xargs)
fi

if [ -z "$DISCORD_PUBLIC_KEY" ]; then
    echo "Error: DISCORD_PUBLIC_KEY environment variable is required"
    echo "Set it in .env file or as environment variable"
    exit 1
fi

echo "Creating deployment copy..."

cp phapcord.php index.php

echo "Replacing environment variable with actual key..."

sed -i.bak "s/getenv('DISCORD_PUBLIC_KEY')/'$DISCORD_PUBLIC_KEY'/g" index.php

rm index.php.bak

echo "Ensuring sodium-compat.phar exists locally..."

if [ ! -f "sodium-compat.phar" ]; then
    echo "Running setup to download sodium-compat.phar..."
    ./setup.sh
fi

echo "Deploying to server..."

# Copy index.php and sodium-compat.phar to the server
scp index.php jaharrhy@garfield.cs.mun.ca:~/.www/phap/bot/index.php
scp sodium-compat.phar jaharrhy@garfield.cs.mun.ca:~/.www/phap/bot/sodium-compat.phar

echo "Setting file permissions..."

ssh jaharrhy@garfield.cs.mun.ca "chmod 755 ~/.www/phap/bot/index.php"

echo "✅ Deployment completed successfully!"
echo "Bot deployed to: jaharrhy@garfield.cs.mun.ca:~/.www/phap/bot/index.php"

rm index.php
echo "Cleaned up local index.php file"
