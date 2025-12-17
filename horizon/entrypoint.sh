#!/bin/bash
set -e

cd /app

# 0. Fix Permissions (since volumes might be root-owned)
echo "🔒 Fixing permissions for cargo cache and target..."
sudo chown -R $(whoami):$(whoami) /usr/local/cargo || true
sudo chown -R $(whoami):$(whoami) /app/target || true

# 1. Install/Clone Horizon if missing
if [ ! -d "Horizon" ]; then
    echo "📦 Horizon directory not found, running install script..."
    if [ -f "scripts/install.sh" ]; then
        ./scripts/install.sh
    else
        echo "❌ scripts/install.sh not found!"
        exit 1
    fi
fi

# 2. Handle Config
# If mounted from servers/horizon/config.toml (at /app/config.toml)
# If mounted from servers/horizon/config.toml (at /app/config.toml OR /etc/dyingstar/config.toml)
if [ -f "/etc/dyingstar/config.toml" ]; then
    echo "📋 Found config at /etc/dyingstar/config.toml"
    cp /etc/dyingstar/config.toml Horizon/config.toml
    echo "✅ Config copied to Horizon/config.toml"
elif [ -f "config.toml" ]; then
    echo "📋 Found mounted config.toml at /app/config.toml"
    # Copy to Horizon directory where cargo run executes
    cp config.toml Horizon/config.toml
    echo "✅ Config copied to Horizon/config.toml"
fi

if [ -f "/etc/dyingstar/plugins.toml" ]; then
    echo "📋 Found plugins config at /etc/dyingstar/plugins.toml"
    cp /etc/dyingstar/plugins.toml Horizon/plugins.toml
    echo "✅ Logic copied plugins config to Horizon/plugins.toml"
elif [ -f "plugins_docker.toml" ]; then
    echo "📋 Found plugins_docker.toml"
    cp plugins_docker.toml Horizon/plugins.toml
    echo "✅ Logic copied plugins_docker.toml to Horizon/plugins.toml"
fi

# 3. Build Plugins (Dev Mode)
echo "🔨 Building workspace (Debug)..."
# Build all members (plugins + server deps)
cargo build

# 4. Deploy Plugins
echo "📂 Deploying plugins to /app/plugins..."
mkdir -p /app/plugins
# Copy built shared libraries to plugin directory
# Linux uses .so
find target/debug -maxdepth 1 -name "libplugin_*.so" -exec cp -v {} /app/plugins/ \; || true
find target/debug -maxdepth 1 -name "libds_*.so" -exec cp -v {} /app/plugins/ \; || true
find target/debug -maxdepth 1 -name "libdyingstar_*.so" -exec cp -v {} /app/plugins/ \; || true

# 5. Run Horizon
cd Horizon
echo "🚀 Starting Horizon Server..."
# Run the binary defined in Horizon's Cargo.toml
cargo run --bin horizon
