#pragma once

#include "nbody/cuda/device_particles.cuh"

namespace nbody::cuda
{
    void compute_accelerations(DeviceParticles &particles);
}