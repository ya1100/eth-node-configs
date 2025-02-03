#!/bin/bash

# Path to your local Geth repository
GETH_REPO="/Users/yanniquendingwan/Ethereum/go-ethereum"
CONFIG_PATH="/Users/yanniquendingwan/Ethereum/eth-node-configs/geth"

# Function to pull latest changes and build Geth
update_and_build() {
  echo "Navigating to Geth repository..."
  cd "$GETH_REPO" || { echo "Failed to navigate to $GETH_REPO"; exit 1; }

  echo "Pulling latest changes from master..."
  git checkout master
  git pull origin master || { echo "Git pull failed"; exit 1; }

  echo "Building Geth..."
  make geth || { echo "Geth build failed"; exit 1; }
}

# Start Geth
start_geth() {
  NETWORK=$1
  CONFIG_FILE="$CONFIG_PATH/$2"

  if [[ "$NETWORK" != "mainnet" && "$NETWORK" != "sepolia" ]]; then
    echo "Error: Invalid network. Use 'mainnet' or 'sepolia'."
    exit 1
  fi

  if [ ! -f "$CONFIG_FILE" ]; then
    echo "Config file $CONFIG_FILE does not exist."
    exit 1
  fi

  echo "Starting Geth with network: $NETWORK and config file: $CONFIG_FILE"
  build/bin/geth --$NETWORK \
    --verbosity 3 \
    --authrpc.addr localhost \
    --authrpc.port 8551 \
    --authrpc.vhosts localhost \
    --authrpc.jwtsecret /Users/yanniquendingwan/Ethereum/secrets/jwt.hex \
    --config "$CONFIG_FILE"
    # --config "$CONFIG_FILE" > $CONFIG_PATH/log_geth.log 2>&1
}

# Main script execution
if [ $# -ne 2 ]; then
  echo "Usage: $0 [mainnet|sepolia] [config-file]"
  echo "Error: Both network and config file must be provided."
  exit 1
fi

update_and_build
start_geth $1 $2
