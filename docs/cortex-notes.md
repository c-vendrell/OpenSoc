# Cortex Notes

## Status

TheHive was connected to an external Cortex instance on the LAN. TheHive could reach Cortex, and IP analyzers were visible.

Visible analyzers for `ip` observables:

- `AbuseIPDB_2_0`
- `OTXQuery_2_0`
- `VirusTotal_GetReport_3_1`

## Finding

Manual analyzer jobs could be created from TheHive, but all tested jobs failed during execution on the Cortex side.

The failure pointed to temporary Cortex job paths under `/tmp/cortex-jobs/` on the Cortex host.

## Decision

Automatic `RunAnalyzer` notifications were removed to avoid noisy failed jobs during the demo.

Removed notifications:

| Name | Trigger |
|---|---|
| `auto-run-cortex-ip-analyzers` | `AlertObservableCreated` |
| `auto-run-cortex-ip-analyzers-observable-created` | `ObservableCreated` |

## Impact

- Existing observables were not deleted.
- TheHive to Cortex connector was not intentionally removed by this documentation action.
- Manual analysis remains the preferred mode after Cortex workers are fixed.

## Recommended Follow-Up

- Check Cortex service/container logs on the Cortex host.
- Inspect `/tmp/cortex-jobs/` failure artifacts.
- Verify outbound connectivity from Cortex workers to provider APIs.
- Re-enable automatic enrichment only after manual analyzer jobs succeed.
