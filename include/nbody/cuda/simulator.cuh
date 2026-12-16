#pragma once

#include "nbody/cuda/device_particles.cuh"

namespace nbody::cuda
{
    class CudaSimulator
    {
    public:
        explicit CudaSimulator(const Particles &particles);

        void step();
        void run(Index index);
        void synchronize() const;

        [[nodiscard]] const DeviceParticles &particles() const noexcept;

        [[nodiscard]] Particles download() const;
        void download(Particles &particles) const;

        [[nodiscard]] Index step_count() const noexcept;
        [[nodiscard]] Index size() const noexcept;
        [[nodiscard]] Real time() const noexcept;

    private:
        DeviceParticles _particles;
        Index _step_count = 0;
    };
}