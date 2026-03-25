# Handover Release Manifest (v2)

## Included in Release

- `README.md` (project index and packaging instructions)
- `docs/requirements/` (expanded requirement suite + mapping + report)
- `docs/diagrams/` (latest app/journey diagrams)
- `docs/decision-context/` (integration and decision options)
- `docs/reference-imports/` (legacy reference sources)
- `prototype/ruby/` (latest Rails snapshot)
- `prototype/typescript/` (legacy TypeScript reference snapshot)
- `scripts/build_handover_zip.sh` (zip creation)
- `scripts/bootstrap_ruby_local.sh` (developer bootstrap)
- `scripts/validate_handover_package.sh` (package integrity checks)

## Excluded from Zip by Script

- `.git/`
- `release/` previous zip artefacts
- `prototype/ruby/log/`
- `prototype/ruby/tmp/`
- `prototype/ruby/storage/`
- `prototype/ruby/vendor/bundle/`
- `prototype/ruby/server.log`
- `prototype/ruby/db/development.sqlite3`
- `prototype/ruby/config/master.key`
- `prototype/ruby/config/credentials.yml.enc`
- `prototype/ruby/config/credentials.yml.enc.backup`

## Release Command

```bash
./scripts/build_handover_zip.sh
```

Optional custom stamp:

```bash
./scripts/build_handover_zip.sh 20260325-v2
```
