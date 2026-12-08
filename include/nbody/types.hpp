#pragma once

#include <cstddef>
#include <array>
namespace nbody
{
    using Real = double;
    using Index = std::size_t;
    using Vec3 = std::array<Real, 3>;

    inline constexpr Real gravitational_constant = 10.0;
    inline constexpr Real default_softening = 1e-3;
    inline constexpr Real default_timestep = 1e-3;
}