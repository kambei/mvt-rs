# MVT Server: A Simple Vector Tile Server

This is a simple and high-speed vector tile server developed in Rust, using the Salvo web framework. It provides an efficient way to serve vector geospatial data over the web.

<div align="center">
  <img src="https://github.com/user-attachments/assets/f7726fd2-bd84-463b-8389-44d6a43fcef5" width="40%" />
</div>

**MVT Server** will allow you to publish any table or view with a geometry field as vector tiles through the definition in the layers' configuration. It will also enable the publication of styles to be used in tools like QGIS. These styles define how layers are displayed, including visualization scales, colors, labels, and other visual elements. This functionality ensures seamless integration with GIS tools, guaranteeing that vector tiles are rendered consistently and as intended across different platforms.

Requires a PostgreSQL server with PostGIS version 3.0.0 or higher, either local or remote. It relies on the use of the PostGIS function ST_AsMVT. More information can be found at https://postgis.net/docs/en/ST_AsMVT.html.

## Key Features

- Layer server, maps server (through Maplibre Style) and legends server.
- On-the-fly vector tile generation using PostgreSQL/PostGIS.
- Web-based administration for managing users, groups, layers, styles, categories, and more.
- Integrated caching with support for disk or Redis storage.
- Granular cache control at the layer level.
- Multiple source variants:
  - **Single layer**: one layer per source.
  - **Multi-layer by composition**: combining multiple layers into a single source.
  - **Multi-layer by category**: grouping layers by thematic categories.
- Built-in glyph and sprite server for custom styles.
- Layer access control via Basic Authentication or JWT.
- Initial i18n support.
- Max records control at the layer level.
- Alpha-stage API for querying and managing the layer catalog.


## TL;DR — Run with Docker Compose (PostGIS + Redis + optional Keycloak)

- Prerequisites: Docker and Docker Compose installed.
- First time setup (create local folders mounted by the containers):
  - mkdir -p config cache map_assets
- Start everything (MVT server + PostGIS + Redis):
  - docker compose up -d
- Open the app: http://localhost:5880
- Optional DB admin (Adminer): http://localhost:8081
- Optional auth (Keycloak): http://localhost:8080 (realm: mvt-dev, user: test / password: test)
- Logs: docker compose logs -f mvt-server

Redis is already wired via REDISCONN in docker-compose.yml; no extra steps needed.

Keycloak auto-config at startup
- The included Keycloak service auto-imports realm "mvt-dev" with a confidential client "mvt-server" configured to sign access tokens with HS256.
- The client secret is aligned with the MVT server JWTSECRET so tokens are accepted out-of-the-box.
  - client_id: mvt-server
  - client_secret: dev-mvt-keycloak-shared-secret-please-change (change in production)

Get a token and call MVT
- Get token:
  curl -s -X POST "http://localhost:8080/realms/mvt-dev/protocol/openid-connect/token" \
    -d "grant_type=password" \
    -d "client_id=mvt-server" \
    -d "client_secret=dev-mvt-keycloak-shared-secret-please-change" \
    -d "username=test" -d "password=test" | jq -r .access_token

- Use token:
  curl -H "Authorization: Bearer $TOKEN" http://localhost:5880/api/health

Using a custom Keycloak (optional)
- If you run your own Keycloak, configure a client with HS256 access token signature and set the MVT server JWTSECRET to that client's secret.
- Steps:
  1) Run your Keycloak.
  2) Create a realm and a confidential client with HS256 access token signature and note the Client Secret.
  3) Set docker-compose.yml environment JWTSECRET: "<keycloak_client_secret>" and restart mvt-server.

For more detailed Docker usage (volumes, troubleshooting, production notes), see DOCKER_README.md.

## Tutorial

[Show tutorial](TUTORIAL.md)

## Environment Variables (.env)


### Starting from version `0.13.2`, a CLI assistant is available to help you create your `.env` file.
To launch it, simply run:

```sh
./mvt-server -C
```
### The server uses environment variables for its configuration.
### Make sure to create a `.env` file at the root of your project with the following variables:


