# Define variables
# You can change 'my-custom-n8n' to your desired image name
IMAGE_NAME ?= n8n-image
DOCKERFILE_NAME ?= n8n.Dockerfile

.PHONY: build

# Build target: Builds the Docker image
build:
	@echo "Building Docker image '$(IMAGE_NAME)' using '$(DOCKERFILE_NAME)'..."
	docker build -f $(DOCKERFILE_NAME) -t $(IMAGE_NAME) .
	@echo "Docker image '$(IMAGE_NAME)' built successfully!"

build-no-cache:
	@echo "Building Docker image '$(IMAGE_NAME)' using '$(DOCKERFILE_NAME)' (WITHOUT CACHE)..."
	docker build --no-cache -f $(DOCKERFILE_NAME) -t $(IMAGE_NAME) .
	@echo "Docker image '$(IMAGE_NAME)' built successfully (no cache)!"
	
# Optional: Add a clean target to remove the built image
.PHONY: clean
clean:
	@echo "Cleaning up Docker image '$(IMAGE_NAME)'..."
	docker rmi $(IMAGE_NAME) || true
	@echo "Docker image '$(IMAGE_NAME)' removed."

# Optional: Add a help target to show available commands
.PHONY: help
help:
	@echo "Available commands:"
	@echo "  make build  - Builds the Docker image."
	@echo "  make clean  - Removes the built Docker image."
	@echo "  make help   - Displays this help message."
