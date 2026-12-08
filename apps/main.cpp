#include <iostream>
#include <iomanip>
#include <cmath>

#include "nbody/simulator.hpp"
#include "nbody/initial_conditions.hpp"
#include "nbody/diagnostics.hpp"

int main()
{
    nbody::Simulator simulator(
        nbody::make_two_body_orbit());

    const auto initial =
        nbody::compute_diagnostics(simulator.particles());

    constexpr nbody::Index steps = 100000;

    std::cout << std::scientific << std::setprecision(8);

    for (nbody::Index i = 0; i < steps; ++i)
    {
        simulator.step();

        if (simulator.step_count() % 10000 == 0)
        {
            const auto current =
                nbody::compute_diagnostics(
                    simulator.particles());

            const auto relative_error =
                std::abs(
                    current.total_energy -
                    initial.total_energy) /
                std::abs(initial.total_energy);

            std::cout
                << "Step: " << simulator.step_count()
                << " | Time: " << simulator.time()
                << " | Energy: " << current.total_energy
                << " | Error: " << relative_error
                << '\n';
        }
    }

    return 0;
}