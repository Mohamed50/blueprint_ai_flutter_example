#!/bin/bash

# Script to set API environment (staging vs production)
# Usage: ./scripts/set_environment.sh staging|production

set -e

ENVIRONMENT=$1
API_CONFIG_FILE="lib/src/data/config/api_config.dart"

if [ -z "$ENVIRONMENT" ]; then
    echo "❌ Error: Environment not specified"
    echo "Usage: ./scripts/set_environment.sh staging|production"
    exit 1
fi

if [ ! -f "$API_CONFIG_FILE" ]; then
    echo "❌ Error: API config file not found at $API_CONFIG_FILE"
    exit 1
fi

echo "🔧 Setting environment to: $ENVIRONMENT"

if [ "$ENVIRONMENT" = "staging" ]; then
    # Set isDEV = true for staging
    sed -i '' 's/static const bool isDEV = false;/static const bool isDEV = true;/g' "$API_CONFIG_FILE"
    echo "✅ Environment set to STAGING"
    echo "   API: https://app-8935e75a-29b3-41b5-87a3-70f5add08322.cleverapps.io/api-admin"
    echo "   WebSocket: wss://ws-staging.opaala.menu/socket/websocket"
elif [ "$ENVIRONMENT" = "production" ]; then
    # Set isDEV = false for production
    sed -i '' 's/static const bool isDEV = true;/static const bool isDEV = false;/g' "$API_CONFIG_FILE"
    echo "✅ Environment set to PRODUCTION"
    echo "   API: https://admin-api.opaala.menu/api-admin"
    echo "   WebSocket: wss://ws.opaala.menu/socket/websocket"
else
    echo "❌ Error: Invalid environment '$ENVIRONMENT'"
    echo "Valid options: staging, production"
    exit 1
fi

# Show current configuration
echo ""
echo "📝 Current configuration:"
grep "static const bool isDEV" "$API_CONFIG_FILE"
