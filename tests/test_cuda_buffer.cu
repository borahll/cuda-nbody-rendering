#include <iostream>
#include <vector>
#include <utility>
#include <stdexcept>

#include "nbody/cuda/device_buffer.cuh"
#include "test_utils.hpp"

using namespace nbody::cuda;

void test_allocation()
{
    DeviceBuffer<double> buffer(1024);

    require(buffer.data() != nullptr, "Allocation failed.");
    require(buffer.size() == 1024, "Incorrect size.");
    require(
        buffer.bytes() == 1024 * sizeof(double),
        "Incorrect byte count.");
}

void test_empty_buffer()
{
    DeviceBuffer<double> buffer(0);

    require(buffer.data() == nullptr, "Expected nullptr.");
    require(buffer.size() == 0, "Expected empty buffer.");
}

void test_transfer()
{
    constexpr std::size_t n = 1024;

    std::vector<double> input(n);
    std::vector<double> output(n);

    for (std::size_t i = 0; i < n; ++i)
    {
        input[i] = static_cast<double>(i) * 0.5;
    }

    DeviceBuffer<double> buffer(n);

    buffer.upload(input.data(), n);
    buffer.download(output.data(), n);

    for (std::size_t i = 0; i < n; ++i)
    {
        require_near(output[i], input[i], 0.0);
    }
}

void test_move_constructor()
{
    DeviceBuffer<double> a(1024);

    auto *original_ptr = a.data();

    DeviceBuffer<double> b(std::move(a));

    require(a.data() == nullptr, "Source still owns memory.");
    require(a.size() == 0, "Source size is not zero.");

    require(b.data() == original_ptr, "Pointer not transferred.");
    require(b.size() == 1024, "Incorrect destination size.");
}

void test_move_assignment()
{
    DeviceBuffer<double> a(1024);
    DeviceBuffer<double> b(512);

    auto *original_ptr = a.data();

    b = std::move(a);

    require(a.data() == nullptr, "Source still owns memory.");
    require(a.size() == 0, "Incorrect source size.");

    require(b.data() == original_ptr, "Pointer not transferred.");
    require(b.size() == 1024, "Incorrect destination size.");
}

void test_bounds()
{
    DeviceBuffer<double> buffer(2);
    std::vector<double> values(3);

    bool threw = false;

    try
    {
        buffer.upload(values.data(), values.size());
    }
    catch (const std::out_of_range &)
    {
        threw = true;
    }

    require(threw, "Out-of-bounds upload was accepted.");
}

int main()
{
    test_allocation();
    test_empty_buffer();
    test_transfer();
    test_move_constructor();
    test_move_assignment();
    test_bounds();

    std::cout << "All CUDA buffer tests passed.\n";
}