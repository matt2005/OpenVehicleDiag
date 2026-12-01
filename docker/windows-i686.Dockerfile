# 32-bit Windows target for J2534 driver loading. Same pinned Rust base as linux.Dockerfile,
# plus the MinGW i686 toolchain that the i686-pc-windows-gnu target links with. Versions match
# the packages Debian bookworm offers, as OpenCarDev-Diag's windows-i686.Dockerfile does.
FROM rust:1.97.1-bookworm@sha256:0e2bcaef56d041a486784e54104a81aebe0da44bd03019bd70bc0401e42e4a97

RUN apt-get update && apt-get install -y --no-install-recommends \
    gcc-mingw-w64-i686=12.2.0-14+25.2 \
    g++-mingw-w64-i686=12.2.0-14+25.2 \
    binutils-mingw-w64-i686=2.40-2+10.4 \
    && rm -rf /var/lib/apt/lists/*

RUN rustup target add i686-pc-windows-gnu

# The nfd crate includes <ShObjIdl.h> with the MSVC capitalisation. MinGW ships the header as
# shobjidl.h, and the Linux filesystem is case sensitive, so add an alias for the included name.
RUN ln -s shobjidl.h /usr/i686-w64-mingw32/include/ShObjIdl.h

# Rustc links the gnu target with `cc` unless told otherwise, and the host cc cannot produce a PE file.
# The linker wrapper also makes the C++ runtime static (see tools/docker/i686-link.sh).
ENV CARGO_TARGET_I686_PC_WINDOWS_GNU_LINKER=/project/tools/docker/i686-link.sh

# Link the MinGW unwinder into the exe. Loading libgcc_s_dw2-1.dll beside it puts a second copy of
# the unwinder in the process next to the J2534 driver's own static copy, and a driver exception
# unwound through the two aborts the process (see build-app.sh).
ENV CARGO_TARGET_I686_PC_WINDOWS_GNU_RUSTFLAGS="-C link-arg=-static-libgcc -C link-arg=-static-libstdc++"

WORKDIR /project
COPY . .
RUN chmod +x tools/docker/i686-link.sh
