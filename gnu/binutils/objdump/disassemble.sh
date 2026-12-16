#!/bin/bash
set -e

objdump -d --section=.plt /usr/bin/ls
objdump -d --disassemble=_obstack_free /usr/bin/ls
