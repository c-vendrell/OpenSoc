# Demo Runbook

## Goal

Show two SOC detections:

- SSH brute force from a public IOC-like IP.
- Successful login using a denylisted username.

## Login URLs

| Service | URL |
|---|---|
| Wazuh Dashboard | `https://192.168.1.167:8443` |
| TheHive | `http://192.168.1.167:9000` |

Use credentials from the protected local runbook, not from this repo.

## Demo Order

1. Show Wazuh Dashboard.
2. Show OpenSearch Alerting monitors.
3. Show `soc-user-lists` denylist document.
4. Generate the brute force event.
5. Generate the denylisted successful login event.
6. Search Wazuh alerts.
7. Show TheHive `Alert` and `Case` if TheHive licensing permits writes, or show previously created evidence in read-only mode.

## Generate Events

```bash
/root/simulate_ssh_bruteforce_wazuh.sh --ip 45.33.109.18
/root/simulate_ssh_success_denyuser_wazuh.sh --user admin --ip 127.0.0.1 --sleep 0
```

Wait 60 to 90 seconds for Wazuh indexing and OpenSearch Alerting schedules.

## Wazuh Search: 5551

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

## Wazuh Search: 5715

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

## Demo Talking Points

- `5551` represents brute force behavior and creates an alert with an IOC-like observable.
- `5715` represents successful access; the security decision comes from policy enrichment with a denylist.
- The denylist is indexed and can be managed dynamically from Dev Tools.
- Wazuh and OpenSearch Alerting provide detection and routing logic.
- TheHive provides investigation workflow when licensing permits writes.
