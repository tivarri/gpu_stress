# gpu_stress — CUDA GPU stress test

CUDA C++ / NVIDIA driver / Linux

Adjustable-load (0–100%) GPU stress utility with per-step `nvidia-smi` logging (utilisation, memory, power draw). Used to validate Tailpipe's GPU telemetry capture against a known load profile.

## Build

Requires `nvcc` (CUDA Toolkit), an NVIDIA driver, and `nvidia-smi` on PATH. Tested on Ubuntu 22.04+/24.04.

```bash
nvcc -O2 -o gpu_stress gpu_stress.cu
```

## Run

```bash
./gpu_stress             # interactive prompts for load + duration
./gpu_stress_logger.sh   # wrapper that logs nvidia-smi snapshots per step
```

## Files

- `gpu_stress.cu` — CUDA kernel and host driver
- `gpu_stress_logger.sh` — bash wrapper that polls `nvidia-smi`
- `src/` — additional source

## Conventions

- Branch naming: `claude/<id>` (Tailpipe vault workflow). See `~/obsidian/CLAUDE.md`.
- This repo has no test suite — changes should be smoke-tested by running `./gpu_stress` against a real GPU.
