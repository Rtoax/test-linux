include helpers.mk

target-y += demo
target-y += makedev

demo-objs += ${PROC_HELPERS}

prog-y += ${target-y}
