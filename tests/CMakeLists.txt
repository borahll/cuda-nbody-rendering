function(add_nbody_test name)
    add_executable(${name} ${name}.cpp)

    target_link_libraries(${name} PRIVATE nbody_cpu)

    add_test(NAME ${name} COMMAND ${name})
endfunction()

add_nbody_test(test_force)
add_nbody_test(test_integrator)
add_nbody_test(test_diagnostics)
add_nbody_test(test_simulator)