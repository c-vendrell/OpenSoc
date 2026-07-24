# Architecture

## Components

| Component | Role |
|---|---|
| Wazuh Manager | Receives agent events and generates security alerts |
| Wazuh Indexer | Stores Wazuh alerts and runs OpenSearch Alerting monitors |
| Wazuh Dashboard | UI for Wazuh and OpenSearch plugins |
| Wazuh Agent | Installed on the host as `poc-host-agent`, reads `journald` |
| TheHive | Case management and alert handling |
| TheHive Elasticsearch | Internal datastore for TheHive |
| TheHive Cassandra | Internal database for TheHive |
| Cortex | External enrichment engine connected from TheHive |

## Deployment Layout

| Stack | Path |
|---|---|
| Wazuh | `/opt/wazuh/single-node` |
| TheHive | `/opt/thehive/prod1-thehive` |
| Protected operational runbook | `/opt/SOC_DOCKER_STACKS.md` |
| Documentation repo | `/opt/soc-poc-usecase` |

## Networking

The Wazuh and TheHive stacks share the Docker network `soc-backend`.

Internal integrations use Docker DNS instead of container IPs:

| Source | Destination | URL |
|---|---|---|
| Wazuh/OpenSearch Notifications | TheHive | `http://thehive:9000` |
| TheHive | Wazuh Indexer | `https://wazuh-indexer:9200` |

## Published Ports

| Service | Host port | Container port |
|---|---:|---:|
| TheHive UI/API | `9000` | `9000` |
| Wazuh Dashboard | `8443` | `5601` |
| Wazuh Indexer API | `9200` | `9200` |
| Wazuh Agent events | `1514` | `1514` |
| Wazuh Agent enrollment | `1515` | `1515` |

## Design Choices

- Keep Wazuh and TheHive in separate stacks.
- Use TheHive with its official Elasticsearch backend.
- Do not expose TheHive Elasticsearch to the host.
- Keep TheHive HTTP-only locally; TLS/LB is external.
- Use OpenSearch Alerting instead of custom Wazuh integration scripts for these demo flows.
