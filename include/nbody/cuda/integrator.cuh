#pragma once

#include "nbody/cuda/device_particles.cuh"

namespace nbody::cuda
{
    void kick(DeviceParticles &particles, Real dt);
    void drift(DeviceParticles &particles, Real dt);
    void leapfrog_step(DeviceParticles &particles);
}