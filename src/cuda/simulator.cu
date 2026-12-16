/*

#pragma once

#include "nbody/cuda/device_particles.cuh"

namespace nbody::cuda
{
    class CudaSimulator
    {
    public:
        explicit CudaSimulator( const Particles &particles);

        void step();
        void run(Index index);
        void synchronize() const;

        [[nodiscard]] const DeviceParticles &particles() const noexcept;

        [[nodiscard]] const Particles &download() const;
        void download(Particles &particles) const;

        [[nodiscard]] Index step_count() const noexcept;
        [[nodiscard]] Index size() const noexcept;
        [[nodiscard]] Real time() const noexcept;

    private:
        DeviceParticles _particles;
        Index _step_count = 0;
    };
}
*/
#include "nbody/cuda/simulator.cuh"
#include "nbody/cuda/integrator.cuh"
#include "nbody/cuda/cuda_check.cuh"
#include "nbody/cuda/force.cuh"

namespace nbody::cuda
{
    CudaSimulator::CudaSimulator(const Particles &particles) : _particles(particles)
    {
        compute_accelerations(this->_particles);
    }
    void CudaSimulator::step()
    {
        leapfrog_step(this->_particles);

        this->_step_count++;
    }

    void CudaSimulator::run(Index steps)
    {
        for (Index i = 0; i < steps; i++)
        {
            this->step();
        }
    }
    void CudaSimulator::synchronize() const
    {
        CUDA_CHECK(cudaDeviceSynchronize());
    }
    const DeviceParticles &CudaSimulator::particles() const noexcept
    {
        return this->_particles;
    }
    Real CudaSimulator::time() const noexcept
    {
        return static_cast<Real>(_step_count) * default_timestep;
    }
    Index CudaSimulator::size() const noexcept
    {
        return _particles.size();
    }
    Particles CudaSimulator::download() const
    {
        synchronize();

        return _particles.download();
    }

    void CudaSimulator::download(Particles &particles) const
    {
        synchronize();

        _particles.download(particles);
    }
    Index CudaSimulator::step_count() const noexcept
    {
        return _step_count;
    }
}