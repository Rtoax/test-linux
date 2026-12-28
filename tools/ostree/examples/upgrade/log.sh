#!/bin/bash 
# ostree --repo=repo log exampleos:x86_64

function usage_log() {
cat<<'EOF'
	Usage: 
		COMMAND log [branch]
		COMMAND log [tag:branch]
EOF
	exit 1
}

function case_log() {
	if [ $# -lt 1 ]; then
		usage_log
	fi
	ostree --repo=repo log $1
}
