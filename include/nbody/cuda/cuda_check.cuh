#pragma once

#include <cuda_runtime.h>
#include <stdexcept>

namespace nbody::cuda
{
    inline void check(cudaError_t cudaErr, const char *expression, const char *file, int line)
    {
        if (cudaErr != cudaSuccess)
        {
            throw std::runtime_error(
                std::string(file) + ":" +
                std::to_string(line) + "\n" +
                expression + ": " +
                cudaGetErrorString(cudaErr));
        }
    }
}

#define CUDA_CHECK(expr) ::nbody::cuda::check((expr), #expr, __FILE__, __LINE__)