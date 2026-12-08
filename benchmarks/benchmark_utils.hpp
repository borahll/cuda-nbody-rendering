#pragma once

#include <chrono>
#include <utility>

namespace nbody::benchmarks
{
    using Clock = std::chrono::steady_clock;

    template <typename Func>
    double measure_ms(Func &&func)
    {
        const auto start = Clock::now();

        std::forward<Func>(func)();

        const auto end = Clock::now();

        return std::chrono::duration<double, std::milli>(end - start).count();
    }
}