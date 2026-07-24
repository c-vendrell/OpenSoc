# Placeholders

Use placeholders in this repository. Keep real values only in the protected operational runbook or in local `.env` files that are not committed.

| Placeholder | Meaning |
|---|---|
| `<SOC_HOST_IP>` | Host IP where the POC is published |
| `<THEHIVE_INTERNAL_URL>` | Internal Docker URL, usually `http://thehive:9000` |
| `<THEHIVE_PUBLIC_URL>` | Browser/API URL for TheHive, for example `http://<SOC_HOST_IP>:9000` |
| `<THEHIVE_API_KEY>` | API key for the TheHive integration user |
| `<THEHIVE_ADMIN_USER>` | TheHive admin account |
| `<THEHIVE_ADMIN_PASSWORD>` | TheHive admin password |
| `<THEHIVE_ALERT_CHANNEL_ID>` | OpenSearch Notifications channel ID for TheHive alert creation |
| `<THEHIVE_CASE_CHANNEL_ID>` | OpenSearch Notifications channel ID for TheHive case creation |
| `<WAZUH_DASHBOARD_URL>` | Wazuh Dashboard URL, for example `https://<SOC_HOST_IP>:8443` |
| `<WAZUH_INDEXER_URL>` | Wazuh Indexer URL, for example `https://<SOC_HOST_IP>:9200` |
| `<WAZUH_INDEXER_USER>` | Wazuh Indexer user |
| `<WAZUH_INDEXER_PASSWORD>` | Wazuh Indexer password |
| `<WAZUH_API_USER>` | Wazuh API user |
| `<WAZUH_API_PASSWORD>` | Wazuh API password |
| `<ELASTICSEARCH_PASSWORD>` | Internal TheHive Elasticsearch password |
| `<CORTEX_URL>` | Cortex URL reachable from TheHive |
| `<CORTEX_API_KEY>` | Cortex API key for TheHive connector |
| `<ALERT_ID>` | TheHive alert ID |
| `<CASE_ID>` | TheHive case ID |

Before committing, scan the repo for copied real values from `/opt/SOC_DOCKER_STACKS.md`, local `.env` files, SSH keys, API keys, and certificates.
