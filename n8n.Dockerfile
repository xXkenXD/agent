# Use the official n8n image as the base
FROM n8nio/n8n:latest

# Switch to root user to ensure permissions for apk commands
USER root

# Install curl and jq for fetching and parsing the ngrok URL
# curl is used to make HTTP requests, and jq for JSON parsing.
RUN apk update && apk add --no-cache curl jq \
    && rm -rf /var/cache/apk/*

# Copy the custom entrypoint script into the container
COPY ./entrypoint.sh /usr/local/bin/entrypoint.sh

# Make the script executable
RUN chmod +x /usr/local/bin/entrypoint.sh

# Set the custom entrypoint script as the container's entrypoint
USER node
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]

# Keep the original n8n command for execution by the entrypoint script
CMD ["n8n", "start"]