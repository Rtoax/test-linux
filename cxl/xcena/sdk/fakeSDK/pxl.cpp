#include <cstddef>
#include <cstdint>
#include <memory>
#include <string>
#include <utility>
#include <vector>
#include "debug.h"

namespace pxl {

struct ArgInfo_t {
	void *ptr;
	std::size_t size;
};

enum class ArgDirections : std::uint32_t {
	None = 0,
};

enum class Result {
	Success = 0,
	Error   = 1,
};

struct LaunchResult {
	Result      status = Result::Success;
	std::string errorMessage;
};

class LaunchBuilder {
public:
	LaunchBuilder() = default;
	~LaunchBuilder();
	LaunchBuilder(LaunchBuilder &&other) noexcept;
	LaunchBuilder &operator=(LaunchBuilder &&other) noexcept;

	LaunchBuilder(const LaunchBuilder &) = delete;
	LaunchBuilder &operator=(const LaunchBuilder &) = delete;

	LaunchBuilder &tasks(std::uint32_t count);
	LaunchResult run();
};

class Launcher {
public:
	Launcher(void);
	~Launcher();

	bool isValid() const;
	void initFromArgs(
		const std::vector<ArgInfo_t> &argList,
		const std::vector<std::pair<void *, std::size_t>> &syncTargets);
	LaunchBuilder execute(
		const char *kernelName, std::uint32_t taskCount,
		std::vector<ArgInfo_t> argList,
		std::vector<std::shared_ptr<void>> storage,
		std::vector<std::pair<void *, std::size_t>> syncTargets,
		ArgDirections directions);
};

void registerKernelBinary(const void *start, const void *end)
{
	DEBUG_DBG("start %p, end %p\n", start, end);
	(void)start;
	(void)end;
}

LaunchBuilder::~LaunchBuilder() = default;
LaunchBuilder::LaunchBuilder(LaunchBuilder &&other) noexcept = default;
LaunchBuilder &LaunchBuilder::operator=(LaunchBuilder &&other) noexcept = default;

LaunchBuilder &LaunchBuilder::tasks(std::uint32_t count)
{
	DEBUG_DBG("count %d\n", count);
	(void)count;
	return *this;
}

LaunchResult LaunchBuilder::run()
{
	LaunchResult result;
	result.status = Result::Success;
	DEBUG_DBG("\n");
	return result;
}

Launcher::Launcher(void)
{
	DEBUG_DBG("\n");
}

Launcher::~Launcher()
{
	DEBUG_DBG("\n");
}

bool Launcher::isValid() const
{
	DEBUG_DBG("\n");
	return true;
}

void Launcher::initFromArgs(
	const std::vector<ArgInfo_t> &argList,
	const std::vector<std::pair<void *, std::size_t>> &syncTargets)
{
	DEBUG_DBG("\n");
	(void)argList;
	(void)syncTargets;
}

LaunchBuilder Launcher::execute(
	const char *kernelName, std::uint32_t taskCount,
	std::vector<ArgInfo_t> argList,
	std::vector<std::shared_ptr<void>> storage,
	std::vector<std::pair<void *, std::size_t>> syncTargets,
	ArgDirections directions)
{
	DEBUG_DBG("\n");
	(void)kernelName;
	(void)taskCount;
	(void)argList;
	(void)storage;
	(void)syncTargets;
	(void)directions;
	return LaunchBuilder{};
}

}
