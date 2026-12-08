#pragma once

#include <cmath>
#include <stdexcept>
#include <string>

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
    if (!(std::abs(actual - expected) <= tolerance))
    {
        throw std::runtime_error(
            "Expected: " + std::to_string(expected) +
            ", Actual: " + std::to_string(actual));
    }
}