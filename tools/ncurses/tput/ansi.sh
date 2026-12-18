#!/bin/bash
set -e

TPUT_RED=$(tput setaf 1 2>/dev/null)
TPUT_GREEN=$(tput setaf 2 2>/dev/null)
TPUT_YELLOW=$(tput setaf 3 2>/dev/null)
TPUT_BLUE=$(tput setaf 6 2>/dev/null)
TPUT_RST=$(tput sgr0 2>/dev/null)
TPUT_COLORS=$(seq 0 1 $(tput colors))

echo -e "${TPUT_RED}RED${TPUT_RST}"
