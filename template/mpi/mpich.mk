# SPDX-License-Identifier: GPL-3.0
# Copyright (C) 2026 Rong Tao. All rights reserved.
#
# Output definitions:
# - HAVE_MPICH=[y|n]
# - MPICH_MPICC=
# - MPICH_MPIRUN=
# - MPICH_MPIEXEC=
#
ifndef _MPI_MPICH_MK
_MPI_MPICH_MK = 1

include define.mk

# Debian
ifneq ($(wildcard /usr/bin/mpicc.mpich),)
  MPICH_MPICC := /usr/bin/mpicc.mpich
  MPICH_MPIRUN := /usr/bin/mpirun.mpich
  MPICH_MPIEXEC := /usr/bin/mpiexec.mpich
# Fedora
else ifneq ($(wildcard /usr/lib64/mpich/bin/mpicc),)
  MPICH_MPICC := /usr/lib64/mpich/bin/mpicc
  MPICH_MPIRUN := /usr/lib64/mpich/bin/mpirun
  MPICH_MPIEXEC := /usr/lib64/mpich/bin/mpiexec
else
  MPICH_MPICC := __nonsense__
endif

$(call export_if_file_exists,${MPICH_MPICC},HAVE_MPICH)

ifdef DEBUG
  $(info HAVE_MPICH = ${HAVE_MPICH})
  $(info MPICH_MPICC = ${MPICH_MPICC})
  $(info MPICH_MPIRUN = ${MPICH_MPIRUN})
  $(info MPICH_MPIEXEC = ${MPICH_MPIEXEC})
endif

export HAVE_MPICH
export MPICH_MPICC MPICH_MPIRUN MPICH_MPIEXEC

endif
