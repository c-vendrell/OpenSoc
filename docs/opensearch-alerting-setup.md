# OpenSearch Alerting Setup

## Components

| Component | Purpose |
|---|---|
| `soc-user-lists` | Stores SSH successful-login user policy |
| `thehive-webhook` | Sends Wazuh rule `5551` matches to TheHive `/api/v1/alert` |
| `thehive-case-webhook` | Sends Wazuh rule `5715` denylist matches to TheHive `/api/v1/case` |
| `wazuh-5551-bruteforce-to-thehive` | Creates TheHive alerts for brute-force detections |
| `wazuh-5715-denylisted-user-login-to-thehive-case` | Creates TheHive cases for successful login by denylisted users |

## Bootstrap Files

Run these in order:

```text
queries/bootstrap-denylist.http
queries/bootstrap-notifications.http
queries/bootstrap-monitors.http
```

## Denylist Index

Index:

```text
soc-user-lists
```

Document:

```text
ssh-success-login-policy
```

Mapping:

```json
{
  "properties": {
    "denyusers": { "type": "keyword" },
    "allowusers": { "type": "keyword" },
    "description": { "type": "text" },
    "updated_at": { "type": "date" }
  }
}
```

The `5715` monitor uses `terms lookup` so the denylist can change without editing the monitor.

## Notification Channels

The two webhook channels differ only by TheHive endpoint:

| Channel name | Endpoint |
|---|---|
| `thehive-webhook` | `<THEHIVE_INTERNAL_URL>/api/v1/alert` |
| `thehive-case-webhook` | `<THEHIVE_INTERNAL_URL>/api/v1/case` |

Both require:

```http
Authorization: Bearer <THEHIVE_API_KEY>
Content-Type: application/json
```

After creating channels, copy the returned `config_id` values into `queries/bootstrap-monitors.http`.

## Monitor 5551

Search logic:

```json
{
  "bool": {
    "filter": [
      { "range": { "@timestamp": { "from": "{{period_end}}||-2m", "to": "{{period_end}}", "format": "epoch_millis" } } },
      { "term": { "rule.id": { "value": "5551" } } }
    ]
  }
}
```

Action:

```text
POST <THEHIVE_INTERNAL_URL>/api/v1/alert
```

Throttle:

```text
5 MINUTES
```

## Monitor 5715

Search logic:

```json
{
  "bool": {
    "filter": [
      { "range": { "@timestamp": { "from": "{{period_end}}||-2m", "to": "{{period_end}}", "format": "epoch_millis" } } },
      { "term": { "rule.id": { "value": "5715" } } },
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
```

Action:

```text
POST <THEHIVE_INTERNAL_URL>/api/v1/case
```

Throttle:

```text
1 MINUTES
```

## Manual Execution

After creating monitors, execute each one manually or wait for the one-minute schedule:

```http
POST _plugins/_alerting/monitors/<MONITOR_ID>/_execute
{}
```

If a monitor finds matching hits but no TheHive object is created, check notification channel credentials, TheHive API permissions, TheHive Community license status, and TheHive logs.
