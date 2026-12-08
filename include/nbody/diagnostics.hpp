#pragma once

#include "nbody/particles.hpp"

namespace nbody
{
    struct Diagnostic
    {
        Real kinetic_energy;
        Real potential_energy;
        Real total_mass;
        Real total_energy;
        Vec3 linear_momentum;
        Vec3 angular_momentum;
        Vec3 center_of_mass;
    };

    [[nodiscard]] Real kinetic_energy(const Particles &particles);
    [[nodiscard]] Real potential_energy(const Particles &particles);
    [[nodiscard]] Diagnostic compute_diagnostics(const Particles &particles);
}