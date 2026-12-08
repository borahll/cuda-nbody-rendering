#include <cmath>

#include "nbody/simulator.hpp"
#include "nbody/initial_conditions.hpp"
#include "nbody/diagnostics.hpp"
#include "test_utils.hpp"
#include <iostream>
using namespace nbody;

void test_simulation_time()
{
    Simulator simulator(make_two_body_orbit());

    constexpr Index steps = 1000;

    simulator.run(steps);

    require_near(
        simulator.time(),
        steps * default_timestep);

    require(
        simulator.step_count() == steps,
        "Incorrect simulation step count.");
}
void test_orbit_conservation()
{
    Simulator simulator(make_two_body_orbit());

    const auto initial =
        compute_diagnostics(simulator.particles());

    constexpr Index steps = 10000;

    for (Index i = 0; i < steps; ++i)
    {
        simulator.step();
        if ((i + 1) % 1000 == 0)
        {
            const auto &p = simulator.particles();

            const Real separation = std::hypot(
                p.x[1] - p.x[0],
                p.y[1] - p.y[0],
                p.z[1] - p.z[0]);

            std::cout << "Step: " << i + 1
                      << " | Separation: " << separation
                      << " | Error: " << std::abs(separation - 2.0)
                      << '\n';
        }

        if ((i + 1) % 100 == 0)
        {
            const auto current =
                compute_diagnostics(simulator.particles());

            const Real energy_error =
                std::abs(
                    current.total_energy -
                    initial.total_energy) /
                std::abs(initial.total_energy);

            require(
                energy_error < 1e-6,
                "Excessive energy error.");

            for (Index axis = 0; axis < 3; ++axis)
            {
                require_near(
                    current.linear_momentum[axis],
                    initial.linear_momentum[axis]);

                require_near(
                    current.angular_momentum[axis],
                    initial.angular_momentum[axis]);
            }
        }
    }

    const auto &p = simulator.particles();

    const Real dx = p.x[1] - p.x[0];
    const Real dy = p.y[1] - p.y[0];
    const Real dz = p.z[1] - p.z[0];

    const Real separation =
        std::sqrt(dx * dx + dy * dy + dz * dz);

    require_near(separation, 2.0, 1e-5);
}

int main()
{
    test_simulation_time();
    test_orbit_conservation();
}