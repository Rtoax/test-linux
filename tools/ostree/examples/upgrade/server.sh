#!/bin/bash 
# refs
# 1. https://ostreedev.github.io/ostree/introduction/

# http 服务在服务器段的根目录
HTTP_SERVER_ROOT=/home/rongtao/apache-root/
OSTREE_IMAGES=$HTTP_SERVER_ROOT/images

# 分支
BRANCH_x86_64=x86_64
BRANCH_aarch64=aarch64

function usage_commit() {
cat<<'EOF'
	usage: server commit [x86_64|aarch64]
EOF
	exit 1
}

# commit
function commit_modify() {

	if [ $# -lt 1 ]; then
		usage_commit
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
		usage_commit
		;;
	esac
	ostree --repo=repo commit --branch=$branch
	ostree --repo=repo refs
	ostree --repo=repo ls $branch
}

# 提交服务器端的修改
function case_commit() {
	cd $OSTREE_IMAGES
	commit_modify $1
	cd -
}

function usage_show() {
cat<<'EOF'
	usage: server show [x86_64|aarch64], or
		   server show - to show all
EOF
	exit 1
}
function show_branch() {	
	ostree --repo=repo refs
	ostree --repo=repo ls $1
}
function case_show() {
	cd $OSTREE_IMAGES
	case $1 in 
	x86_64|aarch64)
		show_branch $1
		;;
	*)
		show_branch x86_64
		show_branch aarch64
		;;
	esac
	cd -
}
# 初始化服务端 ostree repo
function case_init() {
	mkdir -p $OSTREE_IMAGES

	cd $OSTREE_IMAGES

	mkdir -p buildmain/

	# bare - 裸体 default
	# archive - 归档
	ostree --repo=repo init --mode=archive
	
	# 创建两个文件
	echo Hello x86_64 >> buildmain/x86_64-runtime
	echo "echo Hello x86_64" >> buildmain/hello-x86_64
	chmod +x buildmain/hello-x86_64

	# 提交
	commit_modify $BRANCH_x86_64

	# 查看 提交的两个文件
	ostree --repo=repo cat $BRANCH_x86_64 buildmain/x86_64-runtime
	ostree --repo=repo cat $BRANCH_x86_64 buildmain/hello-x86_64

	# 创建两个文件
	echo Hello aarch64 >> buildmain/aarch64-runtime
	echo "echo Hello aarch64" >> buildmain/hello-aarch64 
	chmod +x buildmain/hello-aarch64

	# 提交
	commit_modify $BRANCH_aarch64

	# 查看 提交的两个文件
	ostree --repo=repo cat $BRANCH_aarch64 buildmain/aarch64-runtime
	ostree --repo=repo cat $BRANCH_aarch64 buildmain/hello-aarch64

	cd -
}

function usage() {
cat<<'EOF'
	usage: server [init|commit|show]
EOF
	exit
}

if [ $# -ge 1 ]; then
	case $1 in 
	init)
		case_init
		;;
	commit)
		case_commit $2
		;;
	show)
		case_show $2
		;;
	*)
		usage
		;;
	esac
else
	usage
fi
