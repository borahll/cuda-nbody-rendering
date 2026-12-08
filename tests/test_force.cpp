#include "nbody/force.hpp"
#include "test_utils.hpp"

using namespace nbody;

void test_single_body()
{
    Particles p(1);

    compute_accelerations(p);

    require_near(p.ax[0], 0.0);
    require_near(p.ay[0], 0.0);
    require_near(p.az[0], 0.0);
}

void test_two_bodies()
{
    Particles p(2);

    p.x[0] = 0.0;
    p.x[1] = 2.0;

    p.mass[0] = 1.0;
    p.mass[1] = 1.0;

    compute_accelerations(p);

    const Real d = 2.0;
    const Real r2 = d * d + default_softening * default_softening;

    const Real expected =
        gravitational_constant * d / (r2 * std::sqrt(r2));

    require_near(p.ax[0], expected);
    require_near(p.ax[1], -expected);

    require_near(p.ay[0], 0.0);
    require_near(p.az[0], 0.0);
    require_near(p.ay[1], 0.0);
    require_near(p.az[1], 0.0);
}

void test_unequal_masses()
{
    Particles p(2);

    p.x[1] = 1.0;

    p.mass[0] = 2.0;
    p.mass[1] = 3.0;

    compute_accelerations(p);

    const Real r2 = 1.0 + default_softening * default_softening;

    const Real factor =
        gravitational_constant / (r2 * std::sqrt(r2));

    require_near(p.ax[0], 3.0 * factor);
    require_near(p.ax[1], -2.0 * factor);

    require_near(
        p.mass[0] * p.ax[0] +
            p.mass[1] * p.ax[1],
        0.0);
}

void test_softening()
{
    Particles p(2);

    // Both particles occupy the same position.
    compute_accelerations(p);

    for (Index i = 0; i < p.size(); ++i)
    {
        require_near(p.ax[i], 0.0);
        require_near(p.ay[i], 0.0);
        require_near(p.az[i], 0.0);
    }
}

int main()
{
    test_single_body();
    test_two_bodies();
    test_unequal_masses();
    test_softening();
}