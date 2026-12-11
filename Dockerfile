# Inherit from a JupyterHub compatible Docker image
# Tag for readability, digest for reproducibility; update both together
FROM quay.io/jupyter/base-notebook:2026-12-07@sha256:c7aa1ec2d1bef2f04bbd421a2e0430aeda5ba53763a4a63e9cd225ea94e37a9f

# Add conda packages
COPY environment.yml /tmp/environment.yml
RUN mamba env update --prefix ${CONDA_DIR} --file /tmp/environment.yml && \
    mamba clean --all -f -y

COPY apt.txt /tmp/apt.txt

USER root

RUN apt-get update && \
    xargs -a /tmp/apt.txt apt-get install -y --no-install-recommends && \
    apt-get autoremove -y && \
    apt-get autoclean && \
    rm -rf /var/lib/apt/lists/* && \
    rm /tmp/apt.txt

RUN curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip" && \
    unzip -q awscliv2.zip && \
    ./aws/install && \
    rm -rf awscliv2.zip aws

USER ${NB_UID}
