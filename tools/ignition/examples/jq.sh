#!/bin/bash

[[ $# -lt 1 ]] && echo "Input json file" && exit 1

jq < $1
