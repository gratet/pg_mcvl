#!/bin/bash
set -euo pipefail

bash /project/scripts/tune-postgres-data-load.sh
bash /project/scripts/init-db.sh
