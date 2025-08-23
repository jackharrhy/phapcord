#!/bin/bash

set -e

if [ -f ".env" ]; then
    echo "Loading environment variables from .env file..."
    export $(grep -v '^#' .env | xargs)
fi

if [ -z "$DISCORD_BOT_TOKEN" ]; then
    echo "Error: DISCORD_BOT_TOKEN environment variable is required"
    echo "Set it in .env file or as environment variable"
    exit 1
fi

if [ -z "$DISCORD_APPLICATION_ID" ]; then
    echo "Error: DISCORD_APPLICATION_ID environment variable is required"
    echo "Set it in .env file or as environment variable"
    exit 1
fi

GUILD_ID=""
ENDPOINT_TYPE="global"

while [[ $# -gt 0 ]]; do
    case $1 in
        -g|--guild)
            GUILD_ID="$2"
            ENDPOINT_TYPE="guild"
            shift 2
            ;;
        -h|--help)
            echo "Usage: $0 [OPTIONS]"
            echo "Upload Discord slash commands from commands.json"
            echo ""
            echo "Options:"
            echo "  -g, --guild GUILD_ID    Upload to specific guild (faster for testing)"
            echo "  -h, --help              Show this help message"
            echo ""
            echo "Environment variables required:"
            echo "  DISCORD_BOT_TOKEN       Your bot token"
            echo "  DISCORD_APPLICATION_ID  Your application ID"
            echo ""
            echo "Environment variables can be set in .env file or as shell variables"
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            echo "Use -h or --help for usage information"
            exit 1
            ;;
    esac
done

if [ ! -f "commands.json" ]; then
    echo "Error: commands.json file not found"
    exit 1
fi

if [ "$ENDPOINT_TYPE" = "guild" ]; then
    if [ -z "$GUILD_ID" ]; then
        echo "Error: Guild ID is required when using -g/--guild option"
        exit 1
    fi
    DISCORD_API_URL="https://discord.com/api/v10/applications/$DISCORD_APPLICATION_ID/guilds/$GUILD_ID/commands"
    echo "Uploading commands to guild $GUILD_ID..."
else
    DISCORD_API_URL="https://discord.com/api/v10/applications/$DISCORD_APPLICATION_ID/commands"
    echo "Uploading global commands (may take up to 1 hour to propagate)..."
fi

response=$(curl -s -w "\n%{http_code}" \
    -X PUT \
    -H "Authorization: Bot $DISCORD_BOT_TOKEN" \
    -H "Content-Type: application/json" \
    -d @commands.json \
    "$DISCORD_API_URL")

http_code=$(echo "$response" | tail -n1)
body=$(echo "$response" | head -n -1)

if [ "$http_code" -eq 200 ]; then
    echo "✅ Commands uploaded successfully!"
    echo "Response: $body"
else
    echo "❌ Failed to upload commands (HTTP $http_code)"
    echo "Response: $body"
    exit 1
fi
