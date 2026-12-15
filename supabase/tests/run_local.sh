#!/usr/bin/env bash
# Runs the migration and rule tests against a throwaway local Postgres database.
# Usage: supabase/tests/run_local.sh   (needs psql and a running Postgres)
set -euo pipefail
cd "$(dirname "$0")/.."
DB=shubhakaryam_test
PSQL=(psql -X -q -v ON_ERROR_STOP=1)
"${PSQL[@]}" -d postgres -c "drop database if exists $DB" -c "create database $DB"
"${PSQL[@]}" -d postgres -c "do \$\$ begin create role anon nologin; exception when duplicate_object then null; end \$\$" \
                         -c "do \$\$ begin create role authenticated nologin; exception when duplicate_object then null; end \$\$"
grep -v '^create role' tests/supabase_stub.sql | "${PSQL[@]}" -d $DB
for f in migrations/*.sql; do "${PSQL[@]}" -d $DB -f "$f"; done
"${PSQL[@]}" -d $DB -f tests/rules_test.sql
"${PSQL[@]}" -d $DB -f tests/emergency_admin_test.sql
"${PSQL[@]}" -d $DB -f tests/referral_test.sql
"${PSQL[@]}" -d $DB -f tests/chef_quotes_test.sql
"${PSQL[@]}" -d $DB -f tests/poojari_requests_test.sql
"${PSQL[@]}" -d $DB -f tests/account_deletion_test.sql
