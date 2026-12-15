#include <iostream>
#include <cmath>
#include <utility>
#include <array>

#include "nbody/force.hpp"
#include "nbody/integrator.hpp"
#include "nbody/initial_conditions.hpp"

#include "nbody/cuda/force.cuh"
#include "nbody/cuda/integrator.cuh"
#include "nbody/cuda/device_particles.cuh"
#include "nbody/cuda/cuda_check.cuh"

#include "test_utils.hpp"

using namespace nbody;

namespace
{

    void test_kick()
    {
        Particles p(1);

        p.vx[0] = 1.0;
        p.vy[0] = 2.0;
        p.vz[0] = 3.0;

        p.ax[0] = 2.0;
        p.ay[0] = -4.0;
        p.az[0] = 6.0;

        cuda::DeviceParticles device(p);

        cuda::kick(device, 0.5);

        CUDA_CHECK(cudaDeviceSynchronize());

        const auto result = device.download();

        require_near(result.vx[0], 2.0);
        require_near(result.vy[0], 0.0);
        require_near(result.vz[0], 6.0);
    }

    void test_drift()
    {
        Particles p(1);

        p.x[0] = 1.0;
        p.y[0] = 2.0;
        p.z[0] = 3.0;

        p.vx[0] = 2.0;
        p.vy[0] = -4.0;
        p.vz[0] = 6.0;

        cuda::DeviceParticles device(p);

        cuda::drift(device, 0.5);

        CUDA_CHECK(cudaDeviceSynchronize());

        const auto result = device.download();

        require_near(result.x[0], 2.0);
        require_near(result.y[0], 0.0);
        require_near(result.z[0], 6.0);
    }

    void test_free_particle()
    {
        Particles p(1);

        p.x[0] = 1.0;
        p.vx[0] = 2.0;

        cuda::DeviceParticles device(p);

        cuda::compute_accelerations(device);

        constexpr Index steps = 100;

        for (Index i = 0; i < steps; ++i)
        {
            cuda::leapfrog_step(device);
        }

        CUDA_CHECK(cudaDeviceSynchronize());

        const auto result = device.download();

        constexpr Real expected =
            1.0 + 2.0 * steps * default_timestep;

        require_near(result.x[0], expected);
        require_near(result.vx[0], 2.0);
        require_near(result.ax[0], 0.0);

        require_near(result.y[0], 0.0);
        require_near(result.z[0], 0.0);

        require_near(result.vy[0], 0.0);
        require_near(result.vz[0], 0.0);

        require_near(result.ay[0], 0.0);
        require_near(result.az[0], 0.0);
    }

    void compare_particles(
        const Particles &cpu,
        const Particles &gpu)
    {
        require(
            cpu.size() == gpu.size(),
            "Particle count mismatch.");

        constexpr Real atol = 1e-10;
        constexpr Real rtol = 1e-8;

        const auto compare = [&](Real expected, Real actual)
        {
            require(
                std::isfinite(expected) && std::isfinite(actual),
                "Non-finite particle value.");

            const Real tolerance =
                atol + rtol * std::abs(expected);

            require_near(actual, expected, tolerance);
        };

        for (Index i = 0; i < cpu.size(); ++i)
        {
            // Positions
            compare(cpu.x[i], gpu.x[i]);
            compare(cpu.y[i], gpu.y[i]);
            compare(cpu.z[i], gpu.z[i]);

            // Velocities
            compare(cpu.vx[i], gpu.vx[i]);
            compare(cpu.vy[i], gpu.vy[i]);
            compare(cpu.vz[i], gpu.vz[i]);

            // Accelerations
            compare(cpu.ax[i], gpu.ax[i]);
            compare(cpu.ay[i], gpu.ay[i]);
            compare(cpu.az[i], gpu.az[i]);

            // Masses must remain unchanged
            require_near(cpu.mass[i], gpu.mass[i], 0.0);
        }
    }

    void validate_integration(
        Particles particles,
        Index steps)
    {
        cuda::DeviceParticles device(particles);

        // Calculate initial accelerations
        nbody::compute_accelerations(particles);
        cuda::compute_accelerations(device);

        // CPU reference simulation
        for (Index i = 0; i < steps; ++i)
        {
            nbody::leapfrog_step(particles);
        }

        // CUDA simulation
        for (Index i = 0; i < steps; ++i)
        {
            cuda::leapfrog_step(device);
        }

        CUDA_CHECK(cudaDeviceSynchronize());

        const auto result = device.download();

        compare_particles(particles, result);
    }

    void test_empty_system()
    {
        validate_integration(Particles(0), 10);
    }

    void test_two_body_orbit()
    {
        validate_integration(
            make_two_body_orbit(),
            10000);
    }

    void test_random_systems()
    {
        constexpr std::array<Index, 8> counts{
            32, 255, 256, 257,
            511, 512, 513, 1024};

        constexpr std::array<Index, 5> step_counts{
            1, 5, 10, 50, 100};

        for (const Index steps : step_counts)
        {
            for (const Index n : counts)
            {
                std::cout << "Testing " << n
                          << " bodies, " << steps
                          << " timesteps..."
                          << std::endl;

                validate_integration(
                    make_random_system(n),
                    steps);
            }
        }
    }

} // Anonymous namespace

int main()
{
    test_kick();
    test_drift();
    test_free_particle();
    test_empty_system();
    test_two_body_orbit();
    test_random_systems();

    std::cout << "All CUDA integrator tests passed.\n";

    return 0;
}