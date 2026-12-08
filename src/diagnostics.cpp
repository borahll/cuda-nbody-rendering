#include "nbody/diagnostics.hpp"

#include <cmath>
namespace nbody
{
    Real kinetic_energy(const Particles &particles)
    {
        Real k_energy = 0.0;
        for (Index i = 0; i < particles.size(); i++)
        {
            k_energy += particles.mass[i] * particles.vx[i] * particles.vx[i];
            k_energy += particles.mass[i] * particles.vy[i] * particles.vy[i];
            k_energy += particles.mass[i] * particles.vz[i] * particles.vz[i];
        }
        return k_energy / 2;
    }
    Real potential_energy(
        const Particles &particles)
    {
        Real energy = 0.0;

        const Index n = particles.size();
        const Real eps2 = default_softening * default_softening;

        for (Index i = 0; i < n; ++i)
        {
            for (Index j = i + 1; j < n; ++j)
            {
                const Real dx = particles.x[j] - particles.x[i];
                const Real dy = particles.y[j] - particles.y[i];
                const Real dz = particles.z[j] - particles.z[i];

                const Real r2 = dx * dx + dy * dy + dz * dz + eps2;

                energy -= gravitational_constant * particles.mass[i] * particles.mass[j] / std::sqrt(r2);
            }
        }

        return energy;
    }
    Diagnostic compute_diagnostics(
        const Particles &particles)
    {
        Diagnostic result{};

        result.kinetic_energy = kinetic_energy(particles);

        result.potential_energy =
            potential_energy(particles);

        result.total_energy =
            result.kinetic_energy + result.potential_energy;

        for (Index i = 0; i < particles.size(); ++i)
        {
            const Real m = particles.mass[i];

            const Real x = particles.x[i];
            const Real y = particles.y[i];
            const Real z = particles.z[i];

            const Real vx = particles.vx[i];
            const Real vy = particles.vy[i];
            const Real vz = particles.vz[i];

            result.total_mass += m;

            // Linear momentum
            result.linear_momentum[0] += m * vx;
            result.linear_momentum[1] += m * vy;
            result.linear_momentum[2] += m * vz;

            // Angular momentum
            result.angular_momentum[0] += m * (y * vz - z * vy);
            result.angular_momentum[1] += m * (z * vx - x * vz);
            result.angular_momentum[2] += m * (x * vy - y * vx);

            // Mass-weighted positions
            result.center_of_mass[0] += m * x;
            result.center_of_mass[1] += m * y;
            result.center_of_mass[2] += m * z;
        }

        if (result.total_mass > 0.0)
        {
            for (auto &coordinate : result.center_of_mass)
            {
                coordinate /= result.total_mass;
            }
        }

        return result;
    }

}