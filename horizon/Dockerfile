FROM rust:1.89.0-bookworm

ARG USERNAME=rust
ARG USER_UID=1000
ARG USER_GID=$USER_UID

# Create the user and install dependencies
RUN groupadd --gid $USER_GID $USERNAME \
    && useradd --uid $USER_UID --gid $USER_GID -m $USERNAME \
    && apt-get update \
    && apt-get install -y sudo git protobuf-compiler libprotobuf-dev \
    && echo $USERNAME ALL=\(root\) NOPASSWD:ALL > /etc/sudoers.d/$USERNAME \
    && chmod 0440 /etc/sudoers.d/$USERNAME \
    && rm -rf /var/lib/apt/lists/*

# Install FB-CLI tool
RUN cargo install --git https://github.com/Far-Beyond-Dev/FB-CLI

WORKDIR /app

# Switch to non-root user
USER $USERNAME

# Copy entrypoint script
# Entrypoint script is mounted via docker-compose.local.yml
# COPY --chown=$USERNAME:$USERNAME .docker/entrypoint.sh /usr/local/bin/entrypoint.sh
# RUN sudo chmod +x /usr/local/bin/entrypoint.sh

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]

