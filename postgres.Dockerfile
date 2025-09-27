# Extends the official PostGIS image to include shp2pgsql (PostGIS client utils)
FROM postgis/postgis:15-3.4

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
       postgis \
       postgresql-15-postgis-3 \
       postgresql-15-postgis-3-scripts \
    && rm -rf /var/lib/apt/lists/*
