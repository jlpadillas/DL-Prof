#!/bin/bash

CC=$(which python3)

# Define the directories/path to the files
MNIST_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUT_DIR="${MNIST_DIR}/../out"
# Creates the output folder
mkdir -p "${OUT_DIR}"

# CPUs to use (all by default). The thesis used CPUS=2-31
CPUS="${CPUS:-0-$(($(nproc) - 1))}"

# Set the program to execute
PROGRAM="${MNIST_DIR}/mnist_main_Ex1_Ex2.py"

# File where stdout and stderr content will be stored
STDERR_FILE="${OUT_DIR}/matmul.stderr"
TIME_FILE="${OUT_DIR}/time.txt"
OUTPUT_FILE="${OUT_DIR}/execution.csv"

# Now, we can define the params to pass to the program
MODEL_DIR="${OUT_DIR}/model_dir"
DATA_DIR="${OUT_DIR}/data_dir"

# TensorFlow inter/intra op threads (0: let TensorFlow decide)
INTER="${INTER:-0}"
INTRA="${INTRA:-0}"

# And set the number of executions to perform
NUM_EXECUTIONS=10

for (( i = 0; i < NUM_EXECUTIONS; i++ )); do

    printf '\nStarting measure of iter:\t%s\n' "$i"

    { time \
        eval taskset -c "${CPUS}" "${CC}" "${PROGRAM}" "${INTER}" "${INTRA}" "${OUTPUT_FILE}" \
        --model_dir="$MODEL_DIR" --data_dir="$DATA_DIR" --train_epochs=5 --distribution_strategy=one_device \
        2>> "${STDERR_FILE}" ; } 2>> "${TIME_FILE}"
done
