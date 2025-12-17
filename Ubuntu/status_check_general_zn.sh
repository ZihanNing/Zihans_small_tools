#!/bin/bash

# This is a small bash that help you to check the CPU, RAM, and GPU status of a PC/server
# that you got access to (without root permission)
# Provide: GPU, CPU, RAM information of the PC
# Check the available CPU, GPU, RAM resources (if this is a multi-user PC/server)
# 
# Zihan Ning @ King's
# 17-Dec-2025

echo "======= SYSTEM STATUS REPORT (No Root) ======="
echo

### 1. Check if a GPU is present
echo "==[ GPU Detection ]=="
if lspci | grep -i 'vga\|3d\|2d' | grep -iE 'nvidia|amd|intel' > /dev/null || command -v nvidia-smi &> /dev/null; then
  echo "GPU Detected"
  HAS_GPU=true
else
  echo "No Discrete GPU Detected"
  HAS_GPU=false
fi
echo

### 2. CPU and RAM Info
echo "==[ CPU Information ]=="
lscpu | grep -E '^Model name|^CPU\(s\)|^Thread|^Socket|^Core' 2>/dev/null || echo "lscpu not available"
echo

echo "==[ RAM Information ]=="
free -h 2>/dev/null || echo "free command not available"
echo

### 3. GPU Info and Utilization (if present)
if [ "$HAS_GPU" = true ]; then
  echo "==[ GPU Details ]=="
  
  if command -v nvidia-smi &> /dev/null; then
    echo "-- Basic GPU Stats --"
    nvidia-smi --query-gpu=name,memory.total,memory.used,memory.free,utilization.gpu,driver_version --format=csv,noheader,nounits 2>/dev/null || echo "nvidia-smi query failed"
    echo
    echo "-- GPU Usage by Process --"
    nvidia-smi 2>/dev/null || echo "Unable to read GPU usage"
  else
    echo "nvidia-smi not found. Only NVIDIA GPUs are supported with this method."
  fi
else
  echo "Skipping GPU details — no GPU present."
fi
echo

### 4. Other users and their resource usage
echo "==[ Logged-in Users ]=="
who
echo

echo "==[ Top CPU/Memory Usage (All Users) ]=="
ps -eo user,pid,%cpu,%mem,comm --sort=-%cpu | head -n 15 2>/dev/null || echo "ps command not available"
echo

echo "==[ Per-user CPU and MEM Summary ]=="
ps -eo user,%cpu,%mem --no-headers 2>/dev/null | \
  awk '{cpu[$1]+=$1; mem[$1]+=$2;} END {for (u in cpu) printf "%-15s CPU: %5.1f%%  MEM: %5.1f%%\n", u, cpu[u], mem[u]}'
echo

echo "======= END OF REPORT ======="

