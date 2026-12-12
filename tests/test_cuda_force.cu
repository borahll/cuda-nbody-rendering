#include <iostream>
#include <array>
#include <cmath>

#include "nbody/particles.hpp"
#include "nbody/force.hpp"
#include "nbody/initial_conditions.hpp"

#include "nbody/cuda/force.cuh"
#include "nbody/cuda/device_particles.cuh"
#include "nbody/cuda/cuda_check.cuh"

#include "test_utils.hpp"

using namespace nbody;

void compare_accelerations(
    const Particles &cpu,
    const Particles &gpu)
{
    require(
        cpu.size() == gpu.size(),
        "Particle count mismatch.");

    constexpr Real atol = 1e-10;
    constexpr Real rtol = 1e-10;

    const auto compare = [&](Real expected, Real actual)
    {
        const Real tolerance =
            atol + rtol * std::abs(expected);

        require_near(actual, expected, tolerance);
    };

    for (Index i = 0; i < cpu.size(); ++i)
    {
        compare(cpu.ax[i], gpu.ax[i]);
        compare(cpu.ay[i], gpu.ay[i]);
        compare(cpu.az[i], gpu.az[i]);
    }
}

void validate_force(Particles particles)
{
    // Upload initial conditions to GPU
    cuda::DeviceParticles device(particles);

    // CPU reference calculation
    nbody::compute_accelerations(particles);

    // GPU calculation
    cuda::compute_accelerations(device);

    // Wait for GPU completion and check execution errors
    CUDA_CHECK(cudaDeviceSynchronize());

    // Download GPU results
    const auto result = device.download();

    // Compare CPU and GPU accelerations
    compare_accelerations(particles, result);
}

void test_empty_system()
{
    Particles p(0);

    validate_force(p);
}

void test_single_body()
{
    Particles p(1);

    p.mass[0] = 1.0;

    validate_force(p);
}

void test_two_bodies()
{
    auto p = make_two_body_orbit();

    validate_force(p);
}

void test_unequal_masses()
{
    Particles p(2);

    p.x[0] = -1.0;
    p.x[1] = 1.0;

    p.mass[0] = 2.0;
    p.mass[1] = 5.0;

    validate_force(p);
}

void test_overlapping_bodies()
{
    Particles p(2);

    p.mass[0] = 1.0;
    p.mass[1] = 2.0;

    validate_force(p);
}

void test_random_systems()
{
    constexpr std::array<Index, 10> counts{
        32,
        255,
        256,
        257,
        511,
        512,
        513,
        1024,
        2048,
        4096};

    for (const Index n : counts)
    {
        auto p = make_random_system(n);

        validate_force(p);

        std::cout << "Validated "
                  << n
                  << " bodies.\n";
    }
}

int main()
{
    test_empty_system();
    test_single_body();
    test_two_bodies();
    test_unequal_masses();
    test_overlapping_bodies();
    test_random_systems();

    std::cout << "All CUDA force tests passed.\n";

    return 0;
}