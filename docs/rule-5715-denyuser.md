# Rule 5715: Denylisted Successful SSH Login

## Purpose

Wazuh rule `5715` detects successful SSH authentication. This is not malicious by itself, so the POC adds a policy layer in OpenSearch Alerting.

The monitor creates a TheHive case only when:

```text
rule.id = 5715
data.dstuser is in soc-user-lists/_doc/ssh-success-login-policy.denyusers
```

## Meaning

| Field | Value |
|---|---|
| Rule ID | `5715` |
| Description | `sshd: authentication success.` |
| Severity | Wazuh level `3` |
| MITRE | `T1078`, `T1021` |
| TheHive object | Direct `Case` |

## Example Log

```text
Accepted password for admin from 127.0.0.1 port 50222 ssh2
```

## Demo Command

```bash
./scripts/simulate_ssh_success_denyuser_wazuh.sh --user admin --ip 127.0.0.1 --sleep 0
```

## Denylist Index

| Field | Value |
|---|---|
| Index | `soc-user-lists` |
| Document ID | `ssh-success-login-policy` |
| Denylist field | `denyusers` |
| Allowlist field | `allowusers` |

The monitor uses OpenSearch `terms lookup`, so the user list is managed in an index instead of hardcoded into the monitor.

## Terms Lookup

```json
{
  "terms": {
    "data.dstuser": {
      "index": "soc-user-lists",
      "id": "ssh-success-login-policy",
      "path": "denyusers"
    }
  }
}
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
        { "term": { "rule.id": "5715" } },
        { "term": { "data.dstuser": "admin" } },
        { "term": { "data.srcip": "127.0.0.1" } }
      ]
    }
  }
}
```

## OpenSearch Monitor

| Field | Value |
|---|---|
| Monitor name | `wazuh-5715-denylisted-user-login-to-thehive-case` |
| Monitor ID | `IX4dtJ4Beev06nqyYF6R` |
| Destination ID | `Gn4ctJ4Beev06nqySl52` |
| TheHive endpoint | `/api/v1/case` |
| Throttle | `1 MINUTES` |

## TheHive Case

The monitor creates a TheHive `Case` with:

- `severity=3` / `HIGH`
- tags: `wazuh`, `ssh`, `login_success`, `denyuser`, `rule:5715`, `mitre:T1078`, `mitre:T1021`
- `customFields.wazuh_dstuser`
- `customFields.wazuh_srcip`
- `customFields.wazuh_event_id`
