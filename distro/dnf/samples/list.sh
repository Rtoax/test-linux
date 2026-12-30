#!/bin/bash
set -e

list_installed() {
	sudo dnf list --installed --quiet 2>/dev/null | awk '{
		if ($1 == "Installed")
			printf ""
		else
			printf $1" "
	}'
}

pkg_installed=( $(list_installed) )

echo ${pkg_installed[@]}
