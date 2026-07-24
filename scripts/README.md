# Demo Scripts

The scripts are stored outside this repo under `/root` and are intentionally not copied here.

## SSH Brute Force Script

Path:

```text
/root/simulate_ssh_bruteforce_wazuh.sh
```

Purpose:

- Sends repeated failed SSH/PAM log lines through `logger`.
- Wazuh Agent reads them from `journald`.
- Wazuh emits rule `5551`.

Example:

```bash
/root/simulate_ssh_bruteforce_wazuh.sh --ip 45.33.109.18
```

## Denylisted Successful Login Script

Path:

```text
/root/simulate_ssh_success_denyuser_wazuh.sh
```

Purpose:

- Sends a successful SSH log line through `logger`.
- Wazuh emits rule `5715`.
- OpenSearch Alerting checks `data.dstuser` against the denylist.

Example:

```bash
/root/simulate_ssh_success_denyuser_wazuh.sh --user admin --ip 127.0.0.1 --sleep 0
```

## Validation

Both scripts support dry-run style validation:

```bash
/root/simulate_ssh_bruteforce_wazuh.sh --dry-run --count 1 --sleep 0
/root/simulate_ssh_success_denyuser_wazuh.sh --dry-run --count 1 --sleep 0
```
