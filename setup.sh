#!/usr/bin/env sh

function main() {
    AWS_REGION=${AWS_REGION:-${AWS_DEFAULT_REGION:-eu-central-1}}
    ACTIVATION_ID=${ACTIVATION_ID}
    ACTIVATION_CODE=${ACTIVATION_CODE}
    USER_ID=$(id -u)
    GROUP_ID=$(id -g)
    SSM_DATA_VOLUME=${SSM_DATA_VOLUME:-"./.ssm"}
    AWS_DATA_VOLUME=${AWS_DATA_VOLUME:-"./.aws"}

    echo "This script sets up the ssm agent in docker container"

    read -p "AWS Region (default: $AWS_REGION): " aws_region
    AWS_REGION=${aws_region:-$AWS_REGION}

    read -p "Activation ID: " activation_id
    ACTIVATION_ID=${activation_id:-$ACTIVATION_ID}

    read -p "Activation Code: " activation_code
    ACTIVATION_CODE=${activation_code:-$ACTIVATION_CODE}

    read -p "User ID (default: $USER_ID): " uid
    USER_ID=${uid:-$USER_ID}

    read -p "Group ID (default: $GROUP_ID): " gid
    GROUP_ID=${gid:-$GROUP_ID}

    read -p "SSM Data (default: $SSM_DATA_VOLUME): " ssm_data_volume
    SSM_DATA_VOLUME=${ssm_data_volume:-$SSM_DATA_VOLUME}

    read -p "AWS Data (default: $AWS_DATA_VOLUME): " aws_data_volume
    AWS_DATA_VOLUME=${aws_data_volume:-$AWS_DATA_VOLUME}

    cat << EOF > .env
AWS_REGION=${AWS_REGION}
SSM_ACTIVATION_ID=${ACTIVATION_ID}
SSM_ACTIVATION_CODE=${ACTIVATION_CODE}
USER_ID=${USER_ID}
GROUP_ID=${GROUP_ID}
SSM_DATA_VOLUME=${SSM_DATA_VOLUME}
AWS_DATA_VOLUME=${AWS_DATA_VOLUME}
EOF

    COMPOSE_FILE="docker-compose.yaml"
    curl https://raw.githubusercontent.com/pilzmanufaktur-wuestner/docker-ssm-agent/refs/heads/main/docker-compose.yaml -o $COMPOSE_FILE
    docker compose -f $COMPOSE_FILE up -d --remove-orphans
}

main
