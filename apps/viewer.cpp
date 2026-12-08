#include "nbody/simulator.hpp"
#include "nbody/initial_conditions.hpp"
#include "nbody/rendering/renderer.hpp"

int main()
{
    nbody::Simulator simulator(
        nbody::make_random_system(1000));

    nbody::Renderer renderer;

    constexpr nbody::Index steps_per_frame = 1;

    while (!renderer.should_close())
    {
        renderer.poll_events();

        if (!renderer.paused())
        {
            simulator.run(steps_per_frame);
        }

        renderer.render(simulator.particles());
    }

    return 0;
}