#!/bin/bash
# Helper script to build development environment images
# Usage: ./build.sh <language> <version> [package_manager]
#   Examples:
#     ./build.sh python 3.12
#     ./build.sh dotnet 8.0
#     ./build.sh node 20 pnpm

set -e

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Function to print colored output
print_info() {
    echo -e "${BLUE}ℹ${NC} $1"
}

print_success() {
    echo -e "${GREEN}✓${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

# Check arguments
if [ $# -lt 2 ]; then
    print_error "Usage: $0 <language> <version> [package_manager]"
    echo ""
    echo "Languages: python, dotnet, node"
    echo "Examples:"
    echo "  $0 python 3.12"
    echo "  $0 dotnet 8.0"
    echo "  $0 node 20 pnpm"
    exit 1
fi

LANG=$1
VERSION=$2
PACKAGE_MANAGER=${3:-npm}

# Validate language
case $LANG in
    python|dotnet|node)
        ;;
    *)
        print_error "Invalid language: $LANG"
        echo "Supported: python, dotnet, node"
        exit 1
        ;;
esac

# Build image
IMAGE_NAME="devenv-$LANG"
print_info "Building $IMAGE_NAME:latest with version $VERSION..."

BUILD_ARGS="--build-arg LANG=$LANG --build-arg VERSION=$VERSION"

# Add package manager for Node.js
if [ "$LANG" = "node" ]; then
    BUILD_ARGS="$BUILD_ARGS --build-arg PACKAGE_MANAGER=$PACKAGE_MANAGER"
    print_info "Using package manager: $PACKAGE_MANAGER"
fi

# Build the image
if docker build $BUILD_ARGS -t "$IMAGE_NAME:latest" .; then
    print_success "Successfully built $IMAGE_NAME:latest"
    echo ""
    print_info "Run with:"
    echo "  docker run -it --rm -v \$(pwd):/home/dev/workspace $IMAGE_NAME"
else
    print_error "Build failed"
    exit 1
fi

# Show image size
SIZE=$(docker images "$IMAGE_NAME:latest" --format "{{.Size}}")
print_info "Image size: $SIZE"
