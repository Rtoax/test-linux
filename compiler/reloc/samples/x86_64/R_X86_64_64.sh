#!/bin/bash
set -e

. ../../../../scripts/libelf.sh
. ../../../../scripts/libfile.sh

OUTPUT=$1

ELF_OBJ=${OUTPUT}R_X86_64_64.o
ELF_EXE=R_X86_64_64

echo "ELF_OBJ=${ELF_OBJ}"
echo "ELF_EXE=${ELF_EXE}"

while read r_offset r_info r_type svalue sname r_addend r_secname
do
	# Skip unwind sections
	if [[ ${r_secname} =~ eh_frame ]]; then
		continue
	fi

	sec=$(elf_name2sec ${ELF_OBJ} ${r_secname})
	secdata=$(elf_sec2info ${ELF_OBJ} ${sec})
	secdataname=$(elf_sec2name ${ELF_OBJ} ${secdata})

	sym=$(elf_off2object ${ELF_OBJ} ${r_offset} ${secdata})
	symsec=$(elf_sym2sec ${ELF_EXE} ${sym})
	symsecname=$(elf_sec2name ${ELF_EXE} ${symsec})
	symsecoffset=$(elf_sec2offset ${ELF_EXE} ${symsec})
	symsecaddr=$(elf_sec2addr ${ELF_EXE} ${symsec})
	symvalue=$(elf_sym2value ${ELF_EXE} ${sym})

	sym_file_off=$(( ${symvalue} - (${symsecaddr} - ${symsecoffset}) ))
	sym_file_val=$(read_hex_from_file ${ELF_EXE} ${sym_file_off} 8)

	# TODO: calculate relocation
	# R_X86_64_64: S + A
	rela=$(( ${symvalue} + ${r_addend} ))

	printf "rela: %#lx %#lx %s ${sname} ${r_addend} ${r_secname}, " ${r_offset} ${r_info} ${r_type}
	printf "data: ${secdata} ${secdataname}, "
	printf "sym: %s sec %d %s %#lx (fileoff %#lx), " ${sym} ${symsec} ${symsecname} ${symvalue} ${sym_file_off}

	printf "rela: R_X86_64_64: S + A = 0x%lx + 0x%lx = 0x%lx " \
		${symvalue} ${r_addend} ${rela}
	if [[ $(printf "%lx" ${rela}) == $(printf "%lx" ${sym_file_val}) ]]; then
		printf " \033[1;32mSUCCESS "
	else
		printf " \033[1;31mERROR "
	fi
	printf " val %#lx rela %#lx" ${sym_file_val} ${rela}
	printf " \033[m\n"
done <<< $(elf_foreachreloc_sec ${ELF_OBJ})
