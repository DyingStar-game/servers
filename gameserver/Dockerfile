FROM ubuntu:22.04

ARG GODOT_VERSION="4.5.1-stable"
ARG USERNAME=godot
ARG USER_UID=1000
ARG USER_GID=$USER_UID

ENV DEBIAN_FRONTEND=noninteractive

# Install dependencies and create user
RUN apt-get update && apt-get install -y \
    wget \
    unzip \
    dotnet-sdk-8.0 \
    ca-certificates \
    libfontconfig1 \
    && groupadd --gid $USER_GID $USERNAME \
    && useradd --uid $USER_UID --gid $USER_GID -m $USERNAME \
    && rm -rf /var/lib/apt/lists/*

# Install Godot (Mono version)
RUN wget -q https://github.com/godotengine/godot/releases/download/${GODOT_VERSION}/Godot_v${GODOT_VERSION}_mono_linux_x86_64.zip \
    && unzip Godot_v${GODOT_VERSION}_mono_linux_x86_64.zip \
    && mv Godot_v${GODOT_VERSION}_mono_linux_x86_64/Godot_v${GODOT_VERSION}_mono_linux.x86_64 /usr/local/bin/godot \
    && mv Godot_v${GODOT_VERSION}_mono_linux_x86_64/GodotSharp /usr/local/bin/GodotSharp \
    && chmod +x /usr/local/bin/godot \
    && rm Godot_v${GODOT_VERSION}_mono_linux_x86_64.zip \
    && rm -rf Godot_v${GODOT_VERSION}_mono_linux_x86_64

WORKDIR /app
RUN chown $USERNAME:$USERNAME /app

USER $USERNAME

# Expose game server port
EXPOSE 8980

# Default command: run the project in headless server mode
CMD ["godot", "--headless", "--path", ".", "--server"]
