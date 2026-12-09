#pragma once

#include <cstddef>
#include <utility>
#include <stdexcept>
#include <limits>
#include <type_traits>

#include "nbody/cuda/cuda_check.cuh"

namespace nbody::cuda
{

    template <typename T>
    class DeviceBuffer
    {
        // To check if T is a copyable data struct, a pointer type cannot be accepted
        static_assert(std::is_trivially_copyable_v<T>);

    public:
        DeviceBuffer() noexcept = default;
        explicit DeviceBuffer(std::size_t size) : _size(size)
        {
            if (size > std::numeric_limits<size_t>::max())
            {
                throw std::length_error("Buffer lenght too long. Size overflow!");
            }
            if (size > 0)
            {
                CUDA_CHECK(cudaMalloc(reinterpret_cast<void **>(&_data), bytes()));
            }
        }
        ~DeviceBuffer()
        {
            release();
        }
        // No copy constructor
        // Only deep copy is permitted
        DeviceBuffer(const DeviceBuffer &) = delete;
        DeviceBuffer &operator=(const DeviceBuffer &) = delete;

        // move constructor & assignment
        DeviceBuffer(DeviceBuffer &&other) noexcept : _data(std::exchange(other._data, nullptr)), _size(std::exchange(other._size, 0)) {}
        DeviceBuffer &operator=(DeviceBuffer &&other) noexcept
        {
            if (this != &other)
            {
                release();
                _data = std::exchange(other._data, nullptr);
                _size = std::exchange(other._size, 0);
            }
            return *this;
        }

        [[nodiscard]] T *data() noexcept
        {
            return _data;
        }

        [[nodiscard]] const T *data() const noexcept
        {
            return _data;
        }

        [[nodiscard]] std::size_t size() const noexcept
        {
            return _size;
        }

        [[nodiscard]] std::size_t bytes() const noexcept
        {
            return _size * sizeof(T);
        }

        void upload(const T *host_data, std::size_t count)
        {
            if (count > _size)
            {
                throw std::out_of_range("Upload exceeds buffer size.");
            }

            if (count == 0)
                return;

            CUDA_CHECK(cudaMemcpy(
                _data,
                host_data,
                count * sizeof(T),
                cudaMemcpyHostToDevice));
        }

        void download(T *host_data, std::size_t count) const
        {
            if (count > _size)
            {
                throw std::out_of_range("Download exceeds buffer size.");
            }

            if (count == 0)
                return;

            CUDA_CHECK(cudaMemcpy(
                host_data,
                _data,
                count * sizeof(T),
                cudaMemcpyDeviceToHost));
        }

    private:
        T *_data = nullptr;
        std::size_t _size = 0;
        void release() noexcept
        {
            if (_data != nullptr)
            {
                cudaFree(_data);
            }
            _data = nullptr;
            _size = 0;
        }
    };
}