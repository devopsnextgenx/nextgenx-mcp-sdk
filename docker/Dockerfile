FROM ubuntu:25.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        build-essential \
        ca-certificates \
        clang \
        cmake \
        curl \
        doxygen=1.9.8+ds-2.1build1 \
        graphviz=2.42.4-3 \
        git \
        jq \
        libclang-rt-dev \
        libssl-dev \
        nodejs \
        npm \
        openssl \
        python3 \
        python3-venv \
    && rm -rf /var/lib/apt/lists/*

RUN python3 -m venv /opt/docs-venv \
    && /opt/docs-venv/bin/python -m pip install --no-cache-dir \
        mkdocs==1.6.1 \
        mkdocs-material==9.6.14 \
        pymdown-extensions==10.15

ENV PATH="/opt/docs-venv/bin:${PATH}"

WORKDIR /workspace

CMD ["bash"]
