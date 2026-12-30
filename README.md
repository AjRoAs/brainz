# brainz

Hardware, núcleos, memoria, GPU, NPU y tareas en una sola vista, escrito en
[Blood](https://blood-lang.org). Linux y Windows 10/11.

```bash
brainz                  # una lectura, estilo nvidia-smi
brainz -l 1             # refresco continuo con historial, estilo nvtop (Ctrl-C sale)
brainz -d gpu -s gpu    # tareas en GPU, por memoria de GPU
brainz -n python -u ana # por nombre y usuario
brainz -p 42 -p 43      # por PID
brainz -t 0 -s mem      # todas las tareas, por RAM
```

En la columna CPU de las tareas, 100% es un núcleo completo.

## De dónde salen los datos

| Linux | Fuente |
|---|---|
| CPU, RAM y tareas | `/proc`, hwmon, RAPL (la potencia necesita root) |
| GPU NVIDIA | `nvidia-smi`, que instala el driver |
| GPU AMD | sysfs de `amdgpu`; no necesita ROCm |
| GPU Intel | sysfs y `fdinfo` de `i915`/`xe` |
| NPU Intel | sysfs de `intel_vpu` (kernel 6.11+; memoria desde 6.15) |
| NPU AMD | `amdxdna`; uso solo si el driver lo publica en `fdinfo` |

| Windows | Fuente |
|---|---|
| CPU, RAM y tareas | CIM, a través de `powershell.exe` |
| GPU y NPU | contadores "GPU Engine", los del Administrador de tareas |
| GPU NVIDIA | además `nvidia-smi`, para temperatura y potencia |

En Windows cada lectura arranca PowerShell y tarda segundos, así que `-l 1` refresca más lento.
El usuario de cada tarea solo aparece como administrador. No hay temperatura ni potencia de CPU,
AMD o Intel.

`-` significa que el driver no publica el dato. Sin root solo se ven tus propios procesos,
y el uso de las GPU Intel solo cuenta esos.

La memoria por proceso es la residente total (VRAM más memoria compartida). En NVIDIA sobre Linux
solo se listan procesos de cómputo (CUDA), no los gráficos.

## Compilar

Necesita Blood 0.0.28 y Clang 16+. En Windows, también Visual Studio Build Tools con el SDK.

```bash
blood build -o brainz   # brainz.exe en Windows
blood test
```
