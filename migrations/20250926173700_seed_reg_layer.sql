-- Seed layer for Limiti01012025 Reg01012025 at first app startup
-- This inserts a published layer pointing to PostGIS table public.reg01012025

INSERT OR IGNORE INTO layers (
    id,
    category,
    geometry,
    name,
    alias,
    description,
    schema,
    table_name,
    fields,
    filter,
    srid,
    geom,
    sql_mode,
    buffer,
    extent,
    zmin,
    zmax,
    zmax_do_not_simplify,
    buffer_do_not_simplify,
    extent_do_not_simplify,
    clip_geom,
    delete_cache_on_start,
    max_cache_age,
    published,
    url,
    groups,
    max_records
) VALUES (
    'f9aaf86b-9f3f-4c9a-bcb0-5e1d9b2f4c01',                                -- id
    'cf8cdae0-78e8-490e-84bc-b75a5d1fa625',                                -- category (public)
    'POLYGON',                                                             -- geometry
    'Reg01012025',                                                         -- name
    'Reg01012025',                                                         -- alias
    'Layer seeded from Limiti01012025/Reg01012025 shapefile at compose startup', -- description
    'public',                                                              -- schema
    'reg01012025',                                                         -- table_name
    'gid',                                                                 -- fields (safe default present in shp2pgsql imports)
    NULL,                                                                  -- filter
    4326,                                                                  -- srid
    'geom',                                                                -- geom column
    'CTE',                                                                 -- sql_mode
    NULL,                                                                  -- buffer
    NULL,                                                                  -- extent
    NULL,                                                                  -- zmin
    NULL,                                                                  -- zmax
    NULL,                                                                  -- zmax_do_not_simplify
    NULL,                                                                  -- buffer_do_not_simplify
    NULL,                                                                  -- extent_do_not_simplify
    1,                                                                     -- clip_geom (true)
    0,                                                                     -- delete_cache_on_start (false)
    NULL,                                                                  -- max_cache_age
    1,                                                                     -- published (true)
    NULL,                                                                  -- url (not an external source)
    '',                                                                    -- groups (empty)
    0                                                                      -- max_records (no limit)
);
