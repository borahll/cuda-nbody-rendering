#include "nbody/force.hpp"
#include "nbody/integrator.hpp"
#include "test_utils.hpp"

using namespace nbody;

void test_kick()
{
    Particles p(1);

    p.vx[0] = 1.0;
    p.ax[0] = 2.0;

    constexpr Real dt = 0.5;

    kick(p, dt);

    require_near(p.vx[0], 2.0);
    require_near(p.vy[0], 0.0);
    require_near(p.vz[0], 0.0);
}

void test_drift()
{
    Particles p(1);

    p.x[0] = 1.0;
    p.vx[0] = 2.0;

    constexpr Real dt = 0.5;

    drift(p, dt);

    require_near(p.x[0], 2.0);
    require_near(p.y[0], 0.0);
    require_near(p.z[0], 0.0);
}

void test_free_particle()
{
    Particles p(1);

    p.x[0] = 1.0;
    p.vx[0] = 2.0;

    constexpr Index steps = 100;

    compute_accelerations(p);

    for (Index i = 0; i < steps; ++i)
    {
        leapfrog_step(p);
    }

    constexpr Real expected =
        1.0 + 2.0 * steps * default_timestep;

    require_near(p.x[0], expected);
    require_near(p.vx[0], 2.0);
    require_near(p.ax[0], 0.0);
}

int main()
{
    test_kick();
    test_drift();
    test_free_particle();

    return 0;
}