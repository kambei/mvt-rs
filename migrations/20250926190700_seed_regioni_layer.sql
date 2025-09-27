-- Seed layer for public.regioni table so it is available as tiles immediately
-- This mirrors the configuration used for Reg01012025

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
    '9b5a0b82-8f36-4e3f-9b3e-6c5e7a9f1d02',                                -- id
    'cf8cdae0-78e8-490e-84bc-b75a5d1fa625',                                -- category (public)
    'POLYGON',                                                             -- geometry
    'regioni',                                                             -- name (used as source-layer and tile layer name)
    'Regioni',                                                             -- alias
    'Region boundaries cloned from Reg01012025 into public.regioni at init', -- description
    'public',                                                              -- schema
    'regioni',                                                             -- table_name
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
