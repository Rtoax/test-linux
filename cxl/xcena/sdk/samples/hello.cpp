/**
 * Refs:
 * - commit 2e7ed221b673 ("xcena/sdk: hello.cpp: compile detail")
 *   mu.hello.cpp.xcena.o will be compiled
 */
#include <cstdio>
#include "mu/mu.hpp"
#include "pxl/pxl.hpp"

__pxl_kernel__ void kernel_foo(void)
{
	int idx = mu::getTaskIdx();
	printf("Hello from CXL device Core %d.\n", idx);
}

int main(void)
{
	printf("Hello from CPU.\n");

	auto result = pxl::Launcher().execute<kernel_foo>().tasks(2).run();
	if (result.status != pxl::Result::Success) {
		printf("FAIL: %s\n", result.errorMessage.c_str());
		return 1;
	}

	printf("Bye.\n");
	return 0;
}
