#!/bin/sh
set -e

if [ -n "${SUPABASE_DB_URL:-}" ]; then
  export SPRING_DATASOURCE_URL="${SUPABASE_DB_URL}"
  [ -n "${SUPABASE_DB_USER:-}" ] && export SPRING_DATASOURCE_USERNAME="${SUPABASE_DB_USER}"
  [ -n "${SUPABASE_DB_PASSWORD:-}" ] && export SPRING_DATASOURCE_PASSWORD="${SUPABASE_DB_PASSWORD}"
elif [ -n "${DATABASE_URL:-}" ]; then
  CLEAN_URL="${DATABASE_URL#postgresql://}"
  CLEAN_URL="${CLEAN_URL#postgres://}"
  USER_PASS="${CLEAN_URL%%@*}"
  HOST_DB="${CLEAN_URL#*@}"
  DB_USER="${USER_PASS%%:*}"
  DB_PASS="${USER_PASS#*:}"
  if [ "${HOST_DB}" = "${HOST_DB#*:}" ]; then
    HOST_PART="${HOST_DB%%/*}"
    DB_PATH="${HOST_DB#*/}"
    JDBC_HOST="${HOST_PART}:5432/${DB_PATH}"
  else
    JDBC_HOST="${HOST_DB}"
  fi
  export SPRING_DATASOURCE_URL="jdbc:postgresql://${JDBC_HOST}"
  export SPRING_DATASOURCE_USERNAME="${DB_USER}"
  export SPRING_DATASOURCE_PASSWORD="${DB_PASS}"
fi

exec java -Xmx384m -Djava.security.egd=file:/dev/./urandom -jar /app/app.jar
