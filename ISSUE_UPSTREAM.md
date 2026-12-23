## Summary

Upgrading from **revive v1.17.1** to **v1.18.0** increases **peak resident memory** on `./...`, worse with `enableAllRules = true`. CI OOM; workaround: shard per top-level package.

Suspected cause: **`go/packages` export data** ([#1894](https://github.com/revive-lint/revive/pull/1894)).

## Environment

- OS: Linux amd64
- Go: 1.27.x

## Measurements (prometheus @ `9ca8353d…`, `/usr/bin/time`)

### Upstream default rules (`revive-default.toml`)

| Version  | max RSS | wall |
|----------|---------|------|
| v1.17.1  | ~1235 MB | ~1.3 s |
| v1.18.0  | ~2090 MB | ~1.6 s |

### `enableAllRules = true` only (`revive-enable-all.toml`)

| Version  | max RSS | wall |
|----------|---------|------|
| v1.17.1  | ~1339 MB | ~1.7 s |
| v1.18.0  | ~2806 MB | ~2.2 s |

### Large private module (~2665 `.go` files, `enableAllRules` + rule tuning)

| Version  | max RSS | wall |
|----------|---------|------|
| v1.17.1  | ~1673 MB | ~3.5 s |
| v1.18.0  | ~8826 MB | ~6.6 s |

## Reproduce

```bash
git clone https://github.com/fregin/revive-memory-demo
cd revive-memory-demo
make bench-default
make bench-enable-all
```