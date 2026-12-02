#!/bin/bash
set -e

fifo=$(mktemp -u tmp-XXXXXX.fifo)

mkfifo -m 600 ${fifo}

server() {
	exec 30<> ${fifo}

	while IFS= read -r line <&30; do
		printf "%s\n" ${line}
		if [[ ${line} == quit ]]; then
			break;
		fi
	done

	exec 30>&-
}

server &

cat /etc/os-release > ${fifo}
echo abc > ${fifo}
echo def > ${fifo}
echo quit > ${fifo}
wait

rm -f ${fifo}
