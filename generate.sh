#!/bin/sh
#
# generate.sh - Build the Category Theory for Programmers ebook using Docker
#
# Usage: ./generate.sh
#
# This script builds all formats (EPUB, HTML, PDF) using Docker.
# Output files will be in the build/ directory.
#

set -euo pipefail

IMAGE_NAME="category-theory-book"
BUILD_DIR="build"

echo "=== Category Theory for Programmers - Ebook Build ==="
echo ""

# Check if Docker is available
if ! command -v docker &> /dev/null; then
    echo "Error: Docker is not installed or not in PATH"
    exit 1
fi

# Determine Docker socket (for NixOS rootless Docker)
DOCKER_HOST="${DOCKER_HOST:-unix:///var/run/docker.sock}"

# Build the Docker image
echo "[1/2] Building Docker image..."
echo "    Image: $IMAGE_NAME"
DOCKER_HOST="$DOCKER_HOST" docker build -t "$IMAGE_NAME" .

# Run the build and copy output
echo ""
echo "[2/2] Running build and copying output..."
mkdir -p "$BUILD_DIR"
DOCKER_HOST="$DOCKER_HOST" docker run --rm \
    -v "$(pwd):/host" \
    "$IMAGE_NAME" \
    bash -c "cp -r /book/build/* /host/build/"

# Verify output
echo ""
echo "=== Build Complete ==="
echo ""
if [ -d "$BUILD_DIR" ]; then
    echo "Output files in $BUILD_DIR/:"
    find "$BUILD_DIR" -type f -name "*" -exec ls -lh {} \; | sed 's/^/    /'
    echo ""
    echo "PDF:  $BUILD_DIR/pdf/category-theory-for-programmers.pdf"
    echo "EPUB: $BUILD_DIR/epub/category-theory-for-programmers.epub"
    echo "HTML: $BUILD_DIR/html/category-theory-for-programmers.html"
else
    echo "Warning: Build directory not found"
fi
