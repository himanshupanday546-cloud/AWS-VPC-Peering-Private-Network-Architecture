#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <BASTION_PUBLIC_IP>"
  exit 1
fi

BASTION_IP="$1"
SSH_DIR="${HOME}/.ssh"
CONFIG="${SSH_DIR}/config"
KEY_PATH="${SSH_DIR}/ewb-lab"

mkdir -p "$SSH_DIR"
chmod 700 "$SSH_DIR"
touch "$CONFIG"
chmod 600 "$CONFIG"

if grep -q "Host ewb-bastion" "$CONFIG"; then
  echo "An ewb-bastion SSH block already exists in $CONFIG."
  echo "Review it manually; this script will not overwrite existing SSH configuration."
  exit 2
fi

cat >> "$CONFIG" <<EOF

# EWB VPC Peering student lab
Host ewb-bastion
    HostName ${BASTION_IP}
    User ec2-user
    IdentityFile ${KEY_PATH}
    IdentitiesOnly yes

Host ewb-app-a
    HostName 10.10.2.10
    User ec2-user
    IdentityFile ${KEY_PATH}
    IdentitiesOnly yes
    ProxyJump ewb-bastion

Host ewb-app-b
    HostName 10.20.1.10
    User ec2-user
    IdentityFile ${KEY_PATH}
    IdentitiesOnly yes
    ProxyJump ewb-bastion
EOF

echo "SSH aliases added to $CONFIG"
echo "Ensure your private key exists at $KEY_PATH and has permissions 400."
