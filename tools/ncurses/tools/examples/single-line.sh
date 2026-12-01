#!/bin/bash
set -e
echo "$(seq -10 1 10) $(seq 10 -1 -10)" | ${PLOTCAKE} ${COMMON_ARGS[@]}
