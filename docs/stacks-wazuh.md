# Wazuh Stack

## Stack Path

```text
/opt/wazuh/single-node
```

## Version

```text
Wazuh 4.14.5
```

## Published Ports

| Service | Host port | Container port |
|---|---:|---:|
| Wazuh Dashboard | `8443` | `5601` |
| Wazuh Indexer API | `9200` | `9200` |
| Agent events | `1514` | `1514` |
| Agent enrollment | `1515` | `1515` |

## Shared Network

The Wazuh manager and indexer attach to the external Docker network `soc-backend`.

Important aliases:

| Service | Alias |
|---|---|
| Wazuh Manager | `wazuh-manager` |
| Wazuh Indexer | `wazuh-indexer` |

## Compose Notes

The current POC uses the official single-node Wazuh layout with these relevant settings:

```yaml
name: wazuh

services:
  wazuh.manager:
    image: wazuh/wazuh-manager:4.14.5
    ports:
      - "1514:1514"
      - "1515:1515"
    environment:
      - INDEXER_URL="https://wazuh.indexer:9200"
      - INDEXER_USERNAME=<WAZUH_INDEXER_USER>
      - INDEXER_PASSWORD=<WAZUH_INDEXER_PASSWORD>
      - API_USERNAME=<WAZUH_API_USER>
      - API_PASSWORD=<WAZUH_API_PASSWORD>
    networks:
      default:
      soc-backend:
        aliases:
          - wazuh-manager

  wazuh.indexer:
    image: wazuh/wazuh-indexer:4.14.5
    ports:
      - "9200:9200"
    environment:
      - "OPENSEARCH_JAVA_OPTS=-Xms1g -Xmx1g"
    networks:
      default:
      soc-backend:
        aliases:
          - wazuh-indexer

  wazuh.dashboard:
    image: wazuh/wazuh-dashboard:4.14.5
    ports:
      - "8443:5601"
    environment:
      - INDEXER_USERNAME=<WAZUH_INDEXER_USER>
      - INDEXER_PASSWORD=<WAZUH_INDEXER_PASSWORD>
      - WAZUH_API_URL=https://wazuh.manager
      - API_USERNAME=<WAZUH_API_USER>
      - API_PASSWORD=<WAZUH_API_PASSWORD>

networks:
  soc-backend:
    external: true
```

Keep certificates, `internal_users.yml`, and live passwords out of this repository.

## Required Plugins

The POC depends on these Wazuh Indexer plugins:

```text
opensearch-alerting
opensearch-notifications
```

## Host Agent

The host Wazuh Agent sends logs to the local manager and reads `journald`.

Relevant `/var/ossec/etc/ossec.conf` entries:

```xml
<client>
  <server>
    <address>127.0.0.1</address>
    <port>1514</port>
    <protocol>tcp</protocol>
  </server>
  <enrollment>
    <enabled>yes</enabled>
    <agent_name>poc-host-agent</agent_name>
  </enrollment>
</client>

<localfile>
  <log_format>journald</log_format>
  <location>journald</location>
</localfile>
```

Validate the agent from the host:

```bash
systemctl status wazuh-agent --no-pager
/var/ossec/bin/wazuh-control status
```

Validate from the manager container:

```bash
docker exec wazuh-wazuh.manager-1 /var/ossec/bin/agent_control -l
```
