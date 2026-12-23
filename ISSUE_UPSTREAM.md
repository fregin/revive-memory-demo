## Summary

Upgrading from **revive v1.17.1** to **v1.18.0** increases **peak resident memory** on a single `./...` run. The gap is visible even with the **upstream default rule set**; it grows further with **`enableAllRules = true`**.

In our CI (Kubernetes runner without an explicit memory limit) a full-module lint was **OOM-killed**. Workaround: run `revive` per top-level package subtree.

Likely related to **`go/packages` export data** for typed rules ([#1894](https://github.com/revive-lint/revive/pull/1894)).

## Environment

- OS: Linux amd64
- Go: 1.27.x (reproducible on 1.22+)

## Measurements

Public reproducer: [revive-memory-demo](https://github.com/fregin/revive-memory-demo)  
Target: [prometheus/prometheus](https://github.com/prometheus/prometheus) @ `9ca8353d1dbc8fd97a804dded2dc674bd4128d1f`  
Metric: max RSS from `/usr/bin/time`, `revive -config … ./...`

### Upstream default rules (`revive-default.toml`, same as [defaults.toml](https://github.com/revive-lint/revive/blob/master/defaults.toml))

| Version  | max RSS | wall |
|----------|---------|------|
| v1.17.1  | ~1235 MB | ~1.3 s |
| v1.18.0  | ~2090 MB | ~1.6 s |

### `enableAllRules = true` only (`revive-enable-all.toml`)

| Version  | max RSS | wall |
|----------|---------|------|
| v1.17.1  | ~1339 MB | ~1.7 s |
| v1.18.0  | ~2806 MB | ~2.2 s |

### Large private module (~2665 `.go` files, `enableAllRules` + project rule tuning)

| Version  | max RSS | wall |
|----------|---------|------|
| v1.17.1  | ~1673 MB | ~3.5 s |
| v1.18.0  | ~8826 MB | ~6.6 s |

## Steps to reproduce

```bash
git clone https://github.com/fregin/revive-memory-demo
cd revive-memory-demo
make bench-default
make bench-enable-all
```

## Expected behavior

Peak memory should stay in the same ballpark as v1.17.x for one `./...` invocation (or flags should document how to cap export-data retention / concurrency).

## Actual behavior

~**1.7×** RSS on prometheus with **default** rules; ~**2.1×** with `enableAllRules`; **>5×** on our larger module. CI OOM without sharding.

## Workaround

Lint each package subtree separately, e.g. `./pkg/foo/...` for every `pkg/*`.

## Related

- [v1.18.0 release](https://github.com/revive-lint/revive/releases/tag/v1.18.0) — `go/packages`-backed import resolution (#1894)