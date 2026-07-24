# Wazuh To TheHive Flow

## Flow 1: SSH Brute Force

```text
logger -> journald -> Wazuh Agent -> Wazuh Manager -> Wazuh Indexer -> OpenSearch Alerting -> TheHive Alert
```

Details:

- Wazuh rule `5551` detects multiple PAM failures in a short period.
- OpenSearch monitor `wazuh-5551-bruteforce-to-thehive` queries `wazuh-alerts-*`.
- Notification channel `thehive-webhook` posts to `http://thehive:9000/api/v1/alert`.
- TheHive receives an `Alert` with custom fields and an `ip` observable from `data.srcip`.

## Flow 2: Denylisted Successful Login

```text
logger -> journald -> Wazuh Agent -> Wazuh Manager -> Wazuh Indexer -> OpenSearch Alerting -> terms lookup -> TheHive Case
```

Details:

- Wazuh rule `5715` detects successful SSH authentication.
- OpenSearch monitor `wazuh-5715-denylisted-user-login-to-thehive-case` queries `wazuh-alerts-*`.
- The monitor uses `terms lookup` against `soc-user-lists/_doc/ssh-success-login-policy.denyusers`.
- If `data.dstuser` is denylisted, OpenSearch posts to `http://thehive:9000/api/v1/case`.
- TheHive receives a direct `Case` because Wazuh has already assessed successful login activity and OpenSearch confirmed policy violation.

## TheHive Custom Fields

| Field | Source |
|---|---|
| `wazuh_rule_id` | `rule.id` |
| `wazuh_rule_level` | `rule.level` |
| `wazuh_agent_id` | `agent.id` |
| `wazuh_agent_name` | `agent.name` |
| `wazuh_agent_ip` | `agent.ip` |
| `wazuh_srcip` | `data.srcip` |
| `wazuh_dstuser` | `data.dstuser` |
| `wazuh_location` | `location` |
| `wazuh_decoder` | `decoder.name` |
| `wazuh_mitre_id` | static rule mapping |
| `wazuh_event_id` | Wazuh `_source.id` |
