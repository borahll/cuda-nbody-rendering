#pragma once

#include "nbody/cuda/device_buffer.cuh"
#include "nbody/particles.hpp"
namespace nbody::cuda
{
    // For internal memory access in kernels
    struct DeviceParticleView
    {
        Real *x;
        Real *y;
        Real *z;
        Real *vx;
        Real *vy;
        Real *vz;
        Real *ax;
        Real *ay;
        Real *az;
        Real *mass;
        Index count;
    };
    class DeviceParticles
    {
    public:
        explicit DeviceParticles(Index n);
        explicit DeviceParticles(const Particles &particles);
        [[nodiscard]] Index size() const noexcept;
        void upload(const Particles &particles);
        void download(Particles &particles) const;
        [[nodiscard]] Particles download() const;
        [[nodiscard]] DeviceParticleView view() noexcept;

    private:
        DeviceBuffer<Real> _x, _y, _z;
        DeviceBuffer<Real> _vx, _vy, _vz;
        DeviceBuffer<Real> _ax, _ay, _az;
        DeviceBuffer<Real> _mass;
    };

}