# Docker

Want to test drive the dotfiles in an isolated container?
Below are instructions for building the image from scratch or pulling the pre-built image from Github.

## Building the Image

Navigate to the repository root and build the Dockerfile in the `docker` directory.

```bash
docker build -f ./docker/Dockerfile -t dotfiles .
```

Obtain a shell in the container.

```bash
docker run -it --rm dotfiles:latest
```

Try `fastfetch`, `nvim`, or other installed applications.

## Pre-built Image

The pre-built docker image (built on Ubuntu 24.04) can be used with

```bash
docker pull ghcr.io/alexarbogast/dotfiles:latest
docker run -it --rm dotfiles:latest
```
