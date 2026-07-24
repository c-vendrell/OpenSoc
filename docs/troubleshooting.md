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

## TheHive Object Creation Fails

The reference POC expects an active Community license and enabled write paths.

Check status:

```bash
curl -s -H 'Authorization: Bearer <THEHIVE_API_KEY>' '<THEHIVE_PUBLIC_URL>/api/v1/status'
```

Expected license fields:

```text
plan=Community
isValid=true
```

If status is valid, check the OpenSearch notification channel API key, TheHive user permissions, and TheHive logs.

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
