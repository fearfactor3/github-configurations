#!/usr/bin/env bash
# Runs tflint on every folder with Terraform files in the repository that calls it.
# Usage: tflint.sh <config>
set -euo pipefail

tflint --init --config "$1" > /dev/null
tflint --recursive --config "$1"
