# CUDA N-Body Simulation & Rendering

![C++](https://img.shields.io/badge/C%2B%2B-26-00599C?logo=cplusplus&logoColor=white)
![CUDA](https://img.shields.io/badge/CUDA-Development-76B900?logo=nvidia&logoColor=white)
![OpenGL](https://img.shields.io/badge/OpenGL-2.1-5586A4?logo=opengl&logoColor=white)
![CMake](https://img.shields.io/badge/Build-CMake-064F8C?logo=cmake&logoColor=white)
![Status](https://img.shields.io/badge/Status-In%20Development-orange)

A gravitational N-body simulation engine written in modern C++ and CUDA, with real-time OpenGL visualization, numerical diagnostics, and performance benchmarking.

The project explores numerical methods, GPU parallelization, memory management, and high-performance scientific computing by simulating the gravitational interactions between particles in three-dimensional space.

A sequential CPU implementation serves as a reference for correctness and performance before introducing GPU-accelerated computation.

## Features

- Direct gravitational force calculation with **O(N²)** computational complexity.
- Kick-drift-kick leapfrog integration for long-term numerical stability.
- Gravitational softening to avoid singularities at small particle separations.
- Structure of Arrays (SoA) particle representation.
- Two-body orbital and randomized particle initial conditions.
- Energy diagnostics and numerical error tracking.
- Real-time OpenGL visualization of the XY plane.
- CPU performance benchmarks and automated tests.
- CUDA device-memory infrastructure for future GPU computation.
- Optional CUDA and rendering dependencies.

## Simulation Model

The simulator computes the acceleration of each particle due to the gravitational influence of every other particle.

Time integration uses the second-order leapfrog method in kick-drift-kick form:

1. Update velocities by half a timestep.
2. Advance particle positions by a full timestep.
3. Recompute gravitational accelerations.
4. Complete the remaining half-step velocity update.

The direct force calculation evaluates $N(N-1)$ interactions per timestep, making it the primary computational bottleneck and a natural target for GPU parallelization.

## Project Structure

```text
cuda-nbody-rendering/
├── apps/                 # Command-line simulator and graphical viewer
├── benchmarks/           # CPU performance benchmarks
├── include/nbody/        # Public headers and simulation interfaces
├── src/
│   ├── cpu/              # Force calculation and numerical integration
│   ├── cuda/             # CUDA device-memory infrastructure
│   ├── rendering/        # OpenGL/GLFW renderer
│   ├── diagnostics.cpp
│   ├── initial_conditions.cpp
│   └── simulator.cpp
├── tests/                # CPU and CUDA tests
├── CMakeLists.txt
├── Makefile
└── README.md
```

## Getting Started

### Requirements

- CMake 3.20 or newer (use a recent version with C++26 support).
- A C++ compiler and CMake combination supporting C++26.
- Make (optional convenience wrapper).
- OpenGL and GLFW 3 for the graphical viewer.
- NVIDIA CUDA Toolkit, compatible driver and CUDA-capable GPU for CUDA functionality (optional). CUDA sources use C++20.

On Ubuntu/Debian, install the basic build and graphics dependencies:

```bash
sudo apt update
sudo apt install build-essential cmake libglfw3-dev libgl1-mesa-dev
```

Depending on your distribution, a newer compiler or CMake installation may be necessary for C++26.

### Clone and Build

```bash
git clone https://github.com/borahll/cuda-nbody-rendering.git
cd cuda-nbody-rendering
make
```

Alternatively, build directly with CMake:

```bash
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --parallel
```

CUDA support is detected automatically. If a CUDA compiler is unavailable, the build falls back to CPU-only mode.

### Headless CPU Build

To build without CUDA or graphical dependencies:

```bash
cmake -S . -B build/cpu \
    -DCMAKE_BUILD_TYPE=Release \
    -DNBODY_ENABLE_CUDA=OFF \
    -DNBODY_ENABLE_RENDERING=OFF
cmake --build build/cpu --parallel
```

### Build Options

| CMake option | Default | Description |
| --- | --- | --- |
| `NBODY_ENABLE_CUDA` | `ON` | Build CUDA components when available |
| `NBODY_ENABLE_RENDERING` | `ON` | Build the OpenGL viewer |
| `NBODY_BUILD_BENCHMARKS` | `ON` | Build performance benchmarks |
| `BUILD_TESTING` | `ON` | Build automated tests |

## Usage

### Command-Line Simulation

```bash
make run
```

Runs a two-body orbital simulation for 100,000 timesteps and reports the simulation time, total energy, and relative energy error every 10,000 steps.

### Graphical Viewer

```bash
make viewer
```

Launches a real-time visualization of a randomized system of 1,000 gravitationally interacting particles. The simulation currently runs on the CPU, while OpenGL renders the particle positions projected onto the XY plane.

| Key | Action |
| --- | --- |
| `Space` | Pause/resume simulation |
| `Up Arrow` | Zoom in |
| `Down Arrow` | Zoom out |
| `Esc` | Close viewer |

## Benchmarks

```bash
make benchmark
```

The sequential CPU benchmark measures simulation performance across systems containing 100 to 10,000 particles. It reports:

- Initialization time.
- Force computation, kick and drift execution times.
- Average timestep and total simulation time.
- Percentage of computation spent evaluating forces.
- Particle interactions per second and timesteps per second.

These measurements establish a baseline for future CUDA performance comparisons.

## Testing

```bash
make test
```

The test suite covers gravitational force calculation, numerical integration, diagnostics, simulation behavior, and CUDA buffer and particle management (when CUDA is available).

For an existing CMake build, tests can also be run using:

```bash
ctest --test-dir build --output-on-failure
```

## Development Commands

| Command | Description |
| --- | --- |
| `make` | Build release configuration |
| `make debug` | Build debug configuration |
| `make run` | Run command-line simulation |
| `make viewer` | Launch graphical viewer |
| `make benchmark` | Run CPU benchmarks |
| `make test` | Run debug tests |
| `make test-release` | Run release tests |
| `make clean` | Remove build artifacts |
| `make rebuild` | Perform a clean release build |

## Roadmap

### Phase 1 — CPU Reference Implementation

- [x] Sequential CPU gravitational solver
- [x] Leapfrog time integration
- [x] Particle initialization and numerical diagnostics
- [x] CPU correctness tests and performance benchmarks
- [x] OpenGL particle visualization

### Phase 2 — GPU Acceleration

- [x] Initial CUDA device-memory infrastructure
- [ ] CUDA gravitational force kernels
- [ ] GPU-based time integration
- [ ] CPU/GPU numerical validation
- [ ] Shared-memory tiling and kernel optimization
- [ ] Memory access and occupancy optimization
- [ ] CUDA/OpenGL interoperability
- [ ] GPU performance profiling and benchmarking

### Phase 3 — Hierarchical N-Body Algorithms

- [ ] Spatial partitioning using octrees
- [ ] Barnes-Hut gravitational solver — O(N log N)
- [ ] Multipole expansions for gravitational interactions
- [ ] Fast Multipole Method (FMM) — O(N)
- [ ] GPU acceleration of hierarchical algorithms
- [ ] Approximation error and accuracy analysis
- [ ] Comparative algorithmic benchmarking

### Phase 4 — Large-Scale Scientific Computing

- [ ] Adaptive timestep strategies
- [ ] Large-scale particle simulations
- [ ] Advanced numerical integration methods
- [ ] Scalability and memory efficiency analysis
- [ ] High-performance real-time visualization

## Project Goals

The long-term goal is to develop a GPU-accelerated N-body simulator capable of handling large particle systems while maintaining numerical accuracy and real-time visualization.

The project emphasizes understanding the underlying physics, numerical algorithms, GPU architecture, and performance characteristics rather than relying on external physics engines.
