# Docker

## Building the Image

Want to test drive the dotfiles in an isolated container?
Navigate to the repository root and build the Dockerfile in the `docker` directory.

```bash
docker build -f ./docker/Dockerfile -t dotfiles .
```

Obtain a shell in the container.

```bash
docker run -it --rm dotfiles:latest
```

Try `fastfetch`, `nvim`, or other installed applications.
