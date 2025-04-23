#!/bin/bash

# CONFIG
GPU_STRESS_BIN=./gpu_stress
STRESS_DURATION=30
LOG_FILE="gpu_utilization_log.csv"

# Header
echo "Step (%),GPU Utilization (%),Memory Used (MiB),Power Draw (W),Timestamp" > "$LOG_FILE"

log_gpu_metrics() {
    local step=$1
    for i in $(seq 1 $STRESS_DURATION); do
        metrics=$(nvidia-smi --query-gpu=utilization.gpu,memory.used,power.draw \
                             --format=csv,noheader,nounits | head -n 1)
        timestamp=$(date +"%Y-%m-%d %H:%M:%S")
        echo "$step,$metrics,$timestamp" >> "$LOG_FILE"
        sleep 1
    done
}

for step in $(seq 0 5 100); do
    echo "Running GPU load: $step%"
    $GPU_STRESS_BIN "$step" "$STRESS_DURATION" &
    pid=$!
    log_gpu_metrics "$step"
    wait $pid
done

echo "Done. Log written to $LOG_FILE"