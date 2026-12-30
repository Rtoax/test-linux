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

list_available() {
	sudo dnf list --available | awk '{
		if ($1!="Last" && $1!="Available")
			print $1" "
	}'
}

pkg_installed=( $(list_installed) )
pkg_avail=( $(list_available) )

echo Installed: ${pkg_installed[@]}
echo Avail: ${pkg_avail[@]}
