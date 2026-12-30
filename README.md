# brainz

CPU, GPU y NPU en una sola tabla, escrito en [Blood](https://blood-lang.org). Solo Linux.

```bash
brainz        # una lectura, estilo nvidia-smi
brainz -l 1   # refresco cada segundo con historial, estilo nvtop (Ctrl-C sale)
```

## De dónde salen los datos

| Dispositivo | Fuente |
|---|---|
| CPU y RAM | `/proc`, hwmon, RAPL (la potencia necesita root) |
| GPU NVIDIA | `nvidia-smi`, que instala el driver |
| GPU AMD | sysfs de `amdgpu`; no necesita ROCm |
| GPU Intel | sysfs y `fdinfo` de `i915`/`xe` |
| NPU Intel | sysfs de `intel_vpu` (kernel 6.11+; memoria desde 6.15) |
| NPU AMD | `amdxdna`; uso solo si el driver lo publica en `fdinfo` |

`-` significa que el driver no publica el dato. Sin root solo se ven tus propios procesos,
y el uso de las GPU Intel solo cuenta esos.

La memoria por proceso es la residente total (VRAM más memoria compartida). En NVIDIA solo se
listan procesos de cómputo (CUDA), no los gráficos.

## Compilar

Necesita Blood 0.0.28 y Clang 16+.

```bash
blood build -o brainz
blood test
```
