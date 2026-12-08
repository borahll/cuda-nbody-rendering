#include "nbody/force.hpp"
#include <cmath>
namespace nbody
{
    void compute_accelerations(Particles &particles)
    {
        for (Index i = 0; i < particles.size(); ++i)
        {
            Real ax = 0;
            Real ay = 0;
            Real az = 0;
            for (Index j = 0; j < particles.size(); ++j)
            {
                if (i == j)
                    continue;
                Real dx = particles.x[j] - particles.x[i];
                Real dy = particles.y[j] - particles.y[i];
                Real dz = particles.z[j] - particles.z[i];

                Real r_squared = dx * dx + dy * dy + dz * dz + default_softening * default_softening;
                Real inv_r = 1.0 / (std::sqrt(r_squared));
                Real s = gravitational_constant * particles.mass[j] * inv_r * inv_r * inv_r;
                ax += s * dx;
                ay += s * dy;
                az += s * dz;
            }
            particles.ax[i] = ax;
            particles.ay[i] = ay;
            particles.az[i] = az;
        }
    }
}