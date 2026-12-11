# Inherit from a JupyterHub compatible Docker image
# Tag for readability, digest for reproducibility; update both together
FROM quay.io/jupyter/base-notebook:2026-12-07@sha256:c7aa1ec2d1bef2f04bbd421a2e0430aeda5ba53763a4a63e9cd225ea94e37a9f

# Add conda packages from the lockfile, which records the exact build and
# SHA-256 of every package. environment.yml lists what we ask for; run
# scripts/lock.sh after editing it to regenerate the lockfile.
# conda rather than mamba: mamba leaves the old record behind when the lockfile
# replaces a package that the base image already has.
COPY conda-linux-64.lock /tmp/conda-linux-64.lock
RUN conda install --yes --quiet --prefix ${CONDA_DIR} --file /tmp/conda-linux-64.lock && \
    mamba clean --all -f -y

COPY apt.txt /tmp/apt.txt

USER root

RUN apt-get update && \
    xargs -a /tmp/apt.txt apt-get install -y --no-install-recommends && \
    apt-get autoremove -y && \
    apt-get autoclean && \
    rm -rf /var/lib/apt/lists/* && \
    rm /tmp/apt.txt

# AWS CLI v2 from the official installer, pinned to a version and checksum.
# To update: change both values. Get the checksum with
#   curl -sSf https://awscli.amazonaws.com/awscli-exe-linux-x86_64-<version>.zip | sha256sum
ARG AWSCLI_VERSION=2.43.7
ARG AWSCLI_SHA256=392c068dbe744158b8d78b799d45ce2cab314718a59c52ca87f1a023351260c7
RUN curl -sSf "https://awscli.amazonaws.com/awscli-exe-linux-x86_64-${AWSCLI_VERSION}.zip" -o /tmp/awscliv2.zip && \
    echo "${AWSCLI_SHA256}  /tmp/awscliv2.zip" | sha256sum -c - && \
    unzip -q /tmp/awscliv2.zip -d /tmp && \
    /tmp/aws/install && \
    rm -rf /tmp/awscliv2.zip /tmp/aws

USER ${NB_UID}
