add_executable(bench_cpu
    bench_cpu.cpp
)

target_link_libraries(bench_cpu PRIVATE
    nbody_cpu
)