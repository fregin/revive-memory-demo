.PHONY: bench bench-default bench-enable-all

bench: bench-default

bench-default:
	CONFIG=./revive-default.toml ./bench.sh

bench-enable-all:
	CONFIG=./revive-enable-all.toml ./bench.sh