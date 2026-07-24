# Demo Scripts

The demo scripts in this directory generate SSH-like log events with `logger`. The host Wazuh Agent reads those events from `journald` and sends them to the Wazuh Manager.

Run them on the monitored host. If you prefer to keep operational scripts under `/root`, copy these files there and keep ownership/mode restrictive.

## SSH Brute Force Script

Path:

```text
scripts/simulate_ssh_bruteforce_wazuh.sh
```

Purpose:

- Sends repeated failed SSH/PAM log lines through `logger`.
- Wazuh Agent reads them from `journald`.
- Wazuh emits rule `5551`.

Example:

```bash
./scripts/simulate_ssh_bruteforce_wazuh.sh --ip 45.33.109.18
```

## Denylisted Successful Login Script

Path:

```text
scripts/simulate_ssh_success_denyuser_wazuh.sh
```

Purpose:

- Sends a successful SSH log line through `logger`.
- Wazuh emits rule `5715`.
- OpenSearch Alerting checks `data.dstuser` against the denylist.

Example:

```bash
./scripts/simulate_ssh_success_denyuser_wazuh.sh --user admin --ip 127.0.0.1 --sleep 0
```

## Validation

Both scripts support dry-run style validation:

```bash
./scripts/simulate_ssh_bruteforce_wazuh.sh --dry-run --count 1 --sleep 0
./scripts/simulate_ssh_success_denyuser_wazuh.sh --dry-run --count 1 --sleep 0
```

## Install On Host

```bash
install -o root -g root -m 700 scripts/simulate_ssh_bruteforce_wazuh.sh /root/simulate_ssh_bruteforce_wazuh.sh
install -o root -g root -m 700 scripts/simulate_ssh_success_denyuser_wazuh.sh /root/simulate_ssh_success_denyuser_wazuh.sh
```
