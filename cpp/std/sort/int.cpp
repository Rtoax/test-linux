#include <algorithm>
#include <cstdio>

/**
 * $ objdump -d --disassemble=sort_with_ptr .output/int.cpp.o
 * $ objdump -d --disassemble=sort_with_ptr int
 *
 * refs:
 * - commit ebcb1f461af6 ("cpp/std/sort: add int.cpp and check disassemble")
 */
extern "C" void sort_with_ptr(int *arr, int size)
{
	std::sort(arr, arr + size);
}

int main(void)
{
	return 0;
}
