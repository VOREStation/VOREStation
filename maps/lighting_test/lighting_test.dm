#if !defined(USING_MAP_DATUM)

	#include "lighting_test-1.dmm"

	#include "lighting_test_defines.dm"

	#define USING_MAP_DATUM /datum/map/lighting_test

	#warn Please uncheck lighting_test before committing

#elif !defined(MAP_OVERRIDE)

	#warn A map has already been included, ignoring lighting_test

#endif
