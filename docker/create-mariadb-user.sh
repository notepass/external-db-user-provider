#!/bin/bash
set -eo pipefail
DB_NAME="$1"
DB_USER="$1"
DB_PASS="$2"

if [ -z "$DB_NAME" ] || [ -z "$DB_USER" ] || [ -z "$DB_PASS" ]; then
  echo "Usage: $0 <db_name> <db_pass>"
  exit 1
fi

DB_EXISTS=$(mysql -u "$MARIADB_ADMIN_USER_USERNAME" -N -B -e "SELECT SCHEMA_NAME FROM information_schema.SCHEMATA WHERE SCHEMA_NAME='$DB_NAME';")

if [ -z "$DB_EXISTS" ]; then
  RESULT="created"
  mysql -u "$MARIADB_ADMIN_USER_USERNAME" <<EOF
CREATE DATABASE $DB_NAME;
CREATE USER '$DB_USER'@'%' IDENTIFIED BY '$DB_PASS';
GRANT ALL PRIVILEGES ON $DB_NAME.* TO '$DB_USER'@'%';
FLUSH PRIVILEGES;
EOF
else
  USER_EXISTS=$(mysql -u "$MARIADB_ADMIN_USER_USERNAME" -N -B -e "SELECT User FROM mysql.user WHERE User='$DB_USER' AND Host='%';")
  if [ -z "$USER_EXISTS" ]; then
    RESULT="adopted-new-user"
    mysql -u "$MARIADB_ADMIN_USER_USERNAME" <<EOF
CREATE USER '$DB_USER'@'%' IDENTIFIED BY '$DB_PASS';
GRANT ALL PRIVILEGES ON $DB_NAME.* TO '$DB_USER'@'%';
FLUSH PRIVILEGES;
EOF
  else
    RESULT="adopted-existing-user"
    mysql -u "$MARIADB_ADMIN_USER_USERNAME" <<EOF
ALTER USER '$DB_USER'@'%' IDENTIFIED BY '$DB_PASS';
FLUSH PRIVILEGES;
EOF
  fi
fi

echo "RESULT: $RESULT"
