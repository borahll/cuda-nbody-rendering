#pragma once

#include "types.hpp"
#include <vector>

namespace nbody
{
    struct Particles
    {
        std::vector<Real> x, y, z;
        std::vector<Real> vx, vy, vz;
        std::vector<Real> ax, ay, az;
        std::vector<Real> mass;
        explicit Particles(Index n) : x(n), y(n), z(n),
                                      vx(n), vy(n), vz(n),
                                      ax(n), ay(n), az(n),
                                      mass(n, 1.0) {}
        [[nodiscard]] Index size() const noexcept
        {
            return mass.size();
        }
    };
}