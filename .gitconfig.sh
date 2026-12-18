# Global
# FORCE=1
# VERBOSE=1

# scripts/clang-format.sh
# VCF=1
# FCF=1

# scripts/docs/linux-reference.sh
# VLR=1
# FLR=1
kvers=( 6.14.11-300.fc42_cxl.x86_64 )
kvers+=( 7.2.14-200.fc44.x86_64 )
if [[ " ${kvers[@]} " =~ " $(uname -r) " ]]; then
	export FLR=1
fi

# scripts/git/hooks/pre-commit
# VC=1
# FC=1
# NM=100
# NA=2
# ND=100
# NR=100

# scripts/git/hooks/prepare-commit-msg
# AV=1
# VCM=1
# FCM=1

# Documentation/PRE_COMMIT
# DF=1

# template/PRE_COMMIT
# TF=1

# tools/ncurses/tools/PRE_COMMIT
# PCV=1
# PCF=1
