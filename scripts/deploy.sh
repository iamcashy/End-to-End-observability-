#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
TERRAFORM_DIR="$(cd -- "$SCRIPT_DIR/../terraform" && pwd)"

if ! command -v terraform >/dev/null 2>&1; then
  echo "Terraform was not found. Install Terraform and ensure it is available on PATH." >&2
  exit 1
fi

"$SCRIPT_DIR/build_layer_docker.sh"
terraform -chdir="$TERRAFORM_DIR" init
terraform -chdir="$TERRAFORM_DIR" apply "$@"
