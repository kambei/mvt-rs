# MVT-Server Docker Setup

Este proyecto incluye configuración completa de Docker para ejecutar MVT-RS con PostgreSQL+PostGIS y Redis.

## Requisitos

- Docker
- Docker Compose

## Estructura de archivos

```
mvt-rs/
├── Dockerfile                # Imagen multi-stage para MVT-RS
├── docker-compose.yml       # Orquestación de servicios
├── .dockerignore           # Archivos excluidos del build
├── config/                 # Configuraciones de la aplicación
├── cache/                  # Directorio de caché
├── map_assets/            # Recursos de mapas
└── DOCKER_README.md       # Este archivo
```

## Servicios incluidos

### 1. mvt-server
- **Puerto**: 5880
- **Descripción**: Aplicación principal MVT-RS
- **Dependencias**: PostgreSQL, Redis

### 2. postgres
- **Puerto**: 5432
- **Imagen**: postgis/postgis:15-3.4
- **Base de datos**: mvtdb
- **Usuario**: mvtuser
- **Contraseña**: mvtpass

### 3. redis
- **Puerto**: 6379
- **Imagen**: redis:7-alpine
- **Funcionalidad**: Caché para tiles

### 4. adminer (opcional)
- **Puerto**: 8081
- **Funcionalidad**: Administrador web de base de datos

### 5. keycloak (opcional)
- **Puerto**: 8080
- **Funcionalidad**: Proveedor de identidad (OIDC) para autenticación JWT (realm preconfigurado: mvt-dev, usuario: test / contraseña: test)
- **Cliente preconfigurado**: mvt-server (confidential, HS256). El secreto del cliente coincide con JWTSECRET del servicio mvt-server para que funcione automáticamente al iniciar.
  - client_id: mvt-server
  - client_secret (DEV): dev-mvt-keycloak-shared-secret-please-change

## Comandos básicos

### Iniciar todos los servicios
```bash
docker-compose up -d
```

### Ver logs
```bash
# Todos los servicios
docker-compose logs -f

# Solo MVT-RS
docker-compose logs -f mvt-server

# Solo PostgreSQL
docker-compose logs -f postgres
```

### Detener servicios
```bash
docker-compose down
```

### Reconstruir la aplicación
```bash
docker-compose build --no-cache mvt-server
docker-compose up -d
```

### Acceder al contenedor
```bash
# MVT-RS
docker-compose exec mvt-server bash

# PostgreSQL
docker-compose exec postgres psql -U mvtuser -d mvtdb
```

## Configuración

### Variables de entorno importantes

Las siguientes variables están configuradas en `docker-compose.yml`:

```yaml
environment:
  # Base de datos
  DBCONN: "postgres://mvtuser:mvtpass@postgres:5432/mvtdb"
  
  # Redis (opcional)
  REDISCONN: "redis://redis:6379"
  
  # Seguridad (¡CAMBIAR EN PRODUCCIÓN!)
  JWTSECRET: "supersecretjwt-changeme-in-production"
  SESSIONSECRET: "supersecretsession-changeme-in-production"
```

### Personalización

Para personalizar la configuración:

1. **Crear archivo `.env`** (opcional):
```bash
# Copiar el ejemplo
cp .env.example .env
# Editar con tus valores
```

2. **Modificar docker-compose.yml** para usar el archivo `.env`:
```yaml
env_file:
  - .env
```

## Acceso a los servicios

Una vez iniciados los servicios:

- **MVT-RS**: http://localhost:5880
- **Keycloak**: http://localhost:8080
- **PostgreSQL**: localhost:5432
- **Redis**: localhost:6379

## Configuración de datos geoespaciales

### Conectar a PostgreSQL y configurar datos

1. Conéctate a PostgreSQL con psql:
```bash
docker-compose exec postgres psql -U mvtuser -d mvtdb
```

