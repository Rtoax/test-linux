#!/bin/bash
# link: https://github.com/brendangregg/FlameGraph
set -e

if [[ -e /usr/bin/flamegraph.pl ]]; then
	FLAMEGRAPH_ROOT=/usr/bin
else
	FLAMEGRAPH_ROOT=${HOME}/Git/brendangregg/FlameGraph
fi

perf_pid_record()
{
	local pid=$1
	local sec=$2
	echo "Ctrl-C to terminate recor, then generate svg file..."
	sudo perf record -F 99 -a -p $pid -g -- sleep $sec
	sudo perf script > out.perf
}

flamegraph_gen_svg()
{
	$FLAMEGRAPH_ROOT/stackcollapse-perf.pl out.perf > out.stack
	$FLAMEGRAPH_ROOT/flamegraph.pl out.stack > out.svg

	echo "Save to out.svg"
}

flamegraph_svg()
{
	if [ $# -lt 2 ]; then
		echo $0 [PID] [Second]
		return 1
	fi

	perf_pid_record $1 $2
	flamegraph_gen_svg
}

flamegraph_svg "$@"
