#include "nbody/cuda/force.cuh"
#include "nbody/cuda/integrator.cuh"
#include "nbody/cuda/cuda_check.cuh"

namespace nbody::cuda
{
    namespace
    {
        constexpr unsigned block_size = 256;
        __global__ void kick_kernel(DeviceParticleView particles, Real dt)
        {
            const Index i =
                static_cast<Index>(blockIdx.x) * blockDim.x + threadIdx.x;
            if (i >= particles.count)
            {
                return;
            }
            particles.vx[i] += particles.ax[i] * dt;
            particles.vy[i] += particles.ay[i] * dt;
            particles.vz[i] += particles.az[i] * dt;
        }
        __global__ void drift_kernel(DeviceParticleView particles, Real dt)
        {
            const Index i =
                static_cast<Index>(blockIdx.x) * blockDim.x + threadIdx.x;
            if (i >= particles.count)
            {
                return;
            }
            particles.x[i] += particles.vx[i] * dt;
            particles.y[i] += particles.vy[i] * dt;
            particles.z[i] += particles.vz[i] * dt;
        }
    }
    void kick(DeviceParticles &particles, Real dt)
    {
        const Index n = particles.size();
        if (n == 0)
            return;
        const auto gridsize = static_cast<unsigned>((n + block_size - 1) / block_size);
        kick_kernel<<<gridsize, block_size>>>(particles.view(), dt);
        CUDA_CHECK(cudaGetLastError());
    }
    void drift(DeviceParticles &particles, Real dt)
    {
        const Index n = particles.size();
        if (n == 0)
            return;
        const auto gridsize = static_cast<unsigned>((n + block_size - 1) / block_size);
        drift_kernel<<<gridsize, block_size>>>(particles.view(), dt);
        CUDA_CHECK(cudaGetLastError());
    }
    void leapfrog_step(DeviceParticles &particles)
    {
        constexpr Real half_dt = default_timestep / 2;
        kick(particles, half_dt);
        drift(particles, default_timestep);
        compute_accelerations(particles);
        kick(particles, half_dt);
    }
}