#!/bin/bash
set -e

objdump -d --section=.plt /usr/bin/clear
objdump -d --disassemble=_obstack_free /usr/bin/clear
