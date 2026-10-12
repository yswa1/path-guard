# path-guard

Deduplicates PATH entries and reports directories that no longer exist. The
`profile.d` snippet is safe to source from `.profile`; the CLI checks a shell
before you change it.

```sh
source ./profile.d/path_guard.sh
```

Run `./bin/path-guard --check` to list missing entries. Settings live in
`config/path_guard.toml`.
