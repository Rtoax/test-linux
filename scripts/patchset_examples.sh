#!/bin/bash
set -e

readonly WHERE_AM_I=$(dirname $(realpath $0))
. ${WHERE_AM_I}/liblog.sh

./patchset.sh -v
./patchset.sh --version
./patchset.sh -V
./patchset.sh --verbose
./patchset.sh -h | cat
./patchset.sh --help | cat
./patchset.sh --from 54103fd68173 --to b0cb7b6917c0 --no-cover-letter --subject-prefix='PATCH bpf-next v5'
if [[ ! -d patchset.patch.v5 ]]; then
	error "Not found patchset.patch.v5"
fi
./patchset.sh --from 54103fd68173 --to b0cb7b6917c0 --no-cover-letter --pure-diff --output tmp.patch.diff

# display the commits
commits=( HEAD 54103fd68173 b0cb7b6917c0 )
./patchset.sh -- ${commits[@]}
./patchset.sh --verbose -- ${commits[@]}

# display patchset commits and save-patchset at the same time
./patchset.sh --from HEAD --to HEAD -- patchset.sh

# get patch info
{
	./patchset.sh --from=1f28d343262b --to=1f28d343262b --no-cover-letter
	if [[ "$(./patchset.sh --patch patchset.patch/0001-patchset.sh-update-help-info.patch)" != "patchset.sh: update help info" ]]; then
		echo >&2 "ERROR: --patch run failed."
		exit 1
	fi
}

# single diff
./patchset.sh --from=73f4e4b5d15b --to=dcbc5cf45eb1 --single-diff > opencloudos8.10.patch
./patchset.sh --from=v2.4.7-Lamada --to=v2.4.8-Memory --single-diff > v2.4.7-v2.4.8.patch
