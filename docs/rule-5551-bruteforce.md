# Rule 5551: SSH Brute Force

## Purpose

Wazuh rule `5551` detects multiple PAM authentication failures within a short time window.

## Meaning

| Field | Value |
|---|---|
| Rule ID | `5551` |
| Description | `PAM: Multiple failed logins in a small period of time.` |
| Severity | Wazuh level `10` |
| MITRE | `T1110` Brute Force |
| TheHive object | `Alert` |

## Example Log

```text
pam_unix(sshd:auth): authentication failure; logname= uid=0 euid=0 tty=ssh ruser= rhost=45.33.109.18
```

## Demo Command

```bash
./scripts/simulate_ssh_bruteforce_wazuh.sh --ip 45.33.109.18
```

## Wazuh Query

```http
GET wazuh-alerts-*/_search
{
  "size": 3,
  "sort": [
    { "@timestamp": { "order": "desc" } }
  ],
  "query": {
    "bool": {
      "filter": [
        { "range": { "@timestamp": { "gte": "now-10m" } } },
        { "term": { "rule.id": "5551" } },
        { "term": { "data.srcip": "45.33.109.18" } }
      ]
    }
  }
}
```

## OpenSearch Monitor

| Field | Value |
|---|---|
| Monitor name | `wazuh-5551-bruteforce-to-thehive` |
| Monitor ID | `C36bs54Beev06nqygFxF` |
| Destination | `thehive-webhook` |
| TheHive endpoint | `/api/v1/alert` |
| Throttle | `5 MINUTES` |

## TheHive Alert

The monitor creates a TheHive `Alert` with:

- `severity=3` / `HIGH`
- tags: `wazuh`, `bruteforce`, `ssh`, `pam`, `rule:5551`, `mitre:T1110`
- `customFields.wazuh_srcip`
- observable `dataType=ip`, `data=<data.srcip>`, `ioc=true`, `sighted=true`
