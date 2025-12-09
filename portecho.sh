#!/usr/bin/env bash

# Zero-Noise Traffic Monitor (Inbound + Outbound + Logging)
# Logs all events to portecho.txt (clean text, no colors)
# Displays colored table in terminal

##############################################
# Colors
##############################################
RED="\e[31m"
YELLOW="\e[33m"
GREEN="\e[32m"
CYAN="\e[36m"
RESET="\e[0m"
BOLD="\e[1m"

##############################################
# Log file
##############################################
LOGFILE="portecho.txt"

##############################################
# Data store
##############################################
declare -A seen

##############################################
# Normal ports (edit this as needed)
##############################################
NORMAL_PORTS=("22" "80" "443")

is_normal_port() {
    local port="$1"
    for p in "${NORMAL_PORTS[@]}"; do
        [[ "$p" == "$port" ]] && return 0
    done
    return 1
}

##############################################
# Severity Classification
##############################################
classify_severity() {
    local port="$1"
    local reason=""
    local severity=""

    if ! is_normal_port "$port"; then
        severity="MEDIUM"
        reason="Unusual port"
    fi

    case "$port" in
        23|2323) severity="HIGH"; reason="Telnet probe" ;;
        3389)    severity="HIGH"; reason="RDP probe" ;;
        5900)    severity="HIGH"; reason="VNC probe" ;;
        3306)    severity="MEDIUM"; reason="MySQL access" ;;
        5432)    severity="MEDIUM"; reason="Postgres access" ;;
    esac

    if [[ -z "$severity" ]]; then
        severity="LOW"
        reason="Normal connection"
    fi

    echo "$severity|$reason"
}

severity_color() {
    case "$1" in
        HIGH) echo -e "${RED}${BOLD}HIGH${RESET}" ;;
        MEDIUM) echo -e "${YELLOW}MEDIUM${RESET}" ;;
        LOW) echo -e "${GREEN}LOW${RESET}" ;;
    esac
}

##############################################
# Connection Gathering
##############################################
get_connections() {
    if command -v ss >/dev/null 2>&1; then
        ss -tn state established | awk 'NR>1 && $1=="ESTAB"{print $4,$5}'
    else
        netstat -tn | awk 'NR>2 && $6=="ESTABLISHED"{print $4,$5}'
    fi
}

##############################################
# Header printing (terminal + logfile)
##############################################
HEADER_LINE="Timestamp            IP                 Port       Dir        Severity   Reason"
SEPARATOR="--------------------------------------------------------------------------------"

print_header_terminal() {
    echo -e "${BOLD}${CYAN}${SEPARATOR}${RESET}"
    printf "${BOLD}%-20s %-18s %-10s %-10s %-10s %-20s${RESET}\n" \
        "Timestamp" "IP" "Port" "Dir" "Severity" "Reason"
    echo -e "${BOLD}${CYAN}${SEPARATOR}${RESET}"
}

print_header_logfile() {
    {
        echo "$SEPARATOR"
        echo "$HEADER_LINE"
        echo "$SEPARATOR"
    } >> "$LOGFILE"
}

##############################################
# Direction Detection
##############################################
determine_direction() {
    local src_ip="$1"
    local dst_ip="$2"

    local local_ips
    local_ips=$(hostname -I 2>/dev/null)

    for lip in $local_ips; do
        if [[ "$src_ip" == "$lip" ]]; then
            echo "OUTBOUND"
            return
        fi
    done
    
    echo "INBOUND"
}

##############################################
# Main Loop
##############################################
clear
print_header_terminal
print_header_logfile

while true; do

    while read -r src dst; do

        src_ip="${src%:*}"
        src_port="${src##*:}"
        dst_ip="${dst%:*}"
        dst_port="${dst##*:}"

        direction=$(determine_direction "$src_ip" "$dst_ip")

        if [[ "$direction" == "INBOUND" ]]; then
            key="${src_ip}:${dst_port}:IN"
            event_ip="$src_ip"
            event_port="$dst_port"
        else
            key="${dst_ip}:${dst_port}:OUT"
            event_ip="$dst_ip"
            event_port="$dst_port"
        fi

        [[ -n "${seen[$key]}" ]] && continue
        seen[$key]=1

        sev_info=$(classify_severity "$event_port")
        severity="${sev_info%%|*}"
        reason="${sev_info##*|}"

        sev_colored=$(severity_color "$severity")
        timestamp=$(date "+%Y-%m-%d %H:%M:%S")

        # Print to terminal (with colors)
        printf "%-20s %-18s %-10s %-10s %-10b %-20s\n" \
            "$timestamp" "$event_ip" "$event_port" "$direction" "$sev_colored" "$reason"

        # Print to logfile (WITHOUT ANSI colors)
        printf "%-20s %-18s %-10s %-10s %-10s %-20s\n" \
            "$timestamp" "$event_ip" "$event_port" "$direction" "$severity" "$reason" \
            >> "$LOGFILE"

    done < <(get_connections)

    sleep 1
done
