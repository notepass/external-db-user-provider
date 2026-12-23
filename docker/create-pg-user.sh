#!/bin/bash
set -eo pipefail

DB_NAME="$1"
DB_USER="$1"
DB_PASS="$2"

if [ -z "$DB_NAME" ] || [ -z "$DB_USER" ] || [ -z "$DB_PASS" ]; then
  echo "Usage: $0 <db_name> <db_pass> [extension] [extension ...]"
  exit 1
fi

DB_EXISTS=$(psql -d postgres -tA -c "SELECT 1 FROM pg_database WHERE datname = '$DB_NAME';")

if [ -z "$DB_EXISTS" ]; then
  RESULT="created"
  psql -d postgres <<EOF
\set ON_ERROR_STOP on
CREATE DATABASE $DB_NAME;
CREATE USER $DB_USER WITH ENCRYPTED PASSWORD '$DB_PASS';
GRANT ALL PRIVILEGES ON DATABASE $DB_NAME TO $DB_USER;
ALTER DATABASE $DB_NAME OWNER TO $DB_USER;
\c $DB_NAME $PG_ADMIN_USER_USERNAME
ALTER SCHEMA public OWNER TO $DB_USER;
GRANT ALL ON SCHEMA public TO $DB_USER;
EOF
else
  USER_EXISTS=$(psql -d postgres -tA -c "SELECT 1 FROM pg_roles WHERE rolname = '$DB_USER';")
  if [ -z "$USER_EXISTS" ]; then
    RESULT="adopted-new-user"
    psql -d postgres <<EOF
\set ON_ERROR_STOP on
CREATE USER $DB_USER WITH ENCRYPTED PASSWORD '$DB_PASS';
GRANT ALL PRIVILEGES ON DATABASE $DB_NAME TO $DB_USER;
ALTER DATABASE $DB_NAME OWNER TO $DB_USER;
\c $DB_NAME $PG_ADMIN_USER_USERNAME
ALTER SCHEMA public OWNER TO $DB_USER;
GRANT ALL ON SCHEMA public TO $DB_USER;
EOF
  else
    RESULT="adopted-existing-user"
    psql -d postgres <<EOF
\set ON_ERROR_STOP on
ALTER USER $DB_USER WITH PASSWORD '$DB_PASS';
EOF
  fi
fi

for ext in "${@:3}"
do
  echo "Creating extension $ext in database $DB_NAME"
  psql -U "$PG_ADMIN_USER_USERNAME" -d "$DB_NAME" -c "CREATE EXTENSION IF NOT EXISTS $ext CASCADE;"
done

echo "RESULT: $RESULT"
