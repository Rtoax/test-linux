#!/bin/bash
set -e

nr_cpu=$(nproc)
stress-ng -c $nr_cpu -i $nr_cpu -m $nr_cpu -d $nr_cpu
