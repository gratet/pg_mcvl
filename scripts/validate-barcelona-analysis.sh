#!/bin/bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"

bash "$ROOT_DIR/examples/barcelona_longitudinal_mobility_2008_2021/validate_outputs.sh"
