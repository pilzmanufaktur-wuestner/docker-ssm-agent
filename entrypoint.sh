#!/bin/sh
set -eu

if [ ! -f /var/lib/amazon/ssm/registration ]; then
  : "${SSM_ACTIVATION_ID:?Set SSM_ACTIVATION_ID}"
  : "${SSM_ACTIVATION_CODE:?Set SSM_ACTIVATION_CODE}"
  : "${AWS_REGION:?Set AWS_REGION}"

  amazon-ssm-agent -register \
    -code "$SSM_ACTIVATION_CODE" \
    -id "$SSM_ACTIVATION_ID" \
    -region "$AWS_REGION"
fi

exec amazon-ssm-agent
