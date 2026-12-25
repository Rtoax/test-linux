#!/bin/bash
set -x

make pthread-gdb
./pthread-gdb &
pid=$!
sleep 1
tids=( $(ls /proc/$pid/task/) )
child_tid=${tids[1]}
parent_tid=${tids[0]}

gdb -p $child_tid -q < pthread-gdb.gdb
gdb -p $parent_tid -q < pthread-gdb.gdb

sleep 1
kill -9 ${pid}
