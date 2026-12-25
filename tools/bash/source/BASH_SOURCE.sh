#!/bin/bash

echo BASH_SOURCE=${BASH_SOURCE[@]}
echo ROOT1=$(dirname $(readlink -f ${BASH_SOURCE[0]}))
echo ROOT2=$(dirname $(realpath $0))
