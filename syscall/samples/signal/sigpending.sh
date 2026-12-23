#!/bin/bash
set -e

./sigpending &
PID=$!

sleep 1
kill -2 ${PID} # SIGINT
sleep 1
kill -20 ${PID} # SIGTSTP
sleep 1
kill -9 ${PID} # SIGKILL
