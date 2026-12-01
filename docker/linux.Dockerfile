# Rust 1.97.1 on Debian bookworm, pinned by digest (same base as OpenCarDev-Diag's rust.Dockerfile).
FROM rust:1.97.1-bookworm@sha256:0e2bcaef56d041a486784e54104a81aebe0da44bd03019bd70bc0401e42e4a97

# GTK and fontconfig headers for the iced GUI and the nfd file dialog, and ALSA for the link step.
RUN apt-get update && apt-get install -y --no-install-recommends \
    pkg-config \
    libfontconfig1-dev \
    libfreetype6-dev \
    libxkbcommon-dev \
    libgtk-3-dev \
    libasound2-dev \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /project
COPY . .
