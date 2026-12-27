FROM ubuntu:24.04

ARG USERNAME=alex

ENV DEBIAN_FRONTEND=noninteractive
ENV NIX_CONFIG="experimental-features = nix-command flakes"

# Install prerequisites and create a non-root user
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    git \
    xz-utils \
    && rm -rf /var/lib/apt/lists* \
    && useradd --create-home --shell /bin/bash ${USERNAME} \
    && mkdir -p /nix \
    && chown "${USERNAME}:${USERNAME}" /nix


USER ${USERNAME}
ENV USER=${USERNAME}
ENV PATH="/home/${USERNAME}/.nix-profile/bin:${PATH}"

# Install single-user Nix
RUN curl -L https://nixos.org/nix/install \
    | sh -s -- --no-daemon

# Copy dotfiles and activate Home Manager
COPY --chown=${USERNAME}:${USERNAME} . /home/${USERNAME}/.dotfiles

WORKDIR /home/${USERNAME}/

RUN nix run home-manager/master -- switch \
    -b backup \
    --flake ~/.dotfiles#${USERNAME}

CMD ["/bin/bash", "--login"]
