target-y += regcomp
target-y += re_search
target-y += re_match
target-y += email
target-y += time
target-y += getprocessruntime-regex
target-y += printf-format-arg-split
target-y += tr069
target-y += is_strtod_parsable
target-y += is_strtod_parsable_line_with_sep
target-y += is_strtod_parsable_point_with_sep

prog-y += $(filter-out re_search re_match getprocessruntime-regex tr069, ${target-y})

CFLAGS += -D__USE_GNU=1

# TODO: I don't know why `implicit declaration of function`
CFLAGS_re_search := -Wno-error=implicit-function-declaration
CFLAGS_re_match := -Wno-error=implicit-function-declaration
