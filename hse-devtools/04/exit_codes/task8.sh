#!/usr/bin/env bash

cd "$(dirname "$0")/../data"

grep "ERROR" missing.log | wc -l
echo "код конвейера без pipefail: $?"

set -o pipefail
grep "ERROR" missing.log | wc -l
echo "код конвейера с pipefail: $?"
