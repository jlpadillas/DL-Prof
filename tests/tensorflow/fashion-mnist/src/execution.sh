#!/bin/bash

CC=$(which python3)
SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Creates the output folder
OUT_DIR="${SRC_DIR}/../out"
mkdir -p "${OUT_DIR}"

# CPUs to use (all by default). The thesis used CPUS=2-31
CPUS="${CPUS:-0-$(($(nproc) - 1))}"

# File where stdout and stderr content will be stored
output_file="${OUT_DIR}/execution.txt"

# program="mnist_papi.py"
# program="mnist_train_callback.py"
# program="mnist_each_epoch.py"
# program="mnist_each_batch.py"
# declare -a programs=( "mnist_papi.py" "mnist_train_callback.py" "mnist_each_epoch.py" "mnist_each_batch.py")
declare -a programs=( "mnist_train_callback.py" )

declare -a inter_list=( 0 1 )
declare -a intra_list=( 0 1 2 16 32 )

num_executions=3

for prog in "${programs[@]}"; do
    for inter in "${inter_list[@]}"; do
        for intra in "${intra_list[@]}"; do
            for (( i = 0; i < num_executions; i++ )); do
                time eval taskset -c "${CPUS}" "$CC" "${SRC_DIR}/${prog}" "${inter}" "${intra}" \
                    "${OUT_DIR}/taskset-${CPUS}_inter-${inter}_intra-${intra}.csv" &>> "${output_file}"
            done
        done
    done
done
