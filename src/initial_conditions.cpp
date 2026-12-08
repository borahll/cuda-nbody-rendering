#include "nbody/initial_conditions.hpp"

#include <cmath>
#include <random>
#include <stdexcept>

namespace nbody
{

    Particles make_two_body_orbit(
        Real mass,
        Real separation,
        Real softening)
    {
        if (mass <= 0.0 || separation <= 0.0)
            throw std::invalid_argument(
                "Mass and separation must be positive.");

        Particles particles(2);

        const Real radius = separation * 0.5;

        const Real r2 = separation * separation + softening * softening;

        const Real velocity = std::sqrt(
            gravitational_constant * mass * separation * separation / (2.0 * r2 * std::sqrt(r2)));

        // Positions
        particles.x[0] = -radius;
        particles.x[1] = radius;

        // Velocities
        particles.vy[0] = velocity;
        particles.vy[1] = -velocity;

        // Masses
        particles.mass[0] = mass;
        particles.mass[1] = mass;

        return particles;
    }

    Particles make_random_system(
        Index n,
        Real radius,
        std::uint64_t seed)
    {
        if (n == 0 || radius <= 0.0)
            throw std::invalid_argument(
                "Particle count and radius must be positive.");

        Particles particles(n);

        std::mt19937_64 generator(seed);

        std::uniform_real_distribution<Real> distribution(
            -radius, radius);

        const Real radius2 = radius * radius;
        const Real mass = 1.0 / static_cast<Real>(n);

        for (Index i = 0; i < n; ++i)
        {
            Real x, y, z;

            // Rejection sampling
            do
            {
                x = distribution(generator);
                y = distribution(generator);
                z = distribution(generator);
            } while (x * x + y * y + z * z > radius2);

            particles.x[i] = x;
            particles.y[i] = y;
            particles.z[i] = z;

            particles.mass[i] = mass;
        }

        return particles;
    }

}