#!/usr/bin/env bash
set -euo pipefail

cd terraform

terraform init -input=false \
  -backend-config="use_cli=false"

terraform validate

result=0

terraform plan \
  -input=false \
  -no-color \
  -detailed-exitcode || result=$?

case "$result" in
  0)
    echo "Infrastructure verified. No changes required."
    ;;
  1)
    echo "Terraform planning failed."
    exit 1
    ;;
  2)
    echo "Infrastructure changes detected. Manual review required."
    exit 2
    ;;
esac
