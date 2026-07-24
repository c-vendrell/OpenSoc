# SOC POC Use Case

Documentation repo for the Wazuh + TheHive proof of concept deployed on this host.

This repo intentionally avoids real passwords, API keys, private keys, certificates, and live data. Operational secrets remain in the protected local runbook at `/opt/SOC_DOCKER_STACKS.md`.

## Scope

- Wazuh detects SSH security events from a host agent.
- OpenSearch Alerting evaluates Wazuh alerts.
- TheHive receives either an `Alert` or a direct `Case` depending on the use case.
- Cortex is connected for manual enrichment, but automatic analyzer execution was disabled because Cortex workers were failing during execution.

## Use Cases

| Use case | Wazuh rule | OpenSearch logic | TheHive output |
|---|---:|---|---|
| SSH brute force | `5551` | Match multiple PAM failures | `Alert` with IP observable |
| Denylisted successful login | `5715` | Match successful SSH login and `data.dstuser` in `soc-user-lists` | Direct `Case` |

## Key Files

| Path | Purpose |
|---|---|
| `docs/architecture.md` | Deployment and network overview |
| `docs/environment-versions.md` | Confirmed host, Wazuh, TheHive, and Docker versions |
| `docs/rebuild-from-zero.md` | End-to-end rebuild procedure |
| `docs/stacks-wazuh.md` | Sanitized Wazuh stack notes |
| `docs/stacks-thehive.md` | Sanitized TheHive stack notes |
| `docs/thehive-setup.md` | TheHive org, users, Community license, and custom fields |
| `docs/opensearch-alerting-setup.md` | OpenSearch denylist, channels, and monitors |
| `docs/wazuh-thehive-flow.md` | End-to-end integration flow |
| `docs/rule-5551-bruteforce.md` | Brute force use case |
| `docs/rule-5715-denyuser.md` | Denylisted successful login use case |
| `docs/opensearch-dev-tools.md` | Dev Tools snippets |
| `docs/demo-runbook.md` | Demo execution order |
| `docs/cortex-notes.md` | Cortex integration status |
| `docs/troubleshooting.md` | Fast troubleshooting |
| `queries/*.http` | Copy/paste OpenSearch and TheHive API queries, including bootstrap snippets |
| `scripts/*.sh` | Demo event generators |
| `config-examples/*.example` | Placeholder-only local config templates |

## Bootstrap Quick Links

| Task | File |
|---|---|
| Create denylist index and policy document | `queries/bootstrap-denylist.http` |
| Create TheHive notification channels | `queries/bootstrap-notifications.http` |
| Create OpenSearch monitors | `queries/bootstrap-monitors.http` |
| Create TheHive custom fields | `queries/bootstrap-thehive-custom-fields.http` |
| Confirm environment versions | `docs/environment-versions.md` |

## URLs

| Service | URL |
|---|---|
| Wazuh Dashboard | `<WAZUH_DASHBOARD_URL>` |
| Wazuh Indexer API | `<WAZUH_INDEXER_URL>` |
| TheHive | `<THEHIVE_PUBLIC_URL>` |

## Demo Summary

Run these from the host to generate fresh Wazuh detections:

```bash
./scripts/simulate_ssh_bruteforce_wazuh.sh --ip 45.33.109.18
./scripts/simulate_ssh_success_denyuser_wazuh.sh --user admin --ip 127.0.0.1 --sleep 0
```

Expected results:

- `rule.id=5551` appears in Wazuh for source IP `45.33.109.18`.
- `rule.id=5715` appears in Wazuh for `data.dstuser=admin` and source IP `127.0.0.1`.
- With the TheHive Community license active, `5551` creates an `Alert` and `5715` creates a direct `Case`.

## Security Note

Do not commit live credentials. If a command needs a password or API key, use placeholders in this repo and retrieve actual values from `/opt/SOC_DOCKER_STACKS.md` on the host.
