# ComfyUI ROCm Container

A small Docker Compose deployment for running ComfyUI with AMD GPUs through ROCm. This repository contains only container build and deployment configuration; it does not include models, workflows, custom nodes, prompts, generated images, or personal data.

## Requirements

- Linux with Docker Engine and the Docker Compose plugin.
- An AMD GPU supported by the selected ROCm/PyTorch image.
- Host device nodes `/dev/kfd` and `/dev/dri`.
- Sufficient disk space for the ROCm image, ComfyUI dependencies, models, and generated files.

The Dockerfile currently uses the ROCm 7.0.2 PyTorch image based on Ubuntu 24.04, Python 3.13, and PyTorch 2.9.1. GPU compatibility depends on the exact GPU and host driver stack; check the ROCm image compatibility before deployment.

## Configure

1. Copy the example environment file:

   ```sh
   cp .env.example .env
   ```

2. Review `.env`:
   - Keep `COMFYUI_BIND_ADDRESS=127.0.0.1` for local-only access. Change it to a trusted LAN address only if remote access is needed.
   - Set `COMFYUI_MODELS_PATH` to a host directory containing your model folders.
   - Set `ROCR_VISIBLE_DEVICES` to the GPU index or indices you intend to expose.
   - Set `VIDEO_GID` and `RENDER_GID` to the numeric host group IDs reported by `getent group video render`.
   - Set `COMFYUI_REF` to a ComfyUI tag or commit hash when you want to pin the upstream source revision. The default `master` tracks a moving branch.

3. Create the persistent host directories:

   ```sh
   mkdir -p data models
   ```

   If `COMFYUI_MODELS_PATH` points elsewhere, create that directory instead. Keep models and generated/private data out of Git.

## Build and run

   ```sh
   docker compose build
   docker compose up -d
   docker compose ps
   docker compose logs -f comfyui
   ```

With the default bind address, open <http://127.0.0.1:8188> on the Docker host. Stop the service with `docker compose down`; host data in the bind-mounted directories remains in place.

## Access and security

The service has no additional authentication layer in this configuration. It binds to localhost by default. If you change the bind address to expose it on a LAN, restrict access to a trusted network or place it behind an appropriately secured access layer. Do not expose the port directly to the public internet.

The container receives access to the host's ROCm device nodes and runs with `seccomp=unconfined`, as commonly required by ROCm workloads. Use this configuration only on a host you control.

## Repository contents

- `Dockerfile` â builds ComfyUI on the ROCm/PyTorch base image.
- `docker-compose.yml` â GPU devices, host port, model storage, and persistent runtime data.
- `.env.example` â portable configuration defaults.
- `.gitignore` â excludes local data, credentials, models, and generated/runtime artifacts.
- `.dockerignore` â excludes models and runtime files from the build context.

The `data/` mount stores ComfyUI input, output, and user data. The separate models mount keeps large checkpoints outside the repository. Back up these host directories independently.

## Third-party components

The PolyForm Noncommercial License 1.0.0 in this repository applies only to original files that Sven Hotzkow is entitled to license. ComfyUI, ROCm, PyTorch, Docker, the base image, and downloaded models are separate third-party works governed by their own licenses and terms. Check each model's license before use or redistribution.
