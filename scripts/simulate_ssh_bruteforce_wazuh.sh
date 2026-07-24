#!/usr/bin/env bash
set -euo pipefail

ip="45.33.109.18"
user="admin"
count=10
start_port=50100
sleep_seconds="0.2"
dry_run=0

usage() {
  cat <<'USAGE'
Usage:
  simulate_ssh_bruteforce_wazuh.sh [options]

Options:
  -i, --ip IP             Source IP to simulate. Default: 45.33.109.18
  -u, --user USER         SSH username to simulate. Default: admin
  -n, --count N           Number of login attempts. Default: 10
      --start-port PORT   First source port. Default: 50100
      --sleep SECONDS     Delay between attempts. Default: 0.2
      --dry-run           Print log lines without sending them
  -h, --help              Show this help

Examples:
  ./scripts/simulate_ssh_bruteforce_wazuh.sh
  ./scripts/simulate_ssh_bruteforce_wazuh.sh --ip 77.90.185.65
USAGE
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -i|--ip)
      ip="${2:?missing IP}"
      shift 2
      ;;
    -u|--user)
      user="${2:?missing user}"
      shift 2
      ;;
    -n|--count)
      count="${2:?missing count}"
      shift 2
      ;;
    --start-port)
      start_port="${2:?missing port}"
      shift 2
      ;;
    --sleep)
      sleep_seconds="${2:?missing seconds}"
      shift 2
      ;;
    --dry-run)
      dry_run=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      printf 'Unknown option: %s\n' "$1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

if ! [[ "$count" =~ ^[0-9]+$ ]] || [[ "$count" -lt 1 ]]; then
  printf 'count must be a positive integer\n' >&2
  exit 2
fi

if ! [[ "$start_port" =~ ^[0-9]+$ ]] || [[ "$start_port" -lt 1 ]]; then
  printf 'start-port must be a positive integer\n' >&2
  exit 2
fi

send_log() {
  local pid="$1"
  local message="$2"

  if [[ "$dry_run" -eq 1 ]]; then
    printf 'logger -p authpriv.notice -t %q %q\n' "sshd[$pid]" "$message"
  else
    logger -p authpriv.notice -t "sshd[$pid]" "$message"
  fi
}

printf 'Simulating %s SSH failed login attempts from %s for user %s\n' "$count" "$ip" "$user"

for i in $(seq 1 "$count"); do
  pid=$((260000 + i))
  port=$((start_port + i))

  send_log "$pid" "Invalid user ${user} from ${ip} port ${port}"
  send_log "$pid" "pam_unix(sshd:auth): check pass; user unknown"
  send_log "$pid" "pam_unix(sshd:auth): authentication failure; logname= uid=0 euid=0 tty=ssh ruser= rhost=${ip}"
  send_log "$pid" "Failed password for invalid user ${user} from ${ip} port ${port} ssh2"
  send_log "$pid" "Connection closed by invalid user ${user} ${ip} port ${port} [preauth]"

  sleep "$sleep_seconds"
done

printf 'Done. Wazuh should receive these events through journald.\n'
