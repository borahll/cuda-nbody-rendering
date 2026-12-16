function(add_nbody_test name)
    add_executable(${name} ${name}.cpp)

    target_link_libraries(${name} PRIVATE nbody_cpu)

    add_test(NAME ${name} COMMAND ${name})
endfunction()

add_nbody_test(test_force)
add_nbody_test(test_integrator)
add_nbody_test(test_diagnostics)
add_nbody_test(test_simulator)



if(NBODY_CUDA_AVAILABLE)
    add_executable(test_cuda_buffer
        test_cuda_buffer.cu
    )

    target_link_libraries(test_cuda_buffer PRIVATE
        nbody_cuda
    )

    add_test(
        NAME test_cuda_buffer
        COMMAND test_cuda_buffer
    )
    add_executable(test_cuda_particles
        test_cuda_particles.cu
    )

    target_link_libraries(test_cuda_particles PRIVATE
        nbody_cuda
    )

    add_test(
        NAME test_cuda_particles
        COMMAND test_cuda_particles
    )
    add_executable(test_cuda_force
        test_cuda_force.cu
    )

    target_link_libraries(test_cuda_force PRIVATE
        nbody_cpu
        nbody_cuda
    )

    add_test(
        NAME test_cuda_force
        COMMAND test_cuda_force
    )
    add_executable(test_cuda_integrator
        test_cuda_integrator.cu
    )

    target_link_libraries(test_cuda_integrator PRIVATE
        nbody_cpu
        nbody_cuda
    )

    add_test(
        NAME test_cuda_integrator
        COMMAND test_cuda_integrator
    )
    add_executable(test_cuda_simulator
        test_cuda_simulator.cu
    )

    target_link_libraries(test_cuda_simulator PRIVATE
        nbody_cpu
        nbody_cuda
    )

    add_test(
        NAME test_cuda_simulator
        COMMAND test_cuda_simulator
    )
endif()