prog-y += description.sh
prog-y += license.sh
prog-y += nevra.sh
prog-y += summary.sh
prog-y += url.sh
prog-y += verify.sh

PROG_ARGS_description.sh := --rpm util-linux
PROG_ARGS_license.sh := kernel
PROG_ARGS_nevra.sh := --rpm util-linux
PROG_ARGS_summary.sh := kernel
PROG_ARGS_url.sh := kernel
