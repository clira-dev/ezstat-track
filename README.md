# EzStat Track Metric

Record a counter or a value in [EzStat](https://ezstat.dev/?ref=github-action) from any
GitHub Actions workflow: count deploys, track build time, test totals or bundle size.
One HTTPS POST per point; the stat is created on first use and its chart renders
automatically.

```yaml
- uses: clira-dev/ezstat-track@v1
  with:
    api-key: ${{ secrets.EZSTAT_API_KEY }}
    stat: deploys.production        # counter, +1
```

```yaml
- uses: clira-dev/ezstat-track@v1
  with:
    api-key: ${{ secrets.EZSTAT_API_KEY }}
    stat: ci.build_seconds
    value: ${{ steps.build.outputs.seconds }}   # value / gauge
```

A full example workflow is in [`examples/ezstat.yml`](examples/ezstat.yml).

## Inputs

| Input | Required | Default | Description |
| --- | --- | --- | --- |
| `api-key` | yes | | Your EzStat API key. Store it as a repository secret. |
| `stat` | yes | | Stat name: letters, numbers, `_`, `-`, `.`; up to 128 characters. |
| `count` | no | `1` if no value | Counter increment, positive integer. |
| `value` | no | | Measurement (number). Set `count` or `value`, not both. A stat keeps its kind. |
| `timestamp` | no | now | Unix seconds. |
| `ikey` | no | | Idempotency key. With an explicit `timestamp`, a re-run with the same pair is recorded once. |
| `fail-on-error` | no | `false` | Fail the step if the point is rejected or EzStat can't be reached. By default metrics never break a build; you get a warning instead. |
| `base-url` | no | `https://api.ezstat.dev` | API base URL. |

## Outputs

| Output | Description |
| --- | --- |
| `status` | HTTP status from EzStat (`200` when stored), or `000` when unreachable. |

## Get a key

Create a free account at https://ezstat.dev/?ref=github-action (no card) and copy your
API key into a repository secret named `EZSTAT_API_KEY`.

Free $0: 10 stats, 300,000 datapoints/month, 30-day retention. Indie $19, Pro $49 and
Scale $99 per month (USD) add more stats, datapoints, retention and alerts (webhook or
Slack from Indie up). See https://ezstat.dev/pricing?ref=github-action.

Docs: https://ezstat.dev/docs?ref=github-action

## License

MIT
