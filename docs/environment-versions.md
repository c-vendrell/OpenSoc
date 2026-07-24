# Environment Versions

Baseline versions confirmed on the reference POC host.

## Host

| Item | Version |
|---|---|
| OS | `Ubuntu 24.04.4 LTS` |
| Kernel | `6.8.0-124-generic` |
| Docker Engine | `29.5.3` |
| Docker Compose plugin | `v5.1.4` |

## Wazuh

| Component | Version / Image |
|---|---|
| Wazuh Manager | `wazuh/wazuh-manager:4.14.5` |
| Wazuh Indexer | `wazuh/wazuh-indexer:4.14.5` |
| Wazuh Dashboard | `wazuh/wazuh-dashboard:4.14.5` |
| Wazuh Agent | `v4.14.5` |
| Wazuh Agent revision | `rc1` |
| Wazuh Agent type | `agent` |

## TheHive

| Component | Version / Image |
|---|---|
| TheHive | `strangebee/thehive:5.7.1` |
| Cassandra | `cassandra:4.1.11` |
| Elasticsearch | `elasticsearch:8.19.15` |
| License plan | `Community` |
| License status | `isValid=true` |

## Verification Commands

Host and Docker:

```bash
lsb_release -ds
uname -r
docker --version
docker compose version
```

Wazuh Agent:

```bash
/var/ossec/bin/wazuh-control info
```

Container image versions:

```bash
docker inspect --format '{{.Name}} {{.Config.Image}}' \
  wazuh-wazuh.manager-1 \
  wazuh-wazuh.indexer-1 \
  wazuh-wazuh.dashboard-1 \
  thehive \
  cassandra \
  elasticsearch
```

TheHive license status:

```bash
curl -s -H 'Authorization: Bearer <THEHIVE_API_KEY>' \
  '<THEHIVE_PUBLIC_URL>/api/v1/status'
```

Expected license fields:

```text
plan=Community
isValid=true
```
