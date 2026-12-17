#include <algorithm>
#include <cstdio>

/**
 * $ objdump -d --disassemble=sort_with_ptr .output/int.cpp.o
 * $ objdump -d --disassemble=sort_with_ptr int
 */
extern "C" void sort_with_ptr(int *arr, int size)
{
	std::sort(arr, arr + size);
}

int main(void)
{
	return 0;
}
