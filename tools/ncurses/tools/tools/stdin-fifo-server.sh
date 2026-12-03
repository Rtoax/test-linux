#!/bin/bash
set -e

readonly MYDIR=$(dirname $(realpath $0))
. ${MYDIR}/lib-plotcake.sh

readonly fifo=plotcake.fifo
readonly args=( ${@} )

mkfifo -m 600 ${fifo}

cleanup() {
	rm -f ${fifo}
	plotcake_reset
}
trap cleanup EXIT

exec 30<> ${fifo}

while IFS= read -r line <&30; do
	if [[ ${line} == quit ]]; then
		echo EOFQUIT
		break;
	fi
	printf "%s\n" ${line}
done | ${PLOTCAKE} ${args[@]}

exec 30>&-

echo DONE
