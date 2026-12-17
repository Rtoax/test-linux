/**
 * refs:
 * - https://xcena-dev.github.io/sdk_release/tools/pxcc.html
 */
#include <algorithm>
#include <cstdio>
#include "mu/mu.hpp"
#include "pxl/pxl.hpp"

/**
 * Device kernel — extracted and compiled for the device by pxcc.
 *
 * $ llvm-objdump -d --disassemble-symbols=_Z13sort_with_ptrPii .output/mu.sort.cpp.xcena.o
 * $ llvm-objdump -d .output/mu.sort.cpp.xcena.o
 */
__pxl_kernel__ void sort_with_ptr(int *arr, int size)
{
	int idx = mu::getTaskIdx();
	std::sort(arr + idx * size, arr + idx * size + size);
}

int main(void)
{
	const int testCount = 2048, sortSize = 64;
	auto *data = pxl::allocateMemory<int>(0, testCount * sortSize);
	if (!data) {
		printf("Allocation failed\n");
		return 1;
	}
	for (int i = 0; i < testCount; i++) {
		for (int j = 0; j < sortSize; j++) {
			data[i * sortSize + j] = sortSize - j;
		}
	}

	auto result = pxl::Launcher()
			      .execute<sort_with_ptr>(data, sortSize)
			      .tasks(testCount)
			      .run();
	if (result.status != pxl::Result::Success) {
		printf("FAIL: %s\n", result.errorMessage.c_str());
		pxl::releaseMemory(data);
		return 1;
	}

	/* Verify every sub-array is sorted in ascending order. */
	bool sorted = true;
	for (int i = 0; i < testCount && sorted; i++) {
		for (int j = 1; j < sortSize; j++) {
			if (data[i * sortSize + j - 1] >
			    data[i * sortSize + j]) {
				sorted = false;
				break;
			}
		}
	}
	printf("%s\n", sorted ? "PASS" : "FAIL");

	pxl::releaseMemory(data);
	return sorted ? 0 : 1;
}
