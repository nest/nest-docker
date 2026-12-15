FROM ubuntu:24.04
LABEL maintainer="s.graber@fz-juelich.de"

ARG NEST_VERSION=v3.11_rc5
ARG NEST_SERVER_VERSION=3.0.0rc1
ARG SRC_PATH=/tmp
# All Python packages are pinned via constraints.txt (regenerate with update-constraints.sh)
ARG PIP_CONSTRAINTS=/opt/constraints.txt

ENV TERM=xterm
ENV TZ=Europe/Berlin 
ENV DEBIAN_FRONTEND=noninteractive 
ENV OMPI_ALLOW_RUN_AS_ROOT=1 
ENV OMPI_ALLOW_RUN_AS_ROOT_CONFIRM=1 
ENV PATH=/${HOME}/.local/bin:${PATH}

# Install all dependencies and clean up
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        ca-certificates locales tzdata \
        python3 python3-venv python3-pip python3-dev \
        git cmake ccache make gcc g++ \
        libgsl-dev libboost-dev libltdl-dev \
        libopenmpi-dev pkg-config wget nano \
        libhdf5-dev swig pandoc graphviz \
        libtool \
    && rm -rf /var/lib/apt/lists/*

WORKDIR ${SRC_PATH}

# Clone only the required branch and minimal history for speed
RUN git clone --branch ${NEST_VERSION} --depth 1 https://github.com/nest/nest-simulator.git

# Install MUSIC (Dwith-music="$HOME/.cache/music.install" \)
# RUN chmod +x ${SRC_PATH}/nest-simulator/build_support/install_music.sh && \
#    ${SRC_PATH}/nest-simulator/build_support/install_music.sh

COPY constraints.txt ${PIP_CONSTRAINTS}

# Set up Python virtual environment and install Python dependencies
RUN python3 -m venv /${HOME}/.env && \
    . /${HOME}/.env/bin/activate && \
    echo "source /${HOME}/.env/bin/activate" >> /${HOME}/.bashrc && \
    cd nest-simulator && \
    pip install --no-cache-dir -c ${PIP_CONSTRAINTS} -r requirements.txt


# Build and install NEST
RUN . /${HOME}/.env/bin/activate && \
    mkdir ${SRC_PATH}/nest-build && cd ${SRC_PATH}/nest-build && \
    cmake -Dwith-optimize="-O2" \
          -Dwith-warning=ON \
          -Dwith-userdoc=ON \
          -Dwith-boost=ON \
          -Dwith-ltdl=ON \
          -Dwith-gsl=ON \
          -DPython_EXECUTABLE=/${HOME}/.env/bin/python3 \
          -Dwith-mpi=OFF \
          -Dwith-openmp=ON \
          -Dwith-sionlib=OFF \
          -Dwith-music=OFF \
          -Dwith-hdf5=OFF \
          ${SRC_PATH}/nest-simulator && \
    make -j"$(nproc)" && \
    make install && \
    cd ${HOME} && rm -rf ${SRC_PATH}/nest-build ${SRC_PATH}/nest-simulator

# Install additional Python tools in the venv (versions come from constraints.txt)
RUN . /${HOME}/.env/bin/activate && \
    pip install --no-cache-dir -c ${PIP_CONSTRAINTS} nestml nest-desktop pandas jupyterlab notebook && \
    # NEST 3.11 no longer ships nest-server; install it from PyPI. --no-deps keeps pip
    # from pulling the nest-simulator wheel over the NEST built above.
    pip install --no-cache-dir --no-deps nest-server==${NEST_SERVER_VERSION} && \
    pip install --no-cache-dir -c ${PIP_CONSTRAINTS} click flask flask-cors gunicorn restrictedpython && \
    find /${HOME}/.cache -type f -delete

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

COPY test-nest.sh /opt/test-nest.sh
RUN chmod +x /opt/test-nest.sh

EXPOSE 8080 52425 52426 54286
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
