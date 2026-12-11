# Minimal docker image

This repository contains a curated Docker container for using uv on a Jupyter Hub. It is based on the [jupyter/base-notebook](https://jupyter-docker-stacks.readthedocs.io/en/latest/using/selecting.html#jupyter-base-notebook) image for maximum flexibility.

## Changing packages

`environment.yml` lists the conda packages we ask for. The image is built from `conda-linux-64.lock`, which pins the exact version, build and SHA-256 of every package so that each build installs the same thing. After editing `environment.yml`, or to pick up newer versions, regenerate the lockfile and commit both files:

```bash
./scripts/lock.sh
```

The script needs docker or podman. It solves `environment.yml` on top of the base image named in the `Dockerfile`, so rerun it after changing the base image too.