2. Crear tabla de ejemplo:
```sql
-- Crear tabla de ejemplo
CREATE TABLE public.example_points (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    description TEXT,
    geom GEOMETRY(POINT, 4326)
);

-- Insertar datos de ejemplo
INSERT INTO public.example_points (name, description, geom) VALUES 
('Punto 1', 'Descripción del punto 1', ST_GeomFromText('POINT(-58.3816 -34.6037)', 4326)),
('Punto 2', 'Descripción del punto 2', ST_GeomFromText('POINT(-58.3700 -34.6100)', 4326));

-- Crear índice espacial
CREATE INDEX idx_example_points_geom ON public.example_points USING GIST (geom);
```

### Configurar capa en MVT-RS

1. Accede a la interfaz web: http://localhost:5880
2. Configura una nueva capa con los datos de ejemplo
3. Publica la capa como vector tiles

## Volúmenes persistentes

Los datos se mantienen en volúmenes Docker:

- `postgres_data`: Datos de PostgreSQL
- `redis_data`: Datos de Redis
- `./config`: Configuraciones de MVT-RS
- `./cache`: Caché de tiles
- `./map_assets`: Recursos de mapas

## Problemas comunes

### 1. Puerto ocupado
```bash
# Verificar puertos en uso
netstat -tlnp | grep :5880

# Cambiar puerto en docker-compose.yml
ports:
  - "5881:5880"  # Cambiar 5880 por otro puerto
```

### 2. Problemas de permisos
```bash
# Dar permisos a directorios
chmod -R 755 config cache map_assets
```

### 3. Reiniciar servicios
```bash
# Reiniciar solo MVT-RS
docker-compose restart mvt-server

# Reiniciar todo
docker-compose restart
```

## Producción

Para producción, asegúrate de:

1. **Cambiar secretos** en `docker-compose.yml`
2. **Usar variables de entorno** en lugar de valores hardcodeados
3. **Configurar proxy reverso** (nginx, traefik)
4. **Habilitar SSL/TLS**
5. **Configurar backups** de PostgreSQL
6. **Monitorear recursos** y logs

### Ejemplo de producción con nginx

```yaml
# docker-compose.prod.yml
version: '3.8'

services:
  mvt-server:
    build: .
    environment:
      DBCONN: "${DB_CONNECTION_STRING}"
      JWTSECRET: "${JWT_SECRET}"
      SESSIONSECRET: "${SESSION_SECRET}"
    networks:
      - internal
    # No exponer puertos directamente
    
  nginx:
    image: nginx:alpine
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - ./nginx.conf:/etc/nginx/nginx.conf:ro
      - ./certs:/etc/nginx/certs:ro
    depends_on:
      - mvt-server
    networks:
      - internal

networks:
  internal:
    driver: bridge
```

## Soporte

Si tienes problemas:

1. Revisa los logs: `docker-compose logs -f`
2. Verifica el estado: `docker-compose ps`
3. Consulta la documentación original del proyecto
4. Abre un issue en el repositorio del proyecto


## Autenticación con Keycloak (inicio automático)

El servicio Keycloak se auto-configura con el realm "mvt-dev" y un cliente confidencial "mvt-server" que firma los access tokens con HS256. El secreto del cliente coincide con `JWTSECRET` del servicio `mvt-server`, por lo que puedes autenticarte sin configuraciones adicionales.

- Realm: mvt-dev
- Usuario de prueba: test / test
- client_id: mvt-server
- client_secret (DEV): dev-mvt-keycloak-shared-secret-please-change

Obtén un token y úsalo para llamar a la API:

```bash
# Obtener token (grant type: password)
TOKEN=$(curl -s -X POST \
  http://localhost:8080/realms/mvt-dev/protocol/openid-connect/token \
  -d grant_type=password \
  -d client_id=mvt-server \
  -d client_secret=dev-mvt-keycloak-shared-secret-please-change \
  -d username=test \
  -d password=test | jq -r .access_token)

echo "$TOKEN" | head -c 20; echo

# Usar token contra el servidor MVT
curl -H "Authorization: Bearer $TOKEN" http://localhost:5880/api/health
```

Producción: cambia el secreto en `docker-compose.yml` (JWTSECRET) y el del cliente en la configuración/realm de Keycloak (o crea/actualiza un cliente propio) y reinicia los servicios.
