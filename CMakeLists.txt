#sudo apt install build-essential cmake && cmake -S . -B build && cmake --build build -j
cmake_minimum_required(VERSION 3.20)

project(NBodySimulator VERSION 0.1.0 LANGUAGES CXX)

# C++ standard
set(CMAKE_CXX_STANDARD 26)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

set(CMAKE_CUDA_STANDARD 20)
set(CMAKE_CUDA_STANDARD_REQUIRED ON)
set(CMAKE_CUDA_EXTENSIONS OFF)

set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

# Default build type
if(NOT CMAKE_BUILD_TYPE AND NOT CMAKE_CONFIGURATION_TYPES)
    set(CMAKE_BUILD_TYPE Release CACHE STRING "Build type" FORCE)
endif()

# CPU simulation library
add_library(nbody_cpu STATIC
    src/cpu/force.cpp
    src/cpu/integrator.cpp
    src/simulator.cpp
    src/initial_conditions.cpp
    src/diagnostics.cpp
)

target_include_directories(nbody_cpu PUBLIC
    ${PROJECT_SOURCE_DIR}/include
)

# Compiler warnings
target_compile_options(nbody_cpu PRIVATE
    $<$<CXX_COMPILER_ID:GNU,Clang>:-Wall -Wextra -Wpedantic>
)

# Main executable
add_executable(nbody apps/main.cpp)

target_link_libraries(nbody PRIVATE nbody_cpu)


option(NBODY_ENABLE_CUDA "Enable CUDA backend" ON)

set(NBODY_CUDA_AVAILABLE OFF)

if(NBODY_ENABLE_CUDA)
    include(CheckLanguage)
    check_language(CUDA)

    if(CMAKE_CUDA_COMPILER)
        enable_language(CUDA)

        set(CMAKE_CUDA_STANDARD 20)
        set(CMAKE_CUDA_STANDARD_REQUIRED ON)
        set(CMAKE_CUDA_EXTENSIONS OFF)

        find_package(CUDAToolkit REQUIRED)

        set(NBODY_CUDA_AVAILABLE ON)

        add_subdirectory(src/cuda)
    else()
        message(WARNING "CUDA unavailable. Building CPU only.")
    endif()
endif()


include(CTest)

if(BUILD_TESTING)
    add_subdirectory(tests)
endif()

option(NBODY_ENABLE_RENDERING "Build graphical viewer" ON)

if(NBODY_ENABLE_RENDERING)
    find_package(OpenGL REQUIRED)
    find_package(glfw3 REQUIRED)

    add_library(nbody_rendering STATIC
        src/rendering/renderer.cpp
    )

    target_include_directories(nbody_rendering PUBLIC
        ${PROJECT_SOURCE_DIR}/include
    )

    target_link_libraries(nbody_rendering PRIVATE
        OpenGL::GL
        glfw
    )

    add_executable(nbody_viewer
        apps/viewer.cpp
    )

    target_link_libraries(nbody_viewer PRIVATE
        nbody_cpu
        nbody_rendering
    )
endif()

option(NBODY_BUILD_BENCHMARKS "Build benchmarks" ON)

if(NBODY_BUILD_BENCHMARKS)
    add_subdirectory(benchmarks)
endif()
