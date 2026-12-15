#pragma once

#include <cmath>
#include <stdexcept>
#include <string>
#include <format>
#include "nbody/types.hpp"

inline void require(bool condition, const char *message)
{
    if (!condition)
    {
        throw std::runtime_error(message);
    }
}

inline void require_near(
    nbody::Real actual,
    nbody::Real expected,
    nbody::Real tolerance = 1e-10)
{
    const auto error = std::abs(actual - expected);

    if (!(error <= tolerance))
    {
        throw std::runtime_error(
            std::format(
                "\nExpected:  {:.17g}"
                "\nActual:    {:.17g}"
                "\nError:     {:.17e}"
                "\nTolerance: {:.17e}",
                expected,
                actual,
                error,
                tolerance));
    }
}