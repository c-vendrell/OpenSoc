# Rebuild From Zero

This procedure recreates the POC without using secrets from this repository.

## Prerequisites

- Linux host with Docker Engine and Docker Compose plugin.
- At least 8 vCPU, 15 GiB RAM, and 4 GiB swap for the current sizing.
- `vm.max_map_count` set to at least `262144`; the current host uses `1048576`.
- Access to Wazuh Dashboard, Wazuh Indexer API, and TheHive UI/API.
- Real credentials stored outside Git, for example in `/opt/SOC_DOCKER_STACKS.md` with mode `600`.

Use `docs/environment-versions.md` as the reference baseline for host, Docker, Wazuh, Wazuh Agent, TheHive, Cassandra, Elasticsearch, and license versions.

## Build Order

1. Create the shared Docker network.
2. Deploy the Wazuh single-node stack.
3. Deploy the TheHive stack on the same shared network.
4. Install and enroll the host Wazuh Agent.
5. Configure TheHive organization, users, API key, and custom fields.
6. Create the OpenSearch denylist index and policy document.
7. Create OpenSearch notification channels for TheHive alert and case creation.
8. Create OpenSearch Alerting monitors for Wazuh rules `5551` and `5715`.
9. Run the demo scripts and validate Wazuh and TheHive outputs.

## Shared Network

```bash
docker network create soc-backend
```

Both stacks attach to this external network. OpenSearch Notifications posts to TheHive through Docker DNS at `<THEHIVE_INTERNAL_URL>`, usually `http://thehive:9000`.

## Wazuh Stack

Use `/opt/wazuh/single-node` as the stack directory. See `docs/stacks-wazuh.md` for the important Compose settings.

After generating Wazuh certificates and replacing placeholders with real local values, start the stack:

```bash
docker compose up -d
```

Confirm these services are reachable:

```text
<WAZUH_DASHBOARD_URL>
<WAZUH_INDEXER_URL>
```

## TheHive Stack

Use `/opt/thehive/prod1-thehive` as the stack directory. See `docs/stacks-thehive.md` for the important Compose and config settings.

Start TheHive after the shared Docker network exists:

```bash
docker compose up -d
```

Confirm TheHive status:

```bash
curl -s <THEHIVE_PUBLIC_URL>/api/v1/status
```

## Wazuh Agent

Install the Wazuh Agent on the monitored host, enroll it against the local manager, and add journald collection:

```xml
<localfile>
  <log_format>journald</log_format>
  <location>journald</location>
</localfile>
```

Expected demo agent identity:

```text
Name: poc-host-agent
Location: journald
```

Restart the agent after configuration changes:

```bash
systemctl restart wazuh-agent
```

## TheHive Bootstrap

Create the `soc` organization, an integration user with an API key, and the `wazuh_*` custom fields.

Use:

```text
docs/thehive-setup.md
queries/bootstrap-thehive-custom-fields.http
```

The account creating custom fields must have `manageCustomField` permission.

## OpenSearch Bootstrap

Run these in Wazuh Dashboard Dev Tools or through the Wazuh Indexer API with equivalent credentials:

```text
queries/bootstrap-denylist.http
queries/bootstrap-notifications.http
queries/bootstrap-monitors.http
```

`queries/bootstrap-denylist.http` creates the `soc-user-lists` index and the `ssh-success-login-policy` document used by the `5715` monitor.

Replace `<THEHIVE_API_KEY>`, `<THEHIVE_ALERT_CHANNEL_ID>`, and `<THEHIVE_CASE_CHANNEL_ID>` with local values before running.

## Validate

Run syntax checks and dry-runs for scripts:

```bash
bash -n scripts/simulate_ssh_bruteforce_wazuh.sh
bash -n scripts/simulate_ssh_success_denyuser_wazuh.sh
./scripts/simulate_ssh_bruteforce_wazuh.sh --dry-run --count 1 --sleep 0
./scripts/simulate_ssh_success_denyuser_wazuh.sh --dry-run --count 1 --sleep 0
```

Run the real demo on the monitored host:

```bash
./scripts/simulate_ssh_bruteforce_wazuh.sh --ip 45.33.109.18
./scripts/simulate_ssh_success_denyuser_wazuh.sh --user admin --ip 127.0.0.1 --sleep 0
```

Wait 60 to 90 seconds for indexing and monitor schedules, then use `queries/wazuh-alerts.http` and `queries/thehive-api.http` to verify results.

## Expected Results

| Trigger | Wazuh result | TheHive result |
|---|---|---|
| Repeated SSH/PAM failures | `rule.id=5551` | `Alert` with IP observable |
| Successful SSH login by denylisted user | `rule.id=5715` and `data.dstuser` in denylist | Direct `Case` |

The reference POC uses an active TheHive Community license, so TheHive alert and case writes are expected to succeed when API credentials and permissions are correct.
