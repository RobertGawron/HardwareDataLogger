# ==============================================================
# Base
# ==============================================================
FROM ubuntu:26.10 AS base
ENV DEBIAN_FRONTEND=noninteractive
WORKDIR /workspace

# ==============================================================
# STAGE 1: System dependencies + GCC 16.2 + LLVM + Arm Toolchain
# ==============================================================
FROM base AS system-deps

RUN apt-get update && apt-get install -y --no-install-recommends \
    software-properties-common \
    && add-apt-repository -y universe \
    && apt-get update && apt-get install -y --no-install-recommends \
    gcc-16 \
    g++-16 \
    build-essential \
    cmake \
    git \
    curl \
    wget \
    xz-utils \
    ca-certificates \
    unzip \
    gnupg \
    lsb-release \
    libgmp10 \
    libmpfr6 \
    libmpc3 \
    ninja-build \
    gdb \
    gdb-multiarch \
    openocd \
    stlink-tools \
    usbutils \
    python3 \
    python3-pip \
    python3-venv \
    graphviz \
    doxygen \
    libgtest-dev \
    libgmock-dev \
    cppcheck \
    gcovr \
    lcov \
    tree \
    vim \
    dos2unix \
    just \
    && rm -rf /var/lib/apt/lists/*

RUN update-alternatives --install /usr/bin/gcc gcc /usr/bin/gcc-16 160 \
    --slave /usr/bin/g++ g++ /usr/bin/g++-16 \
    --slave /usr/bin/gcov gcov /usr/bin/gcov-16 \
    --slave /usr/bin/gcc-ar gcc-ar /usr/bin/gcc-ar-16 \
    --slave /usr/bin/gcc-ranlib gcc-ranlib /usr/bin/gcc-ranlib-16

# LLVM/Clang
#RUN wget -q https://apt.llvm.org/llvm.sh && \
#    chmod +x llvm.sh && \
#    ./llvm.sh 24 && \
#    rm -f llvm.sh && \
#    rm -rf /var/lib/apt/lists/*

# Arm GNU Toolchain (from GitLab package registry; verify exact release tag)
ARG ARM_TOOLCHAIN_VERSION=16.2.rel1
ARG ARM_TOOLCHAIN_PKG=arm-gnu-toolchain-${ARM_TOOLCHAIN_VERSION}-x86_64-arm-none-eabi.tar.xz
ARG ARM_TOOLCHAIN_URL=https://gitlab.arm.com/api/v4/projects/tooling%2Fgnu-toolchains-for-arm/packages/generic/gnu-toolchain/${ARM_TOOLCHAIN_VERSION}/${ARM_TOOLCHAIN_PKG}

RUN wget -q "${ARM_TOOLCHAIN_URL}" && \
    tar -xJf "${ARM_TOOLCHAIN_PKG}" -C /opt/ && \
    rm -f "${ARM_TOOLCHAIN_PKG}" && \
    ln -s "/opt/arm-gnu-toolchain-${ARM_TOOLCHAIN_VERSION}-x86_64-arm-none-eabi" /opt/arm-toolchain

ENV PATH="/opt/arm-toolchain/bin:${PATH}"

# Node.js 20 + TypeScript
RUN curl -fsSL https://deb.nodesource.com/setup_20.x | bash - && \
    apt-get install -y --no-install-recommends nodejs && \
    npm install -g typescript && \
    rm -rf /var/lib/apt/lists/*

# ==============================================================
# STAGE 2: Python environment
# ==============================================================
FROM system-deps AS python-env

RUN python3 -m venv /opt/venv
ENV PATH="/opt/venv/bin:${PATH}"

RUN pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir \
        cpplint \
        gprof2dot \
        coverxygen \
        pytest \
        pytest-html \
        codechecker \
        fastapi==0.109.0 \
        uvicorn[standard]==0.27.0 \
        websockets==12.0 \
        pydantic \
        python-multipart==0.0.6 \
        python-dotenv \
        aiofiles \
        black ruff mypy radon bandit pip-audit safety cyclonedx-bom

# ==============================================================
# STAGE 3: Rust & ESP
# ==============================================================
FROM python-env AS esp-toolchain

RUN curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs \
    | sh -s -- --default-toolchain stable -y --profile minimal

ENV PATH="/root/.cargo/bin:${PATH}"

ARG ESP_BOARD=all
RUN curl -L "https://github.com/esp-rs/espup/releases/latest/download/espup-x86_64-unknown-linux-gnu" \
    -o "/root/.cargo/bin/espup" && \
    chmod u+x "/root/.cargo/bin/espup" && \
    espup install --targets "${ESP_BOARD}" --export-file /root/export-esp.sh && \
    rustup default esp && \
    cargo install espflash

# ==============================================================
# FINAL STAGE
# ==============================================================
FROM esp-toolchain AS final

RUN mkdir -p /workspace/build

ARG CMAKE_VERSION=4.4.0
RUN wget -q "https://github.com/Kitware/CMake/releases/download/v${CMAKE_VERSION}/cmake-${CMAKE_VERSION}-linux-x86_64.sh" && \
    chmod +x "cmake-${CMAKE_VERSION}-linux-x86_64.sh" && \
    "./cmake-${CMAKE_VERSION}-linux-x86_64.sh" --skip-license --prefix=/usr/local && \
    rm -f "cmake-${CMAKE_VERSION}-linux-x86_64.sh"

WORKDIR /workspace/build
CMD ["bash"]