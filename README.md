# revive 1.18 memory regression repro

Reproducer for high peak RSS in [revive](https://github.com/revive-lint/revive) **v1.18.0** versus **v1.17.1**.

Configs in this repo:

| File | Meaning |
|------|---------|
| `revive-default.toml` | upstream [defaults.toml](https://github.com/revive-lint/revive/blob/master/defaults.toml) (subset of rules) |
| `revive-enable-all.toml` | only `enableAllRules = true` (stress: all typed rules) |

## Quick run

Requires Go 1.22+, `git`, GNU `time` (`/usr/bin/time`).

```bash
make bench-default      # default upstream rules
make bench-enable-all   # enableAllRules
```

Uses [prometheus/prometheus](https://github.com/prometheus/prometheus) at a pinned commit.

Example on linux/amd64 (prometheus, 2025-12-23) — see CI/output of `make` for fresh numbers.

## Workaround

Shard lint by package subtree (`revive ./pkg/foo/...` per top-level package).

## Upstream issue

https://github.com/revive-lint/revive/issues/1991