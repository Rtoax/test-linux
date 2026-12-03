#!/bin/bash
set -e

readonly fifo=plotcake.fifo

echo -e "${@}" > ${fifo}
