#!/bin/bash
set -e

readonly MYDIR=$(dirname $(realpath $0))
. ${MYDIR}/lib-plotcake.sh

readonly fifo=$(mktemp -u plotcake-XXXXXX.fifo)
readonly args=( ${@} )

mkfifo -m 600 ${fifo}

cleanup() {
	rm -f ${fifo}
	plotcake_reset
}
trap cleanup EXIT

server() {
	exec 30<> ${fifo}

	while IFS= read -r line <&30; do
		if [[ ${line} == quit ]]; then
			echo EOFQUIT
			break;
		fi
		printf "%s\n" ${line}
	done | ${PLOTCAKE} ${args[@]}

	exec 30>&-
}

server &

echo -e "1 2 3" > ${fifo}
sleep 1
echo -e "4 5 6" > ${fifo}
sleep 1
echo -e "quit" > ${fifo}
wait
