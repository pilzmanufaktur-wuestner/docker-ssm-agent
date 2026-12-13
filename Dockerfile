FROM debian:bookworm

ARG TARGETARCH

RUN apt update && \
    apt install -y --no-install-recommends \
        ca-certificates \
        curl \
        unzip \
        gpg

# install docker
RUN install -m 0755 -d /etc/apt/keyrings && \
    curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc && \
    chmod a+r /etc/apt/keyrings/docker.asc

RUN tee /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/debian
Suites: $(. /etc/os-release && echo "$VERSION_CODENAME")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF

RUN apt update && \
    apt install -y --no-install-recommends \
        docker-ce-cli \
        docker-compose-plugin

# install ssm agent
RUN case "$TARGETARCH" in \
      amd64) SSM_ARCH=debian_amd64 ;; \
      arm64) SSM_ARCH=debian_arm64 ;; \
      *) echo "Unsupported architecture: $TARGETARCH" >&2; exit 1 ;; \
    esac \
    && curl -fsSL "https://s3.amazonaws.com/ec2-downloads-windows/SSMAgent/latest/${SSM_ARCH}/amazon-ssm-agent.deb" -o /tmp/amazon-ssm-agent.deb \
    && apt-get install -y /tmp/amazon-ssm-agent.deb \
    && rm -f /tmp/amazon-ssm-agent.deb

# install aws cli
RUN curl -fsSL https://awscli.amazonaws.com/v2/install.sh | bash -s -- --system

COPY entrypoint.sh /entrypoint.sh
ENTRYPOINT [ "/entrypoint.sh" ]
