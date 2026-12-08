#include "nbody/integrator.hpp"
#include "nbody/force.hpp"
#include <cmath>

namespace nbody
{
    void kick(Particles &particles, Real dt)
    {
        for (Index i = 0; i < particles.size(); ++i)
        {
            particles.vx[i] += dt * particles.ax[i];
            particles.vy[i] += dt * particles.ay[i];
            particles.vz[i] += dt * particles.az[i];
        }
    }
    void drift(Particles &particles, Real dt)
    {
        for (Index i = 0; i < particles.size(); ++i)
        {
            particles.x[i] += dt * particles.vx[i];
            particles.y[i] += dt * particles.vy[i];
            particles.z[i] += dt * particles.vz[i];
        }
    }
    void leapfrog_step(Particles &particles)
    {
        constexpr Real half_dt = default_timestep * 0.5;
        kick(particles, half_dt);
        drift(particles, default_timestep);
        compute_accelerations(particles);
        kick(particles, half_dt);
    }
}