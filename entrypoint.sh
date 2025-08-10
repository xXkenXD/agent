#!/bin/sh

# This script waits for the ngrok tunnel to be established and fetches its public URL.
# It then sets this URL as an environment variable for n8n before starting n8n.

# The hostname 'ngrok' refers to the ngrok service defined in docker-compose.yml.
NGROK_API_HOST="http://localhost:4040"
NGROK_URL=""

echo "Waiting for ngrok tunnel to be established..."

# Loop until ngrok's API is reachable and returns tunnel information
while [ -z "$NGROK_URL" ]; do
  # Attempt to fetch tunnels from ngrok's API
  TUNNELS_JSON=$(curl -s ${NGROK_API_HOST}/api/tunnels)

  # Check if curl command was successful and returned non-empty JSON
  if [ $? -eq 0 ] && [ -n "$TUNNELS_JSON" ]; then
    # Use jq to extract the public_url of the first HTTP tunnel
    # We look for "http" protocol as WhatsApp uses HTTPS, which ngrok provides over HTTP tunnel.
    NGROK_URL=$(echo "$TUNNELS_JSON" | jq -r '.tunnels[] | select(.proto=="https") | .public_url' | head -n 1)
  fi

  # If URL is still empty, wait and retry
  if [ -z "$NGROK_URL" ]; then
    echo "ngrok tunnel not yet available, retrying in 5 seconds..."
    sleep 5
  fi
done

echo "ngrok public URL fetched: $NGROK_URL"

# Set the fetched URL as an environment variable that n8n can use
# n8n typically uses WEBHOOK_URL for its public accessible URL.
export WEBHOOK_URL="$NGROK_URL"

echo "Starting n8n with WEBHOOK_URL=${WEBHOOK_URL}"

# Execute the original n8n command (defined in the Dockerfile's CMD)
# The exec command replaces the current shell process with the n8n process,
# ensuring signals are handled correctly.
exec "$@"