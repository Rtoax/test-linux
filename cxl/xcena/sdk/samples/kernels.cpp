#include <cstdio>
#include "mu/mu.hpp"
#include "pxl/pxl.hpp"

/**
 * see commit ca37a227fa35 ("xcena: fakeSDK: _binary_mubin_start~_binary_mubin_end")
 */
extern unsigned long _binary_mubin_start, _binary_mubin_end;

/**
 * One kernel has serial of elf sections,
 * ref: commit f16309db7099 ("xcena/sdk: one kernel has multi secitons in elf  object")
 *
 * .text.KERNEL
 * .text.__mu_kernel_KERNEL
 * .rodata.__mu_func_KERNEL
 * .rela.rodata.__mu_func_KERNEL
 */
__pxl_kernel__ void kernel_1(void)
{
}

__pxl_kernel__ void kernel_2(void)
{
}

__pxl_kernel__ void kernel_3(void)
{
}

void dump_mubin(void)
{
	void *addr = &_binary_mubin_start;
	size_t size = &_binary_mubin_end - &_binary_mubin_start;
	FILE *fp = fopen("kernels.mubin", "w");

	fwrite(addr, size, 1, fp);

	fclose(fp);
}

int main(void)
{
	printf("0x%lx~0x%lx\n", &_binary_mubin_start, &_binary_mubin_end);
	dump_mubin();
	return 0;
}
