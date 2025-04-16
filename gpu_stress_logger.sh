#!/bin/bash

# CONFIGURATION
GPU_STRESS_BIN=./gpu_stress             # Path to compiled gpu_stress binary
STRESS_DURATION=30                      # Duration to run each load level (in seconds)
LOG_FILE="gpu_utilization_log.csv"      # CSV output log file

# INIT: Write CSV header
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

# Loop from 0% to 100% in 5% increments
for step in $(seq 0 5 100); do
    echo "🚀 Running $step% GPU load for $STRESS_DURATION seconds..."
    
    # Start the stress binary in background
    $GPU_STRESS_BIN "$step" "$STRESS_DURATION" &
    stress_pid=$!

    # Log GPU metrics during the stress test
    log_gpu_metrics "$step"

    # Wait for stress process to finish
    wait $stress_pid
    echo "✅ Finished $step%"
done

echo "📄 All steps complete. Results saved to $LOG_FILE"
