#!/bin/bash

# Path to your local Lighthouse repository
LIGHTHOUSE_REPO="/Users/yanniquendingwan/Ethereum/lighthouse"

# Hardcoded JWT secret file path
JWT_SECRET_FILE="/Users/yanniquendingwan/Ethereum/secrets/jwt.hex"

DATADIR="/Users/yanniquendingwan/Ethereum/data/lighthouse"

# Function to pull latest changes and build Lighthouse
update_and_build() {
  echo "Navigating to Lighthouse repository..."
  cd "$LIGHTHOUSE_REPO" || { echo "Failed to navigate to $LIGHTHOUSE_REPO"; exit 1; }

  echo "Pulling latest changes from stable branch..."
  git checkout stable
  git pull origin stable || { echo "Git pull failed"; exit 1; }

  echo "Building Lighthouse..."
  make || { echo "Lighthouse build failed"; exit 1; }
}

# Function to get checkpoint URL based on the network
# https://eth-clients.github.io/checkpoint-sync-endpoints/
get_checkpoint_url() {
  case "$1" in
    mainnet)
      echo "https://mainnet.checkpoint.sigp.io"
      ;;
    holesky)
      echo "https://holesky.checkpoint.sigp.io"
      ;;
    sepolia)
      echo "https://beaconstate-sepolia.chainsafe.io"
      ;;
    chiado)
      echo "https://rpc.chiadochain.net"
      ;;
    gnosis)
      echo "https://rpc.gnosischain.com"
      ;;
    *)
      echo ""
      ;;
  esac
}

# Start Lighthouse
start_lighthouse() {
  NETWORK=$1

  # List of supported networks
  SUPPORTED_NETWORKS=("mainnet" "holesky" "sepolia" "chiado" "gnosis")

  if [[ ! " ${SUPPORTED_NETWORKS[@]} " =~ " ${NETWORK} " ]]; then
    echo "Error: Invalid network. Supported networks are: ${SUPPORTED_NETWORKS[*]}"
    exit 1
  fi

  if [ ! -f "$JWT_SECRET_FILE" ]; then
    echo "JWT secret file $JWT_SECRET_FILE does not exist."
    exit 1
  fi

  CHECKPOINT_URL=$(get_checkpoint_url "$NETWORK")

  echo "Starting Lighthouse Beacon Node with network: $NETWORK"
  lighthouse bn \
    --network "$NETWORK" \
    --datadir "$DATADIR/$NETWORK" \
    --execution-endpoint http://localhost:8551 \
    --execution-jwt "$JWT_SECRET_FILE" \
    --checkpoint-sync-url "$CHECKPOINT_URL" \
    --disable-deposit-contract-sync
}

# Main script execution
if [ $# -ne 1 ]; then
  echo "Usage: $0 [mainnet|holesky|sepolia|chiado|gnosis]"
  echo "Error: Network must be provided."
  exit 1
fi

#update_and_build
start_lighthouse "$1"