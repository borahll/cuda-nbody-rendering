add_library(nbody_cuda STATIC
    device_particles.cu
    force.cu
    integrator.cu
    simulator.cu
)

target_include_directories(nbody_cuda PUBLIC
    ${PROJECT_SOURCE_DIR}/include
)

target_link_libraries(nbody_cuda PUBLIC
    CUDA::cudart
)