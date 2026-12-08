#pragma once
#include <nbody/integrator.hpp>

namespace nbody
{
    class Simulator
    {
    public:
        explicit Simulator(Particles _particles);
        void step();
        void run(Index index);
        [[nodiscard]] const Particles &particles() const noexcept;
        [[nodiscard]] Real time() const noexcept;
        [[nodiscard]] Index step_count() const noexcept;

    private:
        Particles _particles;
        Real _time = 0.0;
        Index _step_count = 0;
    };
}
