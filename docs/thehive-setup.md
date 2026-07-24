# TheHive Setup

## Organization And Users

Create an organization for SOC work:

```text
soc
```

Required users:

| User | Purpose |
|---|---|
| `<THEHIVE_ADMIN_USER>` | Administrative setup, including custom fields |
| `wazuh-integration@thehive.local` | API user used by OpenSearch notification webhooks |
| `analyst@thehive.local` | Analyst UI validation |

The integration user needs an API key and permissions to create alerts and cases in the `soc` organization. The admin user needs `manageCustomField` to create custom fields.

## Community License

The reference POC uses an active TheHive Community license.

Expected status from `/api/v1/status`:

```text
plan=Community
isValid=true
```

With this license active, TheHive write paths are available for creating custom fields, alerts, cases, and observables.

## Custom Fields

Create these fields before enabling monitor actions that post to TheHive.

| Name | Type | Group | Description |
|---|---|---|---|
| `wazuh_rule_id` | `string` | `wazuh` | Wazuh rule identifier |
| `wazuh_rule_level` | `integer` | `wazuh` | Wazuh rule severity level |
| `wazuh_agent_id` | `string` | `wazuh` | Wazuh agent identifier |
| `wazuh_agent_name` | `string` | `wazuh` | Wazuh agent name |
| `wazuh_agent_ip` | `string` | `wazuh` | Wazuh agent IP address |
| `wazuh_srcip` | `string` | `wazuh` | Source IP reported by Wazuh |
| `wazuh_dstuser` | `string` | `wazuh` | Destination username reported by Wazuh |
| `wazuh_location` | `string` | `wazuh` | Wazuh event location |
| `wazuh_decoder` | `string` | `wazuh` | Wazuh decoder name |
| `wazuh_mitre_id` | `string` | `wazuh` | MITRE technique ID from Wazuh mapping |
| `wazuh_event_id` | `string` | `wazuh` | Wazuh alert `_source.id` |

Use `queries/bootstrap-thehive-custom-fields.http` to create them by API.

## Alert Object For Rule 5551

The brute-force monitor posts to:

```text
POST <THEHIVE_INTERNAL_URL>/api/v1/alert
```

The TheHive alert includes:

- `type=wazuh`
- `source=wazuh-indexer`
- `sourceRef=<WAZUH_EVENT_ID>`
- tags for Wazuh, SSH, PAM, rule `5551`, and MITRE `T1110`
- an `ip` observable built from `data.srcip`
- `wazuh_*` custom fields

## Case Object For Rule 5715

The denylisted successful login monitor posts to:

```text
POST <THEHIVE_INTERNAL_URL>/api/v1/case
```

The TheHive case includes:

- a title identifying the denylisted username
- tags for Wazuh, SSH, login success, rule `5715`, and MITRE `T1078`/`T1021`
- `wazuh_dstuser`, `wazuh_srcip`, and other `wazuh_*` custom fields

## Validate API Access

```bash
curl -s -H 'Authorization: Bearer <THEHIVE_API_KEY>' '<THEHIVE_PUBLIC_URL>/api/v1/status'
```

List latest alerts:

```bash
curl -s -H 'Authorization: Bearer <THEHIVE_API_KEY>' -H 'Content-Type: application/json' '<THEHIVE_PUBLIC_URL>/api/v1/query' \
  -d '{"query":[{"_name":"listAlert"},{"_name":"sort","_fields":[{"_createdAt":"desc"}]},{"_name":"page","from":0,"to":5}]}'
```
