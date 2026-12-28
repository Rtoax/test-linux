#!/bin/bash 
# https://ostreedev.github.io/ostree/repository-management/

BRANCH_x86_64=x86_64
BRANCH_aarch64=aarch64
LOCAL_TAG=exampleos

TEST_DIR=a.test

function usage_pull() {
cat<<'EOF'
	usage: client pull [x86_64|aarch64]
EOF
	exit 1
}
# pull 
function pull_repo() {
	if [ $# -lt 1 ]; then
		usage_pull
	fi
	local branch=$BRANCH_x86_64

	case $1 in 
	x86_64)
		branch=$BRANCH_x86_64
		;;
	aarch64)
		branch=$BRANCH_aarch64
		;;
	*)
		usage_pull
		;;
	esac
	ostree --repo=repo pull $LOCAL_TAG $branch
	ostree --repo=repo refs
	ostree --repo=repo ls $branch
}

function usage_init() {
cat<<'EOF'
	usage: client init [x86_64|aarch64]
EOF
	exit 1
}
function case_init() {
	if [ $# -lt 1 ]; then
		usage_init
	fi
	mkdir -p $TEST_DIR
	cd $TEST_DIR

	ostree --repo=repo init --mode=archive
	ostree --repo=repo remote add --no-gpg-verify $LOCAL_TAG http://localhost/images/repo

	pull_repo $1

	cd -
}

function case_pull() {

	cd $TEST_DIR
	pull_repo $1
	cd -
}

function usage_show() {
cat<<'EOF'
	usage: client show [x86_64|aarch64], or
		   client show - to show all
EOF
	exit 1
}
function case_show() {
	cd $TEST_DIR
	case $1 in 
	x86_64|aarch64)
		ostree --repo=repo cat $1 buildmain/$1-runtime
		ostree --repo=repo cat $1 buildmain/hello-$1
		;;
	*)
		ostree --repo=repo cat $BRANCH_x86_64 buildmain/x86_64-runtime
		ostree --repo=repo cat $BRANCH_x86_64 buildmain/hello-x86_64
		ostree --repo=repo cat $BRANCH_aarch64 buildmain/aarch64-runtime
		ostree --repo=repo cat $BRANCH_aarch64 buildmain/hello-aarch64
		;;
	esac
	cd -
	usage_show
}

function usage_checkout() {
cat<<'EOF'
	usage: client checkout [x86_64|aarch64] [Directory]
EOF
	exit 1
}
function case_checkout() {
	if [ $# -lt 2 ]; then
		usage_checkout
	fi
	if [ -d $TEST_DIR/$2 ] || [ -f $TEST_DIR/$2 ]; then
		echo "mkdir $2 failed, because it's exist."
		exit 1
	fi
	cd $TEST_DIR
	case $1 in 
	x86_64|aarch64)
		ostree --repo=repo checkout $1 $2
		cat $2/buildmain/hello-$1
		cat $2/buildmain/$1-runtime
		;;
	*)
		usage_checkout
		;;
	esac
	cd -
}

function usage() {
cat<<'EOF'
	usage: client [init|pull|show|checkout]
EOF
	exit
}

if [ $# -ge 1 ]; then
	case $1 in 
	init)
		case_init $2
		;;
	pull)
		case_pull $2
		;;
	show)
		case_show $2
		;;
	checkout)
		case_checkout $2 $3
		;;
	*)
		usage
		;;
	esac
else
	usage
fi
