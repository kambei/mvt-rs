#!/bin/sh
set -eu

# Import Limiti01012025 Reg01012025 shapefile into PostGIS at first database initialization
# This script runs inside the postgres container via docker-entrypoint-initdb.d

SHAPE_DIR="/data/Reg01012025"
DB_NAME="${POSTGRES_DB:-mvtdb}"
DB_USER="${POSTGRES_USER:-postgres}"
TABLE_NAME="reg01012025"
SCHEMA_NAME="public"

# Try to detect the .shp file within the directory
if [ -d "$SHAPE_DIR" ]; then
  SHP_FILE=$(ls "$SHAPE_DIR"/*.shp 2>/dev/null | head -n 1 || true)
else
  SHP_FILE=""
fi

if [ -z "$SHP_FILE" ]; then
  echo "[init-db] No .shp file found in $SHAPE_DIR. Skipping Reg01012025 import."
  exit 0
fi

# Ensure PostGIS extensions are enabled in the target database
psql -v ON_ERROR_STOP=1 -U "$DB_USER" -d "$DB_NAME" -c "CREATE EXTENSION IF NOT EXISTS postgis;"
psql -v ON_ERROR_STOP=1 -U "$DB_USER" -d "$DB_NAME" -c "CREATE EXTENSION IF NOT EXISTS postgis_topology;" || true

echo "[init-db] Importing shapefile: $SHP_FILE into ${SCHEMA_NAME}.${TABLE_NAME} (SRID 4326)"

# Use shp2pgsql (provided by postgis/postgis image) to load the shapefile
# -I create spatial index, -s sets SRID
shp2pgsql -I -s 4326 "$SHP_FILE" "${SCHEMA_NAME}.${TABLE_NAME}" | psql -v ON_ERROR_STOP=1 -U "$DB_USER" -d "$DB_NAME"

echo "[init-db] Import completed for ${SCHEMA_NAME}.${TABLE_NAME}"

# Ensure a 'regioni' table exists, populated from reg01012025, only if absent
psql -v ON_ERROR_STOP=1 -U "$DB_USER" -d "$DB_NAME" <<'SQL'
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.tables
    WHERE table_schema = 'public' AND table_name = 'regioni'
  ) THEN
    RAISE NOTICE '[init-db] Creating table public.regioni from public.reg01012025...';
    EXECUTE 'CREATE TABLE public.regioni AS TABLE public.reg01012025';
    -- create spatial index for performance
    EXECUTE 'CREATE INDEX IF NOT EXISTS regioni_geom_gix ON public.regioni USING GIST (geom)';
    RAISE NOTICE '[init-db] Table public.regioni created.';
  ELSE
    RAISE NOTICE '[init-db] Table public.regioni already exists. Skipping creation.';
  END IF;
END$$;
SQL