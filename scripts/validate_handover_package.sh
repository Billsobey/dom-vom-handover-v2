#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REQ_FILE="${ROOT_DIR}/docs/requirements/Clearing_Test_Suites.md"
MAP_FILE="${ROOT_DIR}/docs/requirements/clearing_test_suites_mapping.yml"
APP_DIR="${ROOT_DIR}/prototype/ruby"

required_files=(
  "${ROOT_DIR}/README.md"
  "${ROOT_DIR}/docs/runbook_local_setup.md"
  "${ROOT_DIR}/docs/release_manifest.md"
  "${ROOT_DIR}/scripts/build_handover_zip.sh"
  "${ROOT_DIR}/scripts/bootstrap_ruby_local.sh"
  "${ROOT_DIR}/scripts/validate_handover_package.sh"
  "${REQ_FILE}"
  "${MAP_FILE}"
  "${ROOT_DIR}/docs/diagrams/app_flow_diagram.md"
  "${ROOT_DIR}/docs/diagrams/user_journey_diagram.md"
  "${ROOT_DIR}/docs/reference-imports/Clearing_Script_2025.md"
  "${ROOT_DIR}/docs/reference-imports/Lowest_Tariff_Link.json"
  "${APP_DIR}/Gemfile"
  "${APP_DIR}/Gemfile.lock"
  "${APP_DIR}/config/routes.rb"
  "${APP_DIR}/db/schema.rb"
  "${APP_DIR}/db/seeds.rb"
  "${APP_DIR}/VIEWS_README.md"
)

missing=0
for f in "${required_files[@]}"; do
  if [[ ! -f "${f}" ]]; then
    echo "MISSING: ${f}"
    missing=1
  fi
done

if [[ ${missing} -ne 0 ]]; then
  echo "Validation failed: required files missing."
  exit 1
fi

# Sensitive/runtime files that must not ship in the handover baseline.
blocked_files=(
  "${APP_DIR}/config/master.key"
  "${APP_DIR}/config/credentials.yml.enc"
  "${APP_DIR}/config/credentials.yml.enc.backup"
  "${APP_DIR}/db/development.sqlite3"
  "${APP_DIR}/server.log"
)

for f in "${blocked_files[@]}"; do
  if [[ -e "${f}" ]]; then
    echo "BLOCKED FILE PRESENT: ${f}"
    echo "Validation failed: remove blocked runtime/secrets files."
    exit 1
  fi
done

# YAML sanity
ruby -ryaml -e 'YAML.load_file(ARGV[0]); puts "YAML OK"' "${MAP_FILE}" >/dev/null

# ID continuity and mapping coverage checks for UT/OUT.
ruby -ryaml -e '
req = File.read(ARGV[0]).scan(/CH-(?:UT|OUT)-\d{2}/).uniq.sort
map = YAML.load_file(ARGV[1]).fetch("items", {}).keys.grep(/^CH-(UT|OUT)-\d{2}$/).sort
missing = req - map
extra = map - req
abort("Missing UT/OUT mapping IDs: #{missing.join(", ")}") unless missing.empty?
abort("Extra UT/OUT mapping IDs not in requirements: #{extra.join(", ")}") unless extra.empty?
puts "UT/OUT mapping parity OK (#{req.size} IDs)."
' "${REQ_FILE}" "${MAP_FILE}" >/dev/null

# Report ID counts.
ruby -e '
text = File.read(ARGV[0])
%w[UT OUT REQ REV].each do |k|
  ids = text.scan(/CH-#{k}-\d{2}/).uniq.sort
  puts "#{k}: #{ids.size} (#{ids.first}..#{ids.last})"
end
' "${REQ_FILE}"

echo "Validation passed: handover package is structurally ready."
