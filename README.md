<img src="docs/logo.svg" width="96" alt="">

# brainz

**English** | [Español](README.es.md)

Hardware, cores, memory, GPU, NPU and tasks in one view, written in
[Blood](https://blood-lang.org). Linux and Windows 10/11.

Web page and demo: <https://ajroas.github.io/brainz/>. Installers and plain
binaries for x86-64 are in [Releases](https://github.com/AjRoAs/brainz/releases/latest):

| System | Download | Install |
|---|---|---|
| Windows 10/11 | [`brainz-windows-x86_64-setup.exe`](https://github.com/AjRoAs/brainz/releases/latest/download/brainz-windows-x86_64-setup.exe) | run it; no administrator rights needed |
| Debian 12+, Ubuntu 22.04+ | [`brainz-linux-x86_64.deb`](https://github.com/AjRoAs/brainz/releases/latest/download/brainz-linux-x86_64.deb) | `sudo apt install ./brainz-linux-x86_64.deb` |
| Fedora | [`brainz-linux-x86_64.rpm`](https://github.com/AjRoAs/brainz/releases/latest/download/brainz-linux-x86_64.rpm) | `sudo dnf install ./brainz-linux-x86_64.rpm` |
| Windows, portable | [`brainz-windows-x86_64.zip`](https://github.com/AjRoAs/brainz/releases/latest/download/brainz-windows-x86_64.zip) | unpack; needs the Visual C++ Redistributable |
| Linux, portable | [`brainz-linux-x86_64.tar.gz`](https://github.com/AjRoAs/brainz/releases/latest/download/brainz-linux-x86_64.tar.gz) | unpack; needs glibc 2.34 or later |

The Windows installer is not signed, so SmartScreen may warn you.

```bash
brainz                  # live view, stays open (q quits)
brainz -l 5             # live, pausing 5 s between readings (1 by default)
brainz --once           # prints one reading and exits, like nvidia-smi
brainz -d gpu -s gpu    # tasks on GPUs, by GPU memory
brainz -n python -u ana # by name and user
brainz -p 42 -p 43      # by PID
brainz -t 0 -s mem      # every task, by RAM
```

Tabs, with `1` to `8`, Tab, or the left and right arrows:

| Tab | Contents |
|---|---|
| Overview | RAM, cores, devices and tasks |
| Compute | compute units, shaders, tensor cores, f32 TFLOPS and formats (f32, f16, f64); ↑ and ↓ choose a device to see its driver, PCIe link, memory bus and bandwidth, caches... |
| Memory | per device: dedicated or shared, used, total, free and clock; RAM modules and their speed |
| Power | temperature and watts per device, the processor's power meters and every sensor the system publishes: temperatures, fans, voltages and batteries |
| Tasks | tasks only |
| Graphs | load, memory, temperature, power and clock of each device, and network and disk traffic, over time with their average and peak; one column per reading, ↑ and ↓ if they do not all fit |
| System | caches, instruction sets, BIOS and RAM slots; running time and average load; network adapters with their speed and traffic |
| Disks | type, temperature and traffic; health (SMART): hours on, wear, data written and errors; partitions with their free space; firmware, sector size and every other health figure of each disk |

Keys: `c`, `m` and `g` sort by CPU, RAM and GPU memory; the up and down arrows, PgUp, PgDn, Home,
End and the mouse wheel choose a task; `q` or Ctrl-C quits. Bars turn yellow from 60% and red
from 85%.

With the mouse, if the terminal passes it on: click a tab, a column to sort by (CPU, RAM MiB, MEM MiB),
a task (again for its details), a device in Compute or a key at the bottom; a click outside the
details closes them. To select text, most terminals want Shift held down.

Enter shows the chosen task's details: parent, running time, threads, peak RAM, disk use, program and
command line. `k` ends it after asking: `y` asks it to end (SIGTERM) and `f` forces it (SIGKILL).
Windows has no polite way, so there both force it.

If the output is not a terminal (`brainz | head`), it prints one reading and exits; with `-l`, one
after another.

In the tasks' CPU column, 100% is one whole core.

## Where the data comes from

| Linux | Source |
|---|---|
| CPU, RAM and tasks | `/proc`, hwmon, RAPL (power needs root) |
| Caches, disks and network | `/sys`; BIOS and RAM slots, the SMBIOS table (slots need root) |
| Partitions and sensors | `/sys`, `/proc/mounts` and `statvfs`; hwmon, thermal zones and batteries |
| Disk health | the disk itself, over `ioctl`: the NVMe log, or ATA SMART (needs root) |
| NVIDIA GPU | `nvidia-smi`, which the driver installs |
| AMD GPU | `amdgpu`'s sysfs; ROCm is not needed |
| Intel GPU | sysfs and `fdinfo` of `i915`/`xe` |
| Intel NPU | `intel_vpu`'s sysfs (kernel 6.11+; memory since 6.15) |
| AMD NPU | `amdxdna`; load only if the driver publishes it in `fdinfo` |

| Windows | Source |
|---|---|
| CPU, RAM and tasks | `ntdll` and `kernel32`; each task's user, `wtsapi32` |
| Board, BIOS, caches and RAM modules | the firmware's SMBIOS table |
| Disks and network | the disk driver and the "PhysicalDisk" and "Network Interface" counters |
| Disk health | the disk driver: the NVMe log, or its failure prediction |
| Partitions and battery | `kernel32` |
| GPU and NPU | Direct3D (`gdi32`) and Task Manager's counters (`pdh`) |
| Driver and PCIe link | device manager (`cfgmgr32`) |
| System watts and temperature | the "Energy Meter" and "Thermal Zone" counters, if the machine has them |
| Compute | OpenCL, once and in a separate process |
| NVIDIA GPU | also `nvidia-smi`, for temperature and power, and `nvml` for the memory bus |

On Windows the view appears at once and fills in within a few seconds: Windows takes over a second
to open its counters, and OpenCL loads the drivers of every GPU.

Disk health needs no other program: root on Linux, nothing on Windows. It is read every 5 minutes,
without waking disks that sleep. Memory sticks are not asked, nor are SAS disks or those behind a RAID
controller. On Windows, most USB enclosures do not answer, and SATA disks do not say how much was
written in known units, so only the raw number shows. Wear shows for NVMe disks and, on Linux, for
SATA SSDs that keep the standard statistics.

On Windows, disk temperature comes from there too, and there are no fans or voltages: Windows does not
give them without a dedicated driver.

How to read the figures:

- Shared memory is a limit, not a reserve: free never exceeds free RAM.
- CPU watts are the whole processor's, with its GPU and NPU.
- `TZ01` and the like are thermal zones of the board, not the CPU's temperature, which Windows does
  not give without a dedicated driver.
- f32 TFLOPS are the theoretical peak: shaders × 2 × the rated clock OpenCL gives. NVIDIA's tensor
  cores and shaders are worked out from the GPU's generation, as OpenCL does not report them. Tensor
  cores work mostly in f16 and integers, so they add nothing to the f32 figure.
- PCIe bandwidth is the link's maximum each way, not traffic. NVIDIA GPUs drop to a slower
  generation when idle: that is the "PCIe right now" line. Integrated GPUs and NPUs announce a link,
  but sit inside the chip.
- NPUs publish neither units nor formats.
- On Linux there is no compute data, and RAM modules only show for root.

`-` means the driver does not publish the figure. Without root on Linux you only see the devices
your own processes use, and Intel GPU load only counts those.

Memory per process is all it holds resident (VRAM plus shared memory). With NVIDIA on Linux only
compute (CUDA) processes are listed, not graphics ones.

## Building

Needs Blood 0.0.28 and Clang 16+. On Windows, also Visual Studio Build Tools with the SDK.

```bash
blood build --opt z --lto full --strip-blame -o brainz   # brainz.exe on Windows; LTO needs lld on Linux
blood test
```

## License

[MIT](LICENSE)
