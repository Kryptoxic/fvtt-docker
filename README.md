# Foundry VTT - Docker

[![amd64](https://img.shields.io/docker/v/cryptoxic/fvtt-docker?arch=amd64&label=amd64&style=flat-square&filter=!latest)](https://hub.docker.com/r/cryptoxic/fvtt-docker/tags)
[![arm64](https://img.shields.io/docker/v/cryptoxic/fvtt-docker?arch=arm64&variant=v8&label=arm64&style=flat-square&filter=!latest)](https://hub.docker.com/r/cryptoxic/fvtt-docker/tags)
[![s390x](https://img.shields.io/docker/v/cryptoxic/fvtt-docker?arch=s390x&label=s390x&style=flat-square&filter=!latest)](https://hub.docker.com/r/cryptoxic/fvtt-docker/tags)

## Foundry VTT - Docker

This repository hosts the Foundry VTT `Dockerfile` for [cryptoxic/fvtt-docker](https://hub.docker.com/r/cryptoxic/fvtt-docker) on Docker Hub and [ghcr.io/kryptoxic/fvtt-docker](https://github.com/Kryptoxic/fvtt-docker/pkgs/container/fvtt-docker) on the GitHub Container Registry.

> Originally created by [BenjaminPrice](https://github.com/BenjaminPrice/fvtt-docker), based on the original [direckthit/fvtt-docker](https://hub.docker.com/r/direckthit/fvtt-docker) image. This fork is maintained by [Kryptoxic](https://github.com/Kryptoxic) following the archival of the upstream repository.

> [Foundry VTT](https://foundryvtt.com/) is a virtual tabletop for playing tabletop RPG games such as Dungeons & Dragons 5e.

A basic `docker-compose.yaml` file is included to get things up and running quickly.

### **Note**
At the request of the author of Foundry VTT, the source code for Foundry VTT is not included in this image. 

You will need to manually download the zip file from your Foundry VTT account on the [official Foundry VTT website](https://foundryvtt.com/).

### **Supported Foundry VTT Versions**
The image runs Node.js 26, which is what Foundry VTT V14 recommends. Foundry VTT V13 and older do not run on Node.js 24 or newer, so they are not supported by current images.

---

## **Recommended Hosting**

Hosting your server on a dedicated server is recommended. These can be quite cheap.

If you don't have a preferred provider, a $5 Ubuntu server from either of the below options are good considerations.

### **Hosting Options**

#### Linode (Akamai)
A great cheap provider with servers all around the globe. They're one of the older VPS providers still around.

[Sign Up](https://www.linode.com/)

#### Digital Ocean
Another great cheap provider with servers all around the globe.

[Sign Up](https://www.digitalocean.com/)

---

## **Installation**

## Prerequisites

- [Docker](https://docs.docker.com/engine/install/)
- [Docker Compose](https://docs.docker.com/compose/install/) (v2, the `docker compose` plugin)

## Instructions

### Step 0 - Install Prerequisites

***Ensure you have both Docker and Docker Compose installed by following the directions in the links above.***

### Step 1 - Download the `docker-compose.yaml` file

Manually download it or use the command below

```shell
wget https://raw.githubusercontent.com/Kryptoxic/fvtt-docker/master/docker-compose.yaml
```

### Step 2 - Download the Foundry VTT Zip File

- Navigate to your User Profile page and find your Software Download Links on your license page.
- Download the `Node.js` version.
- Save it to the same directory as the `docker-compose.yaml` file from the previous step.

### Step 3 - Create your data directory

This directory is where your games, images, etc will all be stored and persisted when the docker container is restarted.

Either manually create the directory or use this shell command (linux/mac/WSL only) to create the directory in your user home:

```shell
mkdir $HOME/foundryvtt-data/
```

### Step 4 - Create your app directory (optional)

This is where Foundry VTT is installed from the zip file, and where you can place your custom login screen. You only need to perform this step if you want a custom login screen on foundryVTT or want the install to survive the container being recreated.

Either manually create the directory or use this shell command (linux/mac/WSL only) to create the directory in your user home:

```shell
mkdir $HOME/foundryvtt-app/
```

### Step 5 - Modify the `docker-compose.yaml` file

#### Set your data directory by modifying this line:

```yaml
- /path/to/your/foundry/data/directory:/data/foundryvtt
```

Example:

```yaml
- /home/player1/foundryvtt-data:/data/foundryvtt
```

#### Set your download directory (where you saved your zip file) by modifying this line:

```yaml
- /path/to/your/foundry/zip/file:/host:ro
```

Example:

```yaml
- /home/player1/downloads:/host:ro
```

#### Set your app directory (where the app and login screen resides) by modifying this line:

```yaml
- /path/to/your/foundry/app/file:/opt/foundryvtt/resources/app
```

Example:

```yaml
- /home/player1/foundryvtt-app:/opt/foundryvtt/resources/app
```

### Step 6 - Run the server

```shell
docker compose up -d
```

On first start the container installs Foundry VTT from the zip file. On later starts it only reinstalls if the zip file has changed, so restarts are quick and your app directory is left alone.

### Step 7 - Access the server

Navigate to your server in your webbrowser (by IP address, is recommended)

`http://127.0.0.1:30000/`

Replace `127.0.0.1` with your own IP address.


### Step 8 - Customize your login screen

you can customize your login screen using a fix such as this one:
[prettier login screen](https://github.com/TheEpicSnowWolf/Foundry-VTT-Prettier-Login-Screen)

Customizations in the app directory are kept across restarts, but they are overwritten when you update Foundry VTT, so you will need to reapply them after an update.

---

## **Updating Foundry VTT**

1. Download the new `Node.js` zip file from your Foundry VTT license page into your download directory.
2. Restart the container: `docker compose restart`

If there is more than one Foundry zip file in the download directory, the most recently modified one is used, and the others are listed in the logs. Once Foundry VTT is installed you can delete the zip file: the container will keep starting the installed version until a new zip file appears.

---

## **Pinning to a Specific Version**

The provided `docker-compose.yaml` uses the `:latest` tag, which always tracks the most recent build of `master`. For a more stable deployment, pin to a specific build by updating the `image:` line in your `docker-compose.yaml`.

Every build of `master` is also tagged with its build date and commit, for example:

```yaml
image: cryptoxic/fvtt-docker:2026.12.19-1a2b3c4
```

Published releases are tagged with their version, both in full (`1.2.3`) and as `major.minor` (`1.2`), which follows the latest patch release:

```yaml
image: cryptoxic/fvtt-docker:1.2
```

Available versions are listed on the [Docker Hub tags page](https://hub.docker.com/r/cryptoxic/fvtt-docker/tags) and the [GHCR package page](https://github.com/Kryptoxic/fvtt-docker/pkgs/container/fvtt-docker).

## **Using GitHub Container Registry Instead**

The same multi-architecture image is published to both Docker Hub and the GitHub Container Registry. To pull from GHCR instead, replace the `image:` line in `docker-compose.yaml` with:

```yaml
image: ghcr.io/kryptoxic/fvtt-docker:latest
```

## **Supported Architectures**

Each tagged image is built for the following platforms:

- `linux/amd64`
- `linux/arm64/v8`
- `linux/s390x`

