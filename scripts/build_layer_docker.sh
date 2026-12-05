#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd)"
LAMBDA_DIR="$PROJECT_DIR/lambda"

PYTHON_RUNTIME="${PYTHON_RUNTIME:-3.12}"
LAMBDA_ARCH="${LAMBDA_ARCH:-x86_64}"

case "$PYTHON_RUNTIME" in
  3.10|3.11|3.12|3.13) ;;
  *)
    echo "Unsupported Python runtime: $PYTHON_RUNTIME (use 3.10, 3.11, 3.12, or 3.13)." >&2
    exit 1
    ;;
esac

case "$LAMBDA_ARCH" in
  x86_64) DOCKER_PLATFORM="linux/amd64" ;;
  arm64) DOCKER_PLATFORM="linux/arm64" ;;
  *)
    echo "Unsupported Lambda architecture: $LAMBDA_ARCH (use x86_64 or arm64)." >&2
    exit 1
    ;;
esac

if ! command -v docker >/dev/null 2>&1; then
  echo "Docker was not found. Install Docker and ensure it is available on PATH." >&2
  exit 1
fi

if [[ ! -f "$LAMBDA_DIR/requirements.txt" ]]; then
  echo "Missing requirements file: $LAMBDA_DIR/requirements.txt" >&2
  exit 1
fi

IMAGE="public.ecr.aws/sam/build-python${PYTHON_RUNTIME}:latest"
BUILD_COMMAND='set -eu
build_dir="$(mktemp -d)"
trap '\''rm -rf "$build_dir"'\'' EXIT
python -m pip install --only-binary=:all: --requirement /var/task/requirements.txt --target "$build_dir/python"
python -c '\''import shutil, sys; shutil.make_archive("/var/task/pillow-layer", "zip", root_dir=sys.argv[1])'\'' "$build_dir"'

echo "Building Python $PYTHON_RUNTIME ($LAMBDA_ARCH) layer with Docker..."
docker run --rm \
  --platform "$DOCKER_PLATFORM" \
  --volume "$LAMBDA_DIR:/var/task" \
  --workdir /var/task \
  "$IMAGE" \
  /bin/bash -c "$BUILD_COMMAND"

if [[ ! -s "$LAMBDA_DIR/pillow-layer.zip" ]]; then
  echo "Docker completed without creating $LAMBDA_DIR/pillow-layer.zip" >&2
  exit 1
fi

echo "Created $LAMBDA_DIR/pillow-layer.zip"
