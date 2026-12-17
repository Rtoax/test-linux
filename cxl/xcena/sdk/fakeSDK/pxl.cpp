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

LaunchBuilder
Launcher::execute(const char *kernelName, uint32_t taskCount,
		  std::vector<ArgInfo_t> argList,
		  std::vector<std::shared_ptr<void>> storage,
		  std::vector<std::pair<void *, size_t>> syncTargets,
		  ArgDirections directions)
{
	// return LaunchBuilder{};
	// return makeEmptyBuilder();
	// TODO
	throw std::logic_error("Launcher::execute not implemented");
}
}
