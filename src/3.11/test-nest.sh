#!/bin/bash

# run mpiexec as root
export OMPI_ALLOW_RUN_AS_ROOT=1
export OMPI_ALLOW_RUN_AS_ROOT_CONFIRM=1

# Since NEST 3.11, NEST is installed into the active Python virtual environment
source /${HOME}/.env/bin/activate
# realpath turns "//root" (from "/${HOME}") into "/root"; pytest fails on the double slash
NEST_PREFIX="$(realpath "$(python3 -c 'import sys; print(sys.prefix)')")"

# install what is needed
pip3 install -c /opt/constraints.txt pytest-xdist pytest-timeout junitparser

export HDF5_DISABLE_VERSION_CHECK=1

cd "${NEST_PREFIX}/share/nest/testsuite/"
bash do_tests.sh --prefix="${NEST_PREFIX}" --with-python="${NEST_PREFIX}/bin/python3"
