#include <cstdio>
#include "mu/mu.hpp"
#include "pxl/pxl.hpp"

/**
 * One kernel has serial of elf sections:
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

int main(void)
{
	return 0;
}