```sh
# Database connection URL (PostgreSQL)
DBCONN=postgres://user:pass@host:port/db

# Connection pool size
POOLSIZEMIN=3   # Minimum size of the connection pool
POOLSIZEMAX=5   # Maximum size of the connection pool

# Server settings
IPHOST=0.0.0.0  # The IP address where the server will listen
PORT=5880       # The port on which the server will run

# Redis connection (optional, overrides disk cache if provided)
REDISCONN=redis://127.0.0.1:6379

# Security settings
JWTSECRET=supersecretjwt # Used to create and validate JWT tokens
SESSIONSECRET=supersecretsession # Secret key for session management

# Directories
CONFIG=/path_to/config_dir             # Directory path for configuration files
CACHE=/path_to/cache_dir               # Directory path for cache storage
MAPASSETS=/path_to/map_assets_dir      # Directory path for map_assets storage
```

Remember the `.env` file has to kept secure and not shared in public repositories.

## About the Cache

There are two ways to perform caching:

- In-memory using MokaStore through the framework itself with a duration of 30 seconds.
- On disk or on Redis server following the layer's configuration. The disk cache is asynchronous, using **tokio::fs**

If a Redis connection is provided, either through the environment variable REDISCONN or the --redisconn argument, it will serve as the default cache. Otherwise, disk storage will be employed.

Regarding caching and filter application, it will only be saved when the filter is provided in the layer's configuration and will not be applied when it comes from a request to the server.

By default, the cache files are stored in the "cache" directory located at the root of your project. However, you can also specify a different location for the cache directory as an argument when starting the server. Example:

`./mvt-rs --cache /tmp/cache`


## Installation

To run the server, ensure you have Rust installed on your system.

https://www.rust-lang.org/tools/install


Then, you can compile and run the project as follows:

```sh
# Clone the repository
git clone https://github.com/mvt-proj/mvt-rs.git
# Navigate to the project directory
cd mvt-rs

# Create the .env file with the required environment variables

# Compile and run the server
cargo run

# Compile for production
cargo build --release
```


## Arguments

```
Usage: mvt-server [OPTIONS]

Options:
  -c, --config <CONFIGDIR>             Directory where config file is placed [default: config]
  -b, --cache <CACHEDIR>               Directory where cache files are placed [default: cache]
  -m, --mapassets <MAPASSETS>          Directory where map_assets files are placed [default: map_assets]
  -i, --host <HOST>                    Bind address [default: 0.0.0.0]
  -p, --port <PORT>                    Bind port [default: 5800]
  -d, --dbconn <DBCONN>                Database connection
  -n, --dbpoolmin <DBPOOLMIN>          Minimum database pool size [default: 2]
  -x, --dbpoolmax <DBPOOLMAX>          Maximum database pool size [default: 5]
  -r, --redisconn <REDISCONN>          Redis connection
  -j, --jwtsecret <JWTSECRET>          JWT secret key
  -s, --sessionsecret <SESSIONSECRET>  Session secret key
  -h, --help                           Print help
```

## Example

```
./mvt-server \
  --config config_folder \
  --cache cache_folder \
  --mapassets mapassets_folder \
  --host 127.0.0.1 \
  --port 8000 \
  --dbconn "postgres://user:password@localhost:5432/mydb" \
  --dbpoolmin 5 \
  --dbpoolmax 20 \
  --redisconn "redis://127.0.0.1:6379" \
  --jwtsecret "supersecretjwt" \
  --sessionsecret "supersecretsession"
```


## 🙌 Support This Project

If you find **MVT Server** useful, please consider supporting its development.
Your contribution helps improve the project and keep it actively maintained.

[![Donate](https://img.shields.io/badge/Donate-PayPal-blue.svg)](https://paypal.me/josejachuf)

Thank you for your support! 💖

## To-Do

- [ ] Metadata management
- [ ] Improve the API
- [ ] Create tutorial
- [x] Filter module (Initial version implemented)
