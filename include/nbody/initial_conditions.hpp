#pragma once

#include <cstdint>
#include "nbody/particles.hpp"

namespace nbody
{

    [[nodiscard]] Particles make_two_body_orbit(
        Real mass = 1.0,
        Real separation = 2.0,
        Real softening = default_softening);

    [[nodiscard]] Particles make_random_system(
        Index n,
        Real radius = 1.0,
        std::uint64_t seed = 42);

}