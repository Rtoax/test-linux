#!/bin/bash
set -ex

pid=$1

kvm_record_host()
{
	sudo perf kvm --host -o perf.data stat record -p $pid
	sudo perf kvm -i perf.data stat report
}

stat_cache_misses_0()
{
	sudo perf stat -e cache-misses -p $pid
}

stat_cache_misses_1()
{
	local misses=(
		L1-dcache-load-misses
		L1-icache-load-misses
		LLC-load-misses
		LLC-store-misses
		cache-misses
		branch-misses
		branch-load-misses
		dTLB-load-misses
		dTLB-store-misses
		iTLB-load-misses
		node-load-misses
		node-store-misses
	)

	local IFS=,
	local ev="${misses[*]}"
	sudo perf stat -e "$ev" -p $pid record -o perf.data
	sudo perf stat report -i perf.data
}

stat_cache_misses_1
