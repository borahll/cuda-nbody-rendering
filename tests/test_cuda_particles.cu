#include <iostream>
#include <stdexcept>
#include <type_traits>

#include "nbody/cuda/device_particles.cuh"
#include "test_utils.hpp"

using namespace nbody;
using namespace nbody::cuda;

void test_allocation()
{
    DeviceParticles p(1000);

    require(p.size() == 1000, "Incorrect particle count.");

    const auto view = p.view();

    require(view.x != nullptr, "Allocation failed.");
    require(view.y != nullptr, "Allocation failed.");
    require(view.z != nullptr, "Allocation failed.");

    require(view.vx != nullptr, "Allocation failed.");
    require(view.vy != nullptr, "Allocation failed.");
    require(view.vz != nullptr, "Allocation failed.");

    require(view.ax != nullptr, "Allocation failed.");
    require(view.ay != nullptr, "Allocation failed.");
    require(view.az != nullptr, "Allocation failed.");

    require(view.mass != nullptr, "Allocation failed.");
}

void test_transfer()
{
    constexpr Index n = 1024;

    Particles input(n);

    for (Index i = 0; i < n; ++i)
    {
        const Real value = static_cast<Real>(i);

        input.x[i] = value;
        input.y[i] = value + 1.0;
        input.z[i] = value + 2.0;

        input.vx[i] = value + 3.0;
        input.vy[i] = value + 4.0;
        input.vz[i] = value + 5.0;

        input.ax[i] = value + 6.0;
        input.ay[i] = value + 7.0;
        input.az[i] = value + 8.0;

        input.mass[i] = value + 9.0;
    }

    DeviceParticles device(input);

    const auto output = device.download();

    for (Index i = 0; i < n; ++i)
    {
        require_near(output.x[i], input.x[i], 0.0);
        require_near(output.y[i], input.y[i], 0.0);
        require_near(output.z[i], input.z[i], 0.0);

        require_near(output.vx[i], input.vx[i], 0.0);
        require_near(output.vy[i], input.vy[i], 0.0);
        require_near(output.vz[i], input.vz[i], 0.0);

        require_near(output.ax[i], input.ax[i], 0.0);
        require_near(output.ay[i], input.ay[i], 0.0);
        require_near(output.az[i], input.az[i], 0.0);

        require_near(output.mass[i], input.mass[i], 0.0);
    }
}

void test_view()
{
    DeviceParticles device(1000);

    const auto a = device.view();
    const auto b = device.view();

    require(a.count == device.size(), "Incorrect view count.");

    require(a.x == b.x, "Inconsistent x pointer.");
    require(a.y == b.y, "Inconsistent y pointer.");
    require(a.z == b.z, "Inconsistent z pointer.");

    require(a.vx == b.vx, "Inconsistent vx pointer.");
    require(a.vy == b.vy, "Inconsistent vy pointer.");
    require(a.vz == b.vz, "Inconsistent vz pointer.");

    require(a.ax == b.ax, "Inconsistent ax pointer.");
    require(a.ay == b.ay, "Inconsistent ay pointer.");
    require(a.az == b.az, "Inconsistent az pointer.");

    require(a.mass == b.mass, "Inconsistent mass pointer.");
}

void test_size_mismatch()
{
    DeviceParticles device(10);
    Particles host(20);

    bool threw = false;

    try
    {
        device.upload(host);
    }
    catch (const std::invalid_argument &)
    {
        threw = true;
    }

    require(threw, "Mismatched upload was accepted.");

    threw = false;

    try
    {
        device.download(host);
    }
    catch (const std::invalid_argument &)
    {
        threw = true;
    }

    require(threw, "Mismatched download was accepted.");
}

int main()
{
    static_assert(
        std::is_trivially_copyable_v<DeviceParticleView>);

    test_allocation();
    test_transfer();
    test_view();
    test_size_mismatch();

    std::cout << "All CUDA particle tests passed.\n";
}