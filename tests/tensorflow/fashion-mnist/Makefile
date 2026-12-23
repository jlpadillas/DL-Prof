# --------------------------------------------------------------------------- #

# @author: 
.PHONY = all setup
.DEFAULT_GOAL = compile
# --------------------------------------------------------------------------- #

# Directory where binaries are saved
BIN_DIR = bin
# Directory where configuration files are saved
CFG_DIR = conf
# Directory where libraries are saved
LIB_DIR = lib
# Directory where result files are saved
OUT_DIR = out
# Directory where scripts are saved
SRC_DIR = src
# Compiler to use
CC = python3
# CPUs to use (all by default). The thesis used CPUS=2-31 and CPU=2
CPUS ?= $(shell echo 0-$$(($$(nproc) - 1)))
CPU ?= 0
# Events to measure with perf
EVENTS = $(shell perf list | grep fp_ | mawk '{print}' ORS=',' | sed 's/ //g')cycles,instructions
# --------------------------------------------------------------------------- #

# Absolute path to the parent of this Makefile (/[path_before_TFG]/TFG/test/C)
MAKEFILE_PATH := $(dir $(abspath $(lastword $(MAKEFILE_LIST))))
# Absolute path to my_papi library (/[path_before_TFG]/TFG/my_papi)
MP_PATH = $(realpath ${MAKEFILE_PATH}/../../../my_papi)
# --------------------------------------------------------------------------- #

all: setup compile

setup:
	mkdir -p ${OUT_DIR}

compile:
# Compile my_papi library
	make -C ${MP_PATH} compile
# --------------------------------------------------------------------------- #

run: run_with_papi run_callbacks_batch run_callbacks_epoch
# Executing the three measures

run_original:
	taskset -c ${CPUS} ${CC} ${SRC_DIR}/mnist.py
# taskset -c ${CPU} ${CC} ${SRC_DIR}/mnist.py

run_with_papi:
# Executing the program with my_papi library for Python
	taskset -c ${CPUS} ${CC} ${SRC_DIR}/mnist_papi.py
# taskset -c ${CPU} ${CC} ${SRC_DIR}/mnist_papi.py

run_callbacks_epoch:
# Executing the program with callbacks from my_papi library for Python
	taskset -c ${CPUS} ${CC} ${SRC_DIR}/mnist_each_epoch.py
# taskset -c ${CPU} ${CC} ${SRC_DIR}/mnist_each_epoch.py

run_callbacks_batch:
# Executing the program with callbacks from my_papi library for Python
	taskset -c ${CPUS} ${CC} ${SRC_DIR}/mnist_each_batch.py
# taskset -c ${CPU} ${CC} ${SRC_DIR}/mnist_each_epoch.py

run_with_perf:
# Executing the program and measures with perf
	taskset -c ${CPUS} perf stat -e ${EVENTS} ${CC} ${SRC_DIR}/mnist.py
# taskset -c ${CPU} perf stat -e ${EVENTS} ${CC} ${SRC_DIR}/mnist.py
# --------------------------------------------------------------------------- #

# ! Permissions are needed to execute the perf/PAPI commands w/o sudo
permissions_disabled:
# Not allow perf measure and enable NMI
	sudo sysctl -w kernel.perf_event_paranoid=4 > /dev/null
	sudo sysctl -w kernel.nmi_watchdog=1 > /dev/null

permissions_enabled:
# Disable NMI and allow perf measure
	sudo sysctl -w kernel.nmi_watchdog=0 > /dev/null
	sudo sysctl -w kernel.perf_event_paranoid=0 > /dev/null
# --------------------------------------------------------------------------- #
