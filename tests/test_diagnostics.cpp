#include "nbody/diagnostics.hpp"
#include "test_utils.hpp"

using namespace nbody;

void test_kinetic_energy()
{
    Particles p(1);

    p.mass[0] = 2.0;
    p.vx[0] = 3.0;

    require_near(kinetic_energy(p), 9.0);
}

void test_potential_energy()
{
    Particles p(2);

    p.x[1] = 2.0;

    p.mass[0] = 2.0;
    p.mass[1] = 3.0;

    const Real r2 = 4.0 + default_softening * default_softening;

    const Real expected =
        -gravitational_constant * 6.0 / std::sqrt(r2);

    require_near(potential_energy(p), expected);
}

void test_center_of_mass()
{
    Particles p(2);

    p.x[0] = 0.0;
    p.x[1] = 4.0;

    p.mass[0] = 1.0;
    p.mass[1] = 3.0;

    const auto d = compute_diagnostics(p);

    require_near(d.total_mass, 4.0);
    require_near(d.center_of_mass[0], 3.0);
}

void test_momentum()
{
    Particles p(2);

    p.x[0] = -1.0;
    p.x[1] = 1.0;

    p.vy[0] = 2.0;
    p.vy[1] = -2.0;

    const auto d = compute_diagnostics(p);

    require_near(d.linear_momentum[0], 0.0);
    require_near(d.linear_momentum[1], 0.0);
    require_near(d.linear_momentum[2], 0.0);

    require_near(d.angular_momentum[2], -4.0);
}

int main()
{
    test_kinetic_energy();
    test_potential_energy();
    test_center_of_mass();
    test_momentum();
}