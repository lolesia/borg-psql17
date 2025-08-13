# Borgmatic + PostgreSQL 17 Docker

Docker container for **Borgmatic** with support for **PostgreSQL 17** and modern GPU/CPU architectures.  
Includes **S6 Overlay** to manage services, pre-installed dependencies, and optimizations for reliable backups.

## Features

- Ubuntu 22.04 base
- Multi-architecture support (amd64, arm64)
- S6 Overlay for process supervision
- Python 3 & pip with Borgmatic installed
- PostgreSQL 17 client installed and ready
- Handles Borg issue with newer PostgreSQL dumps
- Volumes for configuration and cache:
  - `/root/.borgmatic`
  - `/root/.config/borg`
  - `/root/.cache/borg`
- HEALTHCHECK for configuration validation
- Bash completion for Borgmatic

## Why this container?

Borgmatic is great for backups, but **newer PostgreSQL versions (17+)** sometimes cause issues when creating dumps.  
This container ensures that:  

- All dependencies are correctly installed  
- `pg_dump` from PostgreSQL 17 works reliably  
- Borgmatic can create, prune, and validate backups without crashing  
- Easy to integrate into Docker Compose workflows  

## Usage

### Build

```bash
docker build -t borgmatic-pg17 .
```

### Run

```bash
docker run -it --rm \
  -v /path/to/backups:/root/.borgmatic \
  -v /path/to/borgrepo:/root/.config/borg \
  borgmatic-pg17
```
