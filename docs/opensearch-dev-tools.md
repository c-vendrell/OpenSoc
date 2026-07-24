# OpenSearch Dev Tools Snippets

Use these in Wazuh Dashboard Dev Tools.

## Denylist Document

```http
GET soc-user-lists/_doc/ssh-success-login-policy
```

## Add User To Denylist

```http
POST soc-user-lists/_update/ssh-success-login-policy
{
  "script": {
    "source": "if (!ctx._source.denyusers.contains(params.user)) { ctx._source.denyusers.add(params.user) }",
    "lang": "painless",
    "params": {
      "user": "new_user"
    }
  }
}
```

## Remove User From Denylist

```http
POST soc-user-lists/_update/ssh-success-login-policy
{
  "script": {
    "source": "ctx._source.denyusers.removeIf(user -> user == params.user)",
    "lang": "painless",
    "params": {
      "user": "old_user"
    }
  }
}
```

## Add User To Allowlist

```http
POST soc-user-lists/_update/ssh-success-login-policy
{
  "script": {
    "source": "if (!ctx._source.allowusers.contains(params.user)) { ctx._source.allowusers.add(params.user) }",
    "lang": "painless",
    "params": {
      "user": "new_user"
    }
  }
}
```

## Remove User From Allowlist

```http
POST soc-user-lists/_update/ssh-success-login-policy
{
  "script": {
    "source": "ctx._source.allowusers.removeIf(user -> user == params.user)",
    "lang": "painless",
    "params": {
      "user": "old_user"
    }
  }
}
```

## Get Monitors

These IDs belong to the reference POC. A rebuild can generate different IDs.

```http
GET _plugins/_alerting/monitors/C36bs54Beev06nqygFxF
```

```http
GET _plugins/_alerting/monitors/IX4dtJ4Beev06nqyYF6R
```

## List All Monitors

```http
GET _plugins/_alerting/monitors/_search
{
  "query": {
    "match_all": {}
  }
}
```

## Notification Channels

```http
GET _plugins/_notifications/configs
```

Expected TheHive targets:

```text
http://thehive:9000/api/v1/alert
http://thehive:9000/api/v1/case
```
