#include <iostream>
#include <cmath>

#include "nbody/initial_conditions.hpp"
#include "nbody/diagnostics.hpp"
#include "nbody/cuda/simulator.cuh"

#include "test_utils.hpp"

using namespace nbody;

namespace
{
    void test_initialization()
    {
        const auto particles = make_two_body_orbit();

        cuda::CudaSimulator simulator(particles);

        require(simulator.size() == 2,
                "Incorrect particle count.");

        require(simulator.step_count() == 0,
                "Incorrect initial step count.");

        require_near(simulator.time(), 0.0);

        const auto result = simulator.download();

        const Real d = 2.0;

        const Real r2 =
            d * d + default_softening * default_softening;

        const Real expected =
            gravitational_constant * d /
            (r2 * std::sqrt(r2));

        require_near(result.ax[0], expected);
        require_near(result.ax[1], -expected);
    }

    void test_step()
    {
        cuda::CudaSimulator simulator(make_two_body_orbit());

        simulator.step();
        simulator.synchronize();

        require(simulator.step_count() == 1,
                "Incorrect step count.");

        require_near(
            simulator.time(),
            default_timestep);
    }

    void test_run()
    {
        cuda::CudaSimulator simulator(make_two_body_orbit());

        constexpr Index steps = 1000;

        simulator.run(steps);
        simulator.synchronize();

        require(simulator.step_count() == steps,
                "Incorrect step count.");

        require_near(
            simulator.time(),
            steps * default_timestep);
    }

    void test_free_particle()
    {
        Particles particles(1);

        particles.x[0] = 1.0;
        particles.vx[0] = 2.0;

        cuda::CudaSimulator simulator(particles);

        constexpr Index steps = 1000;

        simulator.run(steps);

        const auto result = simulator.download();

        const Real expected =
            1.0 + 2.0 * steps * default_timestep;

        require_near(result.x[0], expected);
        require_near(result.vx[0], 2.0);
        require_near(result.ax[0], 0.0);
    }

    void test_download()
    {
        cuda::CudaSimulator simulator(
            make_random_system(257));

        simulator.run(10);

        const auto allocated = simulator.download();

        Particles preallocated(simulator.size());

        simulator.download(preallocated);

        for (Index i = 0; i < simulator.size(); ++i)
        {
            require_near(allocated.x[i], preallocated.x[i], 0.0);
            require_near(allocated.y[i], preallocated.y[i], 0.0);
            require_near(allocated.z[i], preallocated.z[i], 0.0);

            require_near(allocated.vx[i], preallocated.vx[i], 0.0);
            require_near(allocated.vy[i], preallocated.vy[i], 0.0);
            require_near(allocated.vz[i], preallocated.vz[i], 0.0);

            require_near(allocated.ax[i], preallocated.ax[i], 0.0);
            require_near(allocated.ay[i], preallocated.ay[i], 0.0);
            require_near(allocated.az[i], preallocated.az[i], 0.0);

            require_near(allocated.mass[i], preallocated.mass[i], 0.0);
        }
    }

    void test_energy_conservation()
    {
        cuda::CudaSimulator simulator(make_two_body_orbit());

        const auto initial =
            compute_diagnostics(simulator.download());

        constexpr Index steps = 10000;

        simulator.run(steps);

        const auto final =
            compute_diagnostics(simulator.download());

        const Real relative_error =
            std::abs(final.total_energy - initial.total_energy) /
            std::abs(initial.total_energy);

        require(
            relative_error < 1e-6,
            "Excessive energy error.");

        std::cout << "Relative energy error: "
                  << relative_error << '\n';
    }

    void test_empty_system()
    {
        cuda::CudaSimulator simulator(Particles{0});

        simulator.run(10);

        const auto result = simulator.download();

        require(result.size() == 0,
                "Expected empty particle system.");

        require(simulator.step_count() == 10,
                "Incorrect step count.");
    }
}

int main()
{
    test_initialization();
    test_step();
    test_run();
    test_free_particle();
    test_download();
    test_energy_conservation();
    test_empty_system();

    std::cout << "All CUDA simulator tests passed.\n";

    return 0;
}