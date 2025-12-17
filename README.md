# Servers Stack

This repository contains the Docker Compose configurations for the various servers used in the Dying Star project.

## Included Services

### Horizon

The Horizon server is packaged in the `horizon` directory. It includes:
- A Dockerfile for building the Horizon server image with horizon-server official repository and additional plugins from dying-star repository (https://github.com/DyingStar-game/horizonserver).

The docker image is a multi-layer image:
- The first layer pull from git the horizon-server repository and dying-star repository.
- The second stage build the horizon-server with the plugins from dying-star repository with rust.
- The third stage copy the built binary and the configuration files to a distroless image.

### SDO (Static Data Object)

The SDO service manages static game data and real-time updates using a combination of messaging and databases:

- **Mosquitto**: MQTT broker (ports 1883/9001) for real-time messaging and WebSocket support.
- **MariaDB**: Relational database for persistent storage of SDO data.
- **App (PHP)**: A PHP application (likely running scripts or event loop) that handles logic, database interactions, and MQTT topic subscriptions.

### PersistInfra (Persistence Layer)

This handles the core graph database infrastructure using DGraph:

- **DGraph Zero**: Cluster manager for DGraph.
- **DGraph Alpha**: Data nodes (Alpha, Alpha1, Alpha2) that store and retrieve graph data.
- **DGraph Ratel**: Web-based UI for visualizing and querying the DGraph database (port 8000).
- **Volumes**: Data is persisted in named volumes (`dgraph`, `dgraph1`, `dgraph2`).

## Environment Variables

In order to customize the ports used by the services, you can set the following environment variables in a `.env` file at the root of the repository.

## Development

The default `docker-compose.yml` (and `make dev`) is intended for running the **latest pre-built version** of the stack.

- It pulls the latest `horizon` image from the registry (`ghcr.io/dyingstar-game/horizonserver:latest`).
- It **DOES NOT** include the Game Server container.
- Use this if you want to test the current "stable" / main branch version of the backend services without building from your local source.

To run the entire stack locally, you can use the following command:

```bash
docker-compose up -d --build
``` 

You can also use the Makefile provided in the root of the repository for convenience:

```bash
make dev
``` 

You can stop the stack with:

```bash
make stop-dev
```

## Local Source Development

To run the stack using your **local source code** (repositories cloned next to `servers/` folder), use `docker-compose.local.yml`. This mode builds images directly from your local `horizonserver` and `DyingStar` directories.

It also uses a specific environment file `.env.local` (created from `.env`) to allow separating port configurations between production-like stacks and local dev stacks.

```bash
docker compose -f docker-compose.local.yml --env-file .env.local --profile gameserver up --build -d
```

Or via Makefile (includes `--profile gameserver` by default):

```bash
make start-local
# Alias: make sl
```

To stop the local stack:

```bash
make stop-local
# Alias: make sdl
```

### Docker Compose Profiles

We use [Docker Compose Profiles](https://docs.docker.com/compose/profiles/) to manage which services are started. This allows us to keep a single configuration file but optionally exclude heavy or unnecessary services.

- **`gameserver`**: This profile enables the Godot Game Server (`game-server`) container.
    - **Included**: When running with `--profile gameserver` (or via `make start-local`), the game server starts alongside Horizon and SDO.
    - **Excluded**: If you run `docker compose -f docker-compose.local.yml up` *without* the profile, only the core infrastructure (Horizon, SDO, Database) will start. This is useful for working on the backend/web components without the overhead of the game server.

To explicitly **exclude** the game server while using the `Makefile`, you would need to run the raw docker command without the profile:
`docker compose -f docker-compose.local.yml up --build -d`

## Launching the Client

To launch the Godot client configured for the local stack:

```powershell
./launch_client.ps1
```

This script:
1.  Copies `gameserver/client.local.ini` (local config) to the `DyingStar` project root.
2.  Launches Godot pointing to the `DyingStar` project.


