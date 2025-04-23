# GPU Stress

A CUDA-based GPU stress test utility with logging for utilization, memory usage, and power draw.

## Features

- Adjustable GPU load from 0%–100%
- Per-step logging using `nvidia-smi`
- Easy to run and extend

## Prerequisites

To build and run `gpu_stress`, your system must have:

- ✅ A **CUDA-capable NVIDIA GPU**
- ✅ **NVIDIA drivers** installed (e.g. via `nvidia-driver-535`)
- ✅ **CUDA Toolkit** installed (for `nvcc` and runtime libraries)
- ✅ `nvidia-smi` available in your path (usually included with NVIDIA drivers)
- ✅ `bash` (for the logging script)
- ✅ Linux (tested on Ubuntu 22.04+ and 24.04)

You can verify your environment with:

```bash
nvidia-smi
nvcc --version
```

If you don’t have the CUDA Toolkit, install it via:

```bash
sudo apt update
sudo apt install -y nvidia-cuda-toolkit
```

Or download the latest version from:  
👉 https://developer.nvidia.com/cuda-downloads

## Installation

```bash
git clone https://github.com/tivarri/gpu_stress.git
cd gpu_stress/src
nvcc -O2 -o gpu_stress gpu_stress.cu
chmod +x gpu_stress_logger.sh
```

## Usage

```bash
./gpu_stress_logger.sh
```

This will run GPU loads in 5% steps and save logs to `gpu_utilization_log.csv`.

## License

[MIT](./LICENSE)