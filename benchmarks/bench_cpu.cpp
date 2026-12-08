#include <iostream>
#include <iomanip>
#include <array>
#include <utility>

#include "nbody/particles.hpp"
#include "nbody/force.hpp"
#include "nbody/integrator.hpp"
#include "nbody/simulator.hpp"
#include "nbody/initial_conditions.hpp"

#include "benchmark_utils.hpp"

using namespace nbody;
using namespace nbody::benchmarks;

struct BenchmarkConfig
{
    Index bodies;
    Index steps;
};

struct BenchmarkResult
{
    Index bodies;
    Index steps;

    double initialization_ms;
    double force_ms;
    double kick_ms;
    double drift_ms;

    double timestep_ms;
    double total_ms;

    double interactions_per_second;
    double steps_per_second;
};

void benchmark_components(
    BenchmarkResult &result,
    Index repetitions,
    Index warmup_steps)
{
    auto particles = make_random_system(result.bodies);

    compute_accelerations(particles);

    // Warmup
    for (Index i = 0; i < warmup_steps; ++i)
    {
        leapfrog_step(particles);
    }

    double force_total = 0.0;
    double kick_total = 0.0;
    double drift_total = 0.0;

    constexpr Real half_dt = default_timestep * 0.5;

    for (Index i = 0; i < repetitions; ++i)
    {
        // First half-kick
        kick_total += measure_ms([&]
                                 { kick(particles, half_dt); });

        // Drift
        drift_total += measure_ms([&]
                                  { drift(particles, default_timestep); });

        // Force calculation
        force_total += measure_ms([&]
                                  { compute_accelerations(particles); });

        // Second half-kick
        kick_total += measure_ms([&]
                                 { kick(particles, half_dt); });
    }

    result.force_ms = force_total / repetitions;
    result.kick_ms = kick_total / repetitions;
    result.drift_ms = drift_total / repetitions;

    const double n = static_cast<double>(result.bodies);
    const double interactions = n * (n - 1.0);

    result.interactions_per_second =
        interactions / (result.force_ms / 1000.0);
}

BenchmarkResult benchmark_simulation(
    Index bodies,
    Index steps,
    Index warmup_steps = 3)
{
    BenchmarkResult result{};

    result.bodies = bodies;
    result.steps = steps;

    // Initialization
    const auto start = Clock::now();

    auto particles = make_random_system(bodies);

    Simulator simulator(std::move(particles));

    const auto end = Clock::now();

    result.initialization_ms =
        std::chrono::duration<double, std::milli>(
            end - start)
            .count();

    // Warmup
    simulator.run(warmup_steps);

    // End-to-end simulation benchmark
    result.total_ms = measure_ms([&]
                                 { simulator.run(steps); });

    result.timestep_ms =
        result.total_ms / steps;

    result.steps_per_second =
        1000.0 / result.timestep_ms;

    // Independent component benchmark
    benchmark_components(result, steps, warmup_steps);

    return result;
}

void print_result(const BenchmarkResult &result)
{
    const double force_percentage =
        100.0 * result.force_ms /
        (result.force_ms + result.kick_ms + result.drift_ms);

    std::cout << std::fixed << std::setprecision(6);

    std::cout
        << "\n----------------------------------------\n"
        << "Bodies:              " << result.bodies << '\n'
        << "Steps:               " << result.steps << '\n'
        << "----------------------------------------\n"
        << "Initialization:      " << result.initialization_ms << " ms\n"
        << "Force:               " << result.force_ms << " ms\n"
        << "Kick (combined):     " << result.kick_ms << " ms\n"
        << "Drift:               " << result.drift_ms << " ms\n"
        << "Average timestep:    " << result.timestep_ms << " ms\n"
        << "Total simulation:    " << result.total_ms << " ms\n"
        << "Force percentage:    " << force_percentage << " %\n"
        << "Interactions/s:      "
        << result.interactions_per_second / 1e6 << " M\n"
        << "Timesteps/s:         " << result.steps_per_second << '\n';

    std::cout << std::flush;
}

int main()
{
    constexpr Index warmup_steps = 3;

    constexpr std::array configs{
        BenchmarkConfig{100, 1000},
        BenchmarkConfig{500, 200},
        BenchmarkConfig{1000, 100},
        BenchmarkConfig{2000, 50},
        BenchmarkConfig{5000, 20},
        BenchmarkConfig{10000, 10}};

    std::cout
        << "========================================\n"
        << "Sequential CPU N-Body Benchmark\n"
        << "========================================\n"
        << "Timestep:       " << default_timestep << '\n'
        << "Softening:      " << default_softening << '\n'
        << "Warmup steps:   " << warmup_steps << '\n'
        << "Precision:      " << sizeof(Real) * 8 << " bits\n";

    const double total_benchmark_ms = measure_ms([&]
                                                 {
        for (const auto& config : configs) {
            const auto result = benchmark_simulation(
                config.bodies,
                config.steps,
                warmup_steps
            );

            print_result(result);
        } });

    std::cout
        << "\n========================================\n"
        << "Benchmark completed.\n"
        << "Total benchmark runtime: "
        << total_benchmark_ms / 1000.0 << " s\n"
        << "========================================\n";

    return 0;
}