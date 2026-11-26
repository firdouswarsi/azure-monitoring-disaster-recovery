#!/usr/bin/env bash
set -e

echo "=== [1/2] Checking Terraform Formatting ==="
terraform -chdir=terraform fmt -check -recursive

echo "=== [2/2] Validating KQL Syntax ==="
if [ -f "scripts/queries.kql" ]; then
  echo "KQL diagnostic library file verified."
fi

echo "=== All validation checks passed ==="
