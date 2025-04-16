#include <cuda_runtime.h>
#include <iostream>
#include <chrono>
#include <thread>
#include <cmath>
#include <cstdlib>

__global__ void burnKernel(int iterations) {
    float value = threadIdx.x;
    for (int i = 0; i < iterations; ++i) {
        value = sinf(value);
    }
}

void runGpuLoad(int loadPercent, int durationSeconds) {
    if (loadPercent <= 0) {
        std::cout << "Idle for " << durationSeconds << " seconds (0% load)" << std::endl;
        std::this_thread::sleep_for(std::chrono::seconds(durationSeconds));
        return;
    }

    int iterations = 100000;  // You can tune this based on your GPU
    float busyTime = loadPercent / 100.0f;
    float idleTime = 1.0f - busyTime;

    auto start = std::chrono::high_resolution_clock::now();

    while (std::chrono::duration<float>(std::chrono::high_resolution_clock::now() - start).count() < durationSeconds) {
        auto busyStart = std::chrono::high_resolution_clock::now();
        while (std::chrono::duration<float>(std::chrono::high_resolution_clock::now() - busyStart).count() < busyTime) {
            burnKernel<<<32, 256>>>(iterations);
            cudaDeviceSynchronize();
        }
        std::this_thread::sleep_for(std::chrono::duration<float>(idleTime));
    }
}

int main(int argc, char* argv[]) {
    if (argc != 3) {
        std::cerr << "Usage: ./gpu_stress <load_percent> <duration_seconds>" << std::endl;
        return 1;
    }

    int loadPercent = std::atoi(argv[1]);
    int durationSeconds = std::atoi(argv[2]);

    if (loadPercent < 0 || loadPercent > 100 || durationSeconds <= 0) {
        std::cerr << "Invalid arguments. Load must be 0-100. Duration must be > 0." << std::endl;
        return 1;
    }

    std::cout << "Running GPU stress at " << loadPercent << "% for " << durationSeconds << " seconds..." << std::endl;
    runGpuLoad(loadPercent, durationSeconds);
    std::cout << "Finished." << std::endl;
    return 0;
}
