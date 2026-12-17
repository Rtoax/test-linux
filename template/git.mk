# SPDX-License-Identifier: GPL-3.0
# Copyright (C) 2025-2026 Rong Tao. All rights reserved.
#
# Defintions:
# - GIT=[/usr/bin/git]
# - HAVE_GIT=[y|n]
# - GIT_LAST_TAG=[v2.4.14-Squirrel]
#
# - GIT_VERSION=
# - GIT_MAJOR=
# - GIT_MINOR=
# - GIT_PATCHLEVEL=
#
# - HAVE_GIT_SUBTREE=
#
# Functions:
# - git_{gt,ge,eq,lt,le}(major, minor, patchlevel)=[y|n]
#
ifndef _GIT_MK
_GIT_MK = 1

include define.mk
include version.mk
include file.mk

$(call find_cmd_and_def,git)

GIT_LAST_TAG := $(shell ${GIT} describe --tags --abbrev=0)

git_mk_cachefile := ${TOPDIR}/template/.git.mk.cache
git_mk_origfile := ${TOPDIR}/template/git.mk

ifeq ($(call is_newer,${git_mk_cachefile},${git_mk_origfile}),y)
  include ${git_mk_cachefile}
else

include bits/mk-cache.mk

$(call mkcache_generate,${git_mk_cachefile})

gitversh = ${TOPDIR}/scripts/version/git.sh

GIT_VERSION := $(shell ${gitversh} --version)
GIT_MAJOR := $(shell ${gitversh} --major)
GIT_MINOR := $(shell ${gitversh} --minor)
GIT_PATCHLEVEL := $(shell ${gitversh} --patchlevel)

HAVE_GIT_SUBTREE := $(shell ${GIT} subtree --help 1>/dev/null 2>&1 && echo y || echo n)

$(call mkcache_append,GIT_VERSION,${git_mk_cachefile})
$(call mkcache_append,GIT_MAJOR,${git_mk_cachefile})
$(call mkcache_append,GIT_MINOR,${git_mk_cachefile})
$(call mkcache_append,GIT_PATCHLEVEL,${git_mk_cachefile})
$(call mkcache_append,HAVE_GIT_SUBTREE,${git_mk_cachefile})

endif # end of cache

$(eval $(call define_version,git,verseed_v3c1688,y,${GIT_MAJOR},${GIT_MINOR},${GIT_PATCHLEVEL}))

ifdef DEBUG
  $(info GIT_VERSION = ${GIT_VERSION})
  $(info GIT_MAJOR = ${GIT_MAJOR})
  $(info GIT_MINOR = ${GIT_MINOR})
  $(info GIT_PATCHLEVEL = ${GIT_PATCHLEVEL})
  $(info GIT_LAST_TAG = ${GIT_LAST_TAG})
endif

ifdef TEST
  # Note: update newest version here.
  __git_newest_check = $(call git_le,2,57,0)
  ifneq ($(__git_newest_check), y)
    $(error call git_le failed, ${__git_newest_check})
  endif
  ifneq ($(call git_gt,0,0,0), y)
    $(error call git_gt failed)
  endif

  ifeq (${HAVE_GIT},y)
    include bits/check.mk
    $(call error_empty,GIT_VERSION)
    $(call error_empty,GIT_MAJOR)
    $(call error_empty,GIT_MINOR)
    $(call error_empty,GIT_PATCHLEVEL)
  endif
endif # end of TEST

endif
