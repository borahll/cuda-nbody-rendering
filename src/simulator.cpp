#include "nbody/simulator.hpp"
#include "nbody/force.hpp"
#include "nbody/integrator.hpp"

#include <utility>
#include <stdexcept>
#include <cmath>

namespace nbody
{
    Simulator::Simulator(Particles particles) : _particles(std::move(particles))
    {
        compute_accelerations(_particles);
    }
    void Simulator::step()
    {
        leapfrog_step(_particles);
        _time += default_timestep;
        _step_count += 1;
    }
    void Simulator::run(Index steps)
    {
        for (Index i = 0; i < steps; ++i)
        {
            step();
        }
    }

    const Particles &Simulator::particles() const noexcept
    {
        return _particles;
    }

    Real Simulator::time() const noexcept
    {
        return _time;
    }

    Index Simulator::step_count() const noexcept
    {
        return _step_count;
    }
}