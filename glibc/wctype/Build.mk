target-y += demo-1
target-y += iswctype
target-y += wchar_t
target-y += wcstol
target-y += wcwidth

prog-y += ${target-y}

LDFLAGS += -pthread
