#pragma once

#include "particles.hpp"

namespace nbody
{
    void kick(Particles &particles, Real dt);
    void drift(Particles &particles, Real dt);

    void leapfrog_step(Particles &particles);
}