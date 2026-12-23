# DL-Prof

**Measure what the CPU is really doing while your deep-learning code runs.**

DL-Prof reads hardware performance counters (cycles, instructions, cache misses, floating-point operations...) around any region of C or Python code. It is a small C library built on top of [PAPI](https://icl.utk.edu/papi/), with a Python wrapper and ready-made Keras callbacks to profile TensorFlow training by phase, epoch or batch.

I wrote it for my Bachelor's thesis in Computer Engineering at the University of Cantabria (2021): *Deep learning on general-purpose hardware: a performance analysis based on hardware counters*. The original project proposal, in Spanish, is in [README.es.md](README.es.md).

## Features

- **Per-CPU, system-wide counting.** One PAPI event set is attached to each logical CPU you choose, so the work of every thread on those CPUs is counted, including TensorFlow's thread pools.
- **Same API in C and Python.** The Python class calls the shared library through `ctypes`.
- **Keras callbacks.** Profile a whole `fit()`, every epoch, a single epoch or every batch without touching the model.
- **Events defined in text files**, one per line. Presets are in [`my_papi/conf`](my_papi/conf), including one for Top-Down analysis.
- **Two outputs:** a table on screen or a `:`-separated file.

## How it works

```
Keras callbacks  ->  MyPapi (Python, ctypes)  ->  libmy_papi.so (C)  ->  PAPI  ->  CPU counters
```

## Requirements

- Linux on a machine that exposes its hardware counters. Many virtual machines and containers do not.
- GCC, Make and PAPI. On Ubuntu: `sudo apt install build-essential libpapi-dev`
- Python 3. TensorFlow and pandas are only needed for the Keras callbacks.

Counting on whole CPUs needs extra permissions. This setting lasts until the next reboot:

```bash
sudo sysctl -w kernel.perf_event_paranoid=0
sudo sysctl -w kernel.nmi_watchdog=0   # frees one counter
```

[`Installation.sh`](Installation.sh) is the script used for the thesis in 2021. It upgrades system packages and builds PAPI from source, so read it before running it.

## Build

```bash
git clone https://github.com/jlpadillas/DL-Prof.git
cd DL-Prof/my_papi
make all        # creates lib/libmy_papi.so
```

## Usage

### Python

Run from the root of the repository:

```python
import sys
sys.path.insert(0, "my_papi/src")
from MyPapi_clean import MyPapi     # no TensorFlow needed

mp = MyPapi("my_papi/lib/libmy_papi.so")
mp.prepare_measure("events.cfg", cpus=[0, 1])   # omit cpus to use them all

mp.start_measure()
# ... code to measure ...
mp.stop_measure()

mp.print_measure()                  # table on screen
mp.print_measure("results.csv")     # append to a file
mp.finalize_measure()
```

`events.cfg` holds one event name per line, for example:

```
cycles
instructions
```

Event names depend on the processor. List yours with `papi_avail` and `papi_native_avail`.

### Keras

```python
from MyPapi import MeasureOnEachEpoch

callback = MeasureOnEachEpoch(
    lib_path="my_papi/lib/libmy_papi.so",
    events_file="events.cfg",
    output_file="epochs.csv",
)
model.fit(x, y, epochs=5, callbacks=[callback])
callback.finalize_measure()
```

| Callback | Measures |
| --- | --- |
| `MeasureOnTrainPhase` | The whole training phase |
| `MeasureOnEachEpoch` | Every epoch |
| `MeasureOnDeterminedEpoch` | Only the third epoch (index 2) |
| `MeasureOnEachBatch` | Every training batch |
| `MeasureEpochAndBatch` | Experimental: epochs, plus the batches of the first one |

### Output file

One line per CPU and event, in the form `cpu:value::event`.

## Repository layout

| Path | Contents |
| --- | --- |
| `my_papi/src` | C library, Python wrapper and Keras callbacks |
| `my_papi/conf` | Event lists |
| `tests/mat-mul` | Matrix multiplication in C and Python, used to check the counters against `perf` |
| `tests/tensorflow` | MNIST, Fashion-MNIST and CIFAR-100 experiments |

## Choosing the CPUs

The callbacks and the test programs measure the CPUs the process is allowed to run on, so `taskset` controls both. The Makefiles and scripts use every CPU by default. To repeat the setup of the thesis, a 32-thread server with two CPUs left free:

```bash
make -C tests/mat-mul/C compile
make -C tests/mat-mul/C run CPUS=2-31 CPU=2
```

## Checking the counters

On processors without AVX-512, or with fewer free counters, use the short event list. The path is relative to `tests/mat-mul/C`:

```bash
make -C tests/mat-mul/C compile
make -C tests/mat-mul/C run CPUS=0 EVENTS_FILE=../../../my_papi/conf/events_matmul_laptop.cfg
```

Multiplying two 1024x1024 matrices takes 2 x 1024^3 = 2,147,483,648 floating-point operations, so `scalar_double` should be very close to that number. An Intel Core i7-8750H gives exactly that value on a single CPU.

## Known limitations

- The event presets were chosen for the Intel server of the thesis. Other processors may need different names, or fewer events at once.
- The library handles up to 64 CPUs and 10 events.
- Any PAPI error ends the program.
- The MNIST scripts were written for the TensorFlow 2 and Model Garden versions of 2021 and may need changes with current ones.

## Credits

Author: Juan Luis Padilla Salomé. Credits: University of Cantabria, Pablo Abad and Pablo Prieto.

## License

DL-Prof is released under the [GNU General Public License v3.0](LICENSE).

The scripts in `tests/tensorflow/mnist` are adapted from the [TensorFlow Model Garden](https://github.com/tensorflow/models) and keep their Apache 2.0 notice.
