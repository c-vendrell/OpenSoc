# Troubleshooting

## Wazuh Does Not Show Demo Events

Check the host agent:

```bash
systemctl status wazuh-agent --no-pager
/var/ossec/bin/wazuh-control status
```

Check agent registration from the manager:

```bash
docker exec wazuh-wazuh.manager-1 /var/ossec/bin/agent_control -l
```

Expected agent:

```text
ID: 001, Name: poc-host-agent, Active
```

## Events Are In Wazuh But Not TheHive

Check monitors:

```http
GET _plugins/_alerting/monitors/_search
{
  "query": { "match_all": {} }
}
```

Check notification channels:

```http
GET _plugins/_notifications/configs
```

Check monitor throttles:

- `5551`: `5 MINUTES`
- `5715`: `1 MINUTES`

## TheHive Is Read-Only

TheHive may enter read-only mode after license expiry. Existing cases and alerts may still be visible, but new object creation can fail.

Use the Wazuh live detections and previously created TheHive evidence as a fallback demo.

## Denylist Does Not Match

Verify the policy document:

```http
GET soc-user-lists/_doc/ssh-success-login-policy
```

Make sure the test user is listed under `denyusers`.

## Terms Lookup Query Test

```http
GET wazuh-alerts-*/_search
{
  "size": 5,
  "sort": [
    { "@timestamp": { "order": "desc" } }
  ],
  "query": {
    "bool": {
      "filter": [
        { "range": { "@timestamp": { "gte": "now-15m" } } },
        { "term": { "rule.id": "5715" } },
        {
          "terms": {
            "data.dstuser": {
              "index": "soc-user-lists",
              "id": "ssh-success-login-policy",
              "path": "denyusers"
            }
          }
        }
      ]
    }
  }
}
```
