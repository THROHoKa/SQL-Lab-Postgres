#!/usr/bin/env bash
set -euo pipefail

data_root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
declare -a databases=() setups=()
shopt -s nullglob
for setup in "$data_root"/*/*.sql; do
    folder=$(basename -- "$(dirname -- "$setup")")
    database=$(basename -- "$setup" .sql)
    [[ ${folder,,} == ${database,,} ]] || continue
    database=${database,,}
    if [[ ! $database =~ ^[a-z][a-z0-9_]{0,62}$ || $database =~ ^(postgres|template[01]|demo_imports)$ ]]; then
        printf 'Invalid or reserved demo database name: %s\n' "$database" >&2
        exit 1
    fi
    for existing in "${databases[@]}"; do
        [[ $existing != "$database" ]] || { printf 'Duplicate setup: %s\n' "$database" >&2; exit 1; }
    done
    databases+=("$database")
    setups+=("$setup")
done
(( ${#databases[@]} > 0 )) || { echo 'No database setups found.' >&2; exit 1; }
if [[ ${1:-} == --list ]]; then
    printf '%s\n' "${databases[@]}"
    exit 0
fi

export PGHOST=${PGHOST:-postgres} PGUSER=${PGUSER:-postgres} PGCONNECT_TIMEOUT=5
[[ ${QUIZ_DB_PASSWORD:-} =~ ^Quiz7_[a-f0-9]{48}$ ]] || {
    echo 'The quiz password is missing or invalid. Run the build script.' >&2
    exit 1
}
slide_password() {
    local digest
    digest=$(printf '%s%s' "$1" "$QUIZ_DB_PASSWORD" | sha256sum)
    printf 'Slide7_%s' "${digest%% *}"
}
sql() { psql -X -v ON_ERROR_STOP=1 "$@"; }

sql -d postgres <<SQL
SELECT format('CREATE ROLE %I LOGIN', role)
FROM unnest(ARRAY['demo_quiz','demo_slide_zoo','demo_slide_advanced','demo_slide_trigger']) AS role
WHERE NOT EXISTS (SELECT FROM pg_roles WHERE rolname = role)
\gexec
ALTER ROLE demo_quiz PASSWORD '$QUIZ_DB_PASSWORD';
ALTER ROLE demo_slide_zoo PASSWORD '$(slide_password 'demo-slide-sql:')';
ALTER ROLE demo_slide_advanced PASSWORD '$(slide_password 'demo-slide-sql:advanced:')';
ALTER ROLE demo_slide_trigger PASSWORD '$(slide_password 'demo-slide-sql:trigger:')';
CREATE SCHEMA IF NOT EXISTS demo_imports;
CREATE TABLE IF NOT EXISTS demo_imports.datasets (
    name text PRIMARY KEY, loaded boolean NOT NULL DEFAULT false
);
SQL

for i in "${!databases[@]}"; do
    database=${databases[i]}
    setup=${setups[i]}
    state=$(sql -d postgres -Atc "SELECT loaded FROM demo_imports.datasets WHERE name = '$database'")
    if [[ $state == t ]]; then
        printf 'Already loaded: %s\n' "$database"
        continue
    fi
    exists=$(sql -d postgres -Atc "SELECT 1 FROM pg_database WHERE datname = '$database'")
    if [[ -z $state && $exists == 1 ]]; then
        printf 'Database %s already exists outside the installer. Its contents were preserved.\n' "$database" >&2
        exit 1
    fi
    sql -d postgres -c "INSERT INTO demo_imports.datasets (name) VALUES ('$database') ON CONFLICT DO NOTHING"
    if [[ -z $exists ]]; then
        sql -d postgres -c "CREATE DATABASE \"$database\" TEMPLATE template0 ENCODING 'UTF8'"
    fi
    printf 'Loading %s from %s\n' "$database" "$setup"
    sql -q -d "$database" -f "$setup" >/dev/null
    tables=$(sql -d "$database" -Atc "SELECT count(*) FROM pg_tables WHERE schemaname = 'public'")
    [[ $tables =~ ^[1-9][0-9]*$ ]] || { printf 'No tables in %s\n' "$database" >&2; exit 1; }
    sql -d postgres -c "UPDATE demo_imports.datasets SET loaded = true WHERE name = '$database'"
    printf 'Loaded and verified: %s\n' "$database"
done

for database in "${databases[@]}"; do
    sql -d "$database" <<SQL
REVOKE CONNECT, TEMPORARY ON DATABASE "$database" FROM PUBLIC;
REVOKE CREATE ON SCHEMA public FROM PUBLIC;
GRANT CONNECT ON DATABASE "$database" TO demo_quiz;
GRANT USAGE ON SCHEMA public TO demo_quiz;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO demo_quiz;
SQL
done
sql -d zoo <<'SQL'
GRANT CONNECT ON DATABASE zoo TO demo_slide_zoo;
GRANT USAGE ON SCHEMA public TO demo_slide_zoo;
GRANT SELECT ON animal, relishes TO demo_slide_zoo;
SQL
sql -d advancedsqlslides <<'SQL'
GRANT CONNECT ON DATABASE advancedsqlslides TO demo_slide_advanced, demo_slide_trigger;
GRANT USAGE ON SCHEMA public TO demo_slide_advanced, demo_slide_trigger;
REVOKE EXECUTE ON ALL FUNCTIONS IN SCHEMA public FROM PUBLIC;
GRANT SELECT ON products, customers, orders, order_items TO demo_slide_advanced;
GRANT EXECUTE ON FUNCTION getAge(int), getCustomerSales(int), getABCLevel(character),
    getCumulativeSales(int), getCustomerClassification(int) TO demo_slide_advanced;
GRANT EXECUTE ON FUNCTION runTriggerDemo(text, boolean) TO demo_slide_trigger;
SQL
