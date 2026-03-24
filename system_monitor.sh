#!/bin/bash

# Define the threshold values for CPU, memory, and disk usage (in percentage)
CPU_THRESHOLD=80
MEMORY_THRESHOLD=80
DISK_THRESHOLD=80

# Function to send an alert
# send_alert: The function takes two arguments
# $1 represents the resource type (e.g., CPU, Memory, Disk).
# $2 represents the current usage percentage.
# tput setaf 1: Changes the text color to red to make alerts visually distinct.
# tput sgr0: Resets the text formatting to normal after the alert message.
send_alert() {
  echo "$(tput setaf 1)ALERT: $1 usage exceeded threshold! Current value: $2%$(tput sgr0)"
}

# Loop continuously monitors and updates resource usage, clearing the screen and displaying current stats at regular intervals.
while true; do
# Monitor CPU
# top -bn1: Runs the top command in batch mode for one iteration to fetch real-time CPU stats.
# grep "Cpu(s)": Filters the output to focus on the CPU usage line.
# awk '{print $2 + $4}': Extracts and sums the percentages of user and system CPU usage.
# cpu_usage=${cpu_usage%.*}: Strips the decimal part to simplify threshold comparisons.
# if ((cpu_usage >= CPU_THRESHOLD)): Compares the CPU usage with the threshold and calls send_alert if it’s exceeded.

  cpu_usage=$(top -bn1 | grep "Cpu(s)" | awk '{print $2 + $4}')
  cpu_usage=${cpu_usage%.*}
  if ((cpu_usage >= CPU_THRESHOLD)); then
    send_alert "CPU" "$cpu_usage"
  fi

# Monitor memory
# free: Provides memory usage stats.
# awk '/Mem/ {printf("%3.1f", ($3/$2) * 100)}': Calculates the percentage of memory in use by dividing used memory ($3) by total memory ($2).
# The script compares memory_usage with the threshold and sends an alert if necessary.

  memory_usage=$(free | awk '/Mem/ {printf("%3.1f", ($3/$2) * 100)}')
  memory_usage=${memory_usage%.*}
  if ((memory_usage >= MEMORY_THRESHOLD)); then
    send_alert "Memory" "$memory_usage"
  fi

# Monitor disk
# df -h /: Fetches disk usage stats for the root directory.
# awk '/\// {print $(NF-1)}': Extracts the usage percentage column.
# disk_usage=${disk_usage%?}: Removes the % symbol for easier comparisons.
# Alerts are triggered if the disk usage exceeds the threshold.

  disk_usage=$(df -h / | awk '/\// {print $(NF-1)}')
  disk_usage=${disk_usage%?}
  if ((disk_usage >= DISK_THRESHOLD)); then
    send_alert "Disk" "$disk_usage"
  fi

  # Display current stats
  clear
  echo "Resource Usage:"
  echo "---------------"
  echo "CPU:    $cpu_usage%"
  echo "Memory: $memory_usage%"
  echo "Disk:   $disk_usage%"
  sleep 2
done