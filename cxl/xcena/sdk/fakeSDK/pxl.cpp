#include "pxl/launcher.hpp"
#include "pxl/pxl.hpp"

namespace pxl
{
void registerKernelBinary(const void *start, const void *end)
{
}

Launcher::Launcher(void)
{
}

bool Launcher::isValid() const
{
	return true;
}

void Launcher::initFromArgs(
	const std::vector<ArgInfo_t> &argList,
	const std::vector<std::pair<void*, size_t>> &syncTargets)
{
}
}
