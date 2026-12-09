add_library(nbody_cuda INTERFACE)

target_include_directories(nbody_cuda INTERFACE
    ${PROJECT_SOURCE_DIR}/include
)

target_link_libraries(nbody_cuda INTERFACE
    CUDA::cudart
)