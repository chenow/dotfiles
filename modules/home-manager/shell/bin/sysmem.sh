#!/usr/bin/env bash
export LC_ALL=C

# Read positional argument $1 first (e.g. `sysmem 10`), fallback to TOP_N env var, default to 5
TOP_N="${1:-${TOP_N:-5}}"

awk -v total_bytes="$(sysctl -n hw.memsize)" '
BEGIN {
    total_gb = total_bytes / 1073741824
    page_size = 16384 / 1073741824

    while ("vm_stat" | getline line) {
        val = line
        gsub(/[^0-9]/, "", val)
        if (line ~ /Pages free:/) free = val * page_size
        if (line ~ /Pages active:/) active = val * page_size
        if (line ~ /Pages inactive:/) inactive = val * page_size
        if (line ~ /Pages speculative:/) spec = val * page_size
        if (line ~ /Pages purgeable:/) purge = val * page_size
        if (line ~ /Pages wired down:/) wired = val * page_size
        if (line ~ /Pages occupied by compressor:/) comp = val * page_size
    }

    avail_gb = free + spec + purge
    cache_gb = inactive + spec + purge
    used_gb = total_gb - avail_gb

    printf "=== MEMORY OVERVIEW ===\n"
    printf "Total Memory:      %.2f GB (100.0%%)\n", total_gb
    printf "Used (Incl Cache): %.2f GB (%.1f%%)\n", used_gb, (used_gb / total_gb) * 100
    printf "Available Headroom:%.2f GB (%.1f%%)\n\n", avail_gb, (avail_gb / total_gb) * 100

    printf "=== CATEGORY BREAKDOWN ===\n"
    printf "Wired (Kernel/Metal):  %.2f GB\n", wired
    printf "Active App RAM:        %.2f GB\n", active
    printf "Compressed RAM:        %.2f GB\n", comp
    printf "Purgeable Cache:       %.2f GB\n\n", cache_gb
}'

echo "=== TOP ${TOP_N} PROCESSES BY MEMORY ==="
printf "%-8s %-8s %-10s %s\n" "PID" "MEM %" "MEM (GB)" "COMMAND"
printf "%-8s %-8s %-10s %s\n" "--------" "--------" "----------" "-------"

/bin/ps -eo pid,%mem,command | tail -n +2 | sort -k2 -nr | head -n "${TOP_N}" | awk -v total_gb="$(sysctl -n hw.memsize | awk '{print $1/1073741824}')" '{
    gsub(",", ".", $2)
    mem_pct = $2 + 0
    mem_gb = (mem_pct / 100) * total_gb

    cmd = $3
    n = split(cmd, parts, "/")
    clean_cmd = parts[n]

    printf "%-8s %-8.1f %-10.2f %s\n", $1, mem_pct, mem_gb, clean_cmd
}'