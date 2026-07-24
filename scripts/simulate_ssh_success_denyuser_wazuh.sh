#!/usr/bin/env bash
set -euo pipefail

denyusers=(
  root
  admin
  administrator
  test
  guest
  backup
  oracle
  postgres
  mysql
  jenkins
  git
  ftp
  deploy
  ansible
  service
  support
  monitoring
  security
  auditor
  disabled
  wazuhhack
)

ip="45.33.109.18"
user=""
count=1
start_port=50222
sleep_seconds="0.2"
dry_run=0

usage() {
  cat <<'USAGE'
Usage:
  simulate_ssh_success_denyuser_wazuh.sh [options]

Options:
  -i, --ip IP             Source IP to simulate. Default: 45.33.109.18
  -u, --user USER         SSH username to simulate. Default: random denyuser
  -n, --count N           Number of successful login events. Default: 1
      --start-port PORT   First source port. Default: 50222
      --sleep SECONDS     Delay between events. Default: 0.2
      --list-users        Print the denyuser demo list and exit
      --dry-run           Print log lines without sending them
  -h, --help              Show this help

Examples:
  ./scripts/simulate_ssh_success_denyuser_wazuh.sh
  ./scripts/simulate_ssh_success_denyuser_wazuh.sh --user admin
  ./scripts/simulate_ssh_success_denyuser_wazuh.sh --ip 77.90.185.65
  ./scripts/simulate_ssh_success_denyuser_wazuh.sh --dry-run
USAGE
}

list_users() {
  printf '%s\n' "${denyusers[@]}"
}

is_denyuser() {
  local candidate="$1"
  local denied

  for denied in "${denyusers[@]}"; do
    if [[ "$denied" == "$candidate" ]]; then
      return 0
    fi
  done

  return 1
}

choose_user() {
  local index=$((RANDOM % ${#denyusers[@]}))
  printf '%s\n' "${denyusers[$index]}"
}

send_log() {
  local pid="$1"
  local message="$2"

  if [[ "$dry_run" -eq 1 ]]; then
    printf 'logger -p authpriv.notice -t %q %q\n' "sshd[$pid]" "$message"
  else
    logger -p authpriv.notice -t "sshd[$pid]" "$message"
  fi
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
    --list-users)
      list_users
      exit 0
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

if [[ -n "$user" ]] && ! is_denyuser "$user"; then
  printf "Warning: user '%s' is not in the demo denyuser list, so the 5715 monitor should not create a case.\n" "$user" >&2
fi

printf 'Simulating %s SSH successful login event(s) from %s\n' "$count" "$ip"

for i in $(seq 1 "$count"); do
  current_user="$user"
  if [[ -z "$current_user" ]]; then
    current_user="$(choose_user)"
  fi

  pid=$((300000 + i))
  port=$((start_port + i - 1))

  printf 'Event %s: user=%s ip=%s port=%s\n' "$i" "$current_user" "$ip" "$port"
  send_log "$pid" "Accepted password for ${current_user} from ${ip} port ${port} ssh2"

  sleep "$sleep_seconds"
done

printf 'Done. Wazuh should parse these events as rule.id 5715 through journald.\n'
