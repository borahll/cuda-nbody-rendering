#include "nbody/cuda/force.cuh"
#include <cmath>
#include "nbody/cuda/cuda_check.cuh"
#include <stdexcept>

namespace nbody::cuda
{

    namespace
    {
        const unsigned block_size = 256;
        __global__ void compute_accelerations_kernel(DeviceParticleView particles)
        {
            const Index i = static_cast<Index>(blockDim.x * blockIdx.x + threadIdx.x);
            if (i >= particles.count)
            {
                return;
            }
            Real ax = 0.0;
            Real ay = 0.0;
            Real az = 0.0;
            Real xi = particles.x[i];
            Real yi = particles.y[i];
            Real zi = particles.z[i];
            for (Index j = 0; j < particles.count; ++j)
            {
                if (i == j)
                    continue;
                Real dx = particles.x[j] - xi;
                Real dy = particles.y[j] - yi;
                Real dz = particles.z[j] - zi;

                Real r_squared = dx * dx + dy * dy + dz * dz + default_softening * default_softening;
                Real inv_r = 1.0 / (std::sqrt(r_squared));
                Real s = gravitational_constant * particles.mass[j] * inv_r * inv_r * inv_r;
                ax += s * dx;
                ay += s * dy;
                az += s * dz;
            }
            particles.ax[i] = ax;
            particles.ay[i] = ay;
            particles.az[i] = az;
        }
    }

    void compute_accelerations(DeviceParticles &particles)
    {
        const Index n = particles.size();
        if (n == 0)
            return;
        const auto gridsize = static_cast<unsigned>((n + block_size - 1) / block_size);
        compute_accelerations_kernel<<<gridsize, block_size>>>(particles.view());
        CUDA_CHECK(cudaGetLastError());
    }

}
