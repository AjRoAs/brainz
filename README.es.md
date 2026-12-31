<img src="docs/logo.svg" width="96" alt="">

# brainz

[English](README.md) | **Español**

Hardware, núcleos, memoria, GPU, NPU y tareas en una sola vista, escrito en
[Blood](https://blood-lang.org). Linux y Windows 10/11.

Web y demostración: <https://ajroas.github.io/brainz/>. Instaladores y binarios
sueltos para x86-64 en [Releases](https://github.com/AjRoAs/brainz/releases/latest):

| Sistema | Descarga | Instalación |
|---|---|---|
| Windows 10/11 | [`brainz-windows-x86_64-setup.exe`](https://github.com/AjRoAs/brainz/releases/latest/download/brainz-windows-x86_64-setup.exe) | ejecútalo; no pide permisos de administrador |
| Debian 12+, Ubuntu 22.04+ | [`brainz-linux-x86_64.deb`](https://github.com/AjRoAs/brainz/releases/latest/download/brainz-linux-x86_64.deb) | `sudo apt install ./brainz-linux-x86_64.deb` |
| Fedora | [`brainz-linux-x86_64.rpm`](https://github.com/AjRoAs/brainz/releases/latest/download/brainz-linux-x86_64.rpm) | `sudo dnf install ./brainz-linux-x86_64.rpm` |
| Windows, portátil | [`brainz-windows-x86_64.zip`](https://github.com/AjRoAs/brainz/releases/latest/download/brainz-windows-x86_64.zip) | descomprime; necesita Visual C++ Redistributable |
| Linux, portátil | [`brainz-linux-x86_64.tar.gz`](https://github.com/AjRoAs/brainz/releases/latest/download/brainz-linux-x86_64.tar.gz) | descomprime; necesita glibc 2.34 o posterior |

El instalador de Windows no está firmado, así que SmartScreen puede avisar.

```bash
brainz                  # vista en vivo, se queda abierta (q sale)
brainz -l 5             # en vivo, con 5 s de pausa entre lecturas (por defecto, 1)
brainz --once           # una lectura en texto y termina, estilo nvidia-smi
brainz -d gpu -s gpu    # tareas en GPU, por memoria de GPU
brainz -n python -u ana # por nombre y usuario
brainz -p 42 -p 43      # por PID
brainz -t 0 -s mem      # todas las tareas, por RAM
```

Pestañas, con `1` a `8`, Tab o las flechas izquierda y derecha:

| Pestaña | Contenido |
|---|---|
| Overview | RAM, núcleos, dispositivos y tareas |
| Compute | unidades de cómputo, shaders, núcleos tensor, TFLOPS f32 y formatos (f32, f16, f64); con ↑ y ↓ se elige un dispositivo y se ven su driver, enlace PCIe, bus y ancho de banda de memoria, cachés... |
| Memory | por dispositivo: dedicada o compartida, usada, total, libre y reloj; módulos de RAM con su velocidad |
| Power | temperatura y vatios por dispositivo, medidores del procesador y todos los sensores que publica el sistema: temperaturas, ventiladores, voltajes y baterías |
| Tasks | solo las tareas |
| Graphs | carga, memoria, temperatura, potencia y reloj de cada dispositivo, y tráfico de red y discos, en el tiempo, con su media y su máximo; una columna por lectura, ↑ y ↓ si no caben todos |
| System | cachés, juegos de instrucciones, BIOS y ranuras de RAM; tiempo en marcha y carga media; adaptadores de red con su velocidad y tráfico |
| Disks | tipo, temperatura y tráfico; salud (SMART): horas de uso, desgaste, datos escritos y errores; particiones con su espacio libre; firmware, tamaño de sector y todos los demás datos de salud de cada disco |

Teclas: `c`, `m` y `g` ordenan por CPU, RAM y memoria de GPU; las flechas arriba y abajo, RePág, AvPág, Inicio,
Fin y la rueda del ratón eligen una tarea; `q` o Ctrl-C salen. Las barras pasan a amarillo
desde el 60% y a rojo desde el 85%.

Con el ratón, si la terminal lo permite: pulsa una pestaña, una columna para ordenar (CPU, RAM MiB,
MEM MiB), una tarea (otra vez para ver sus detalles), un dispositivo en Compute o una tecla de la
línea inferior; pulsar fuera de los detalles los cierra. Para seleccionar texto, casi todas las
terminales piden mantener Mayús.

Intro muestra los detalles de la tarea elegida: padre, tiempo en marcha, hilos, máximo de RAM, uso de
disco, programa y línea de comandos. `k` la termina tras preguntar: `y` le pide que acabe (SIGTERM) y
`f` la fuerza (SIGKILL). Windows no tiene la forma amable, así que allí las dos la fuerzan.

Si la salida no es una terminal (`brainz | head`), imprime una lectura y termina; con `-l`, una
tras otra.

En la columna CPU de las tareas, 100% es un núcleo completo.

## De dónde salen los datos

| Linux | Fuente |
|---|---|
| CPU, RAM y tareas | `/proc`, hwmon, RAPL (la potencia necesita root) |
| Cachés, discos y red | `/sys`; BIOS y ranuras de RAM, la tabla SMBIOS (las ranuras necesitan root) |
| Particiones y sensores | `/sys`, `/proc/mounts` y `statvfs`; hwmon, zonas térmicas y baterías |
| Salud de los discos | el propio disco, por `ioctl`: el registro NVMe o SMART de ATA (necesita root) |
| GPU NVIDIA | `nvidia-smi`, que instala el driver |
| GPU AMD | sysfs de `amdgpu`; no necesita ROCm |
| GPU Intel | sysfs y `fdinfo` de `i915`/`xe` |
| NPU Intel | sysfs de `intel_vpu` (kernel 6.11+; memoria desde 6.15) |
| NPU AMD | `amdxdna`; uso solo si el driver lo publica en `fdinfo` |

| Windows | Fuente |
|---|---|
| CPU, RAM y tareas | `ntdll` y `kernel32`; el usuario de cada tarea, `wtsapi32` |
| Placa, BIOS, cachés y módulos de RAM | tabla SMBIOS del firmware |
| Discos y red | el driver del disco y los contadores "PhysicalDisk" y "Network Interface" |
| Salud de los discos | el driver del disco: el registro NVMe o su predicción de fallos |
| Particiones y batería | `kernel32` |
| GPU y NPU | Direct3D (`gdi32`) y los contadores del Administrador de tareas (`pdh`) |
| Driver y enlace PCIe | administrador de dispositivos (`cfgmgr32`) |
| Vatios y temperatura del sistema | contadores "Energy Meter" y "Thermal Zone", si el equipo los tiene |
| Cómputo | OpenCL, una sola vez y en un proceso aparte |
| GPU NVIDIA | además `nvidia-smi`, para temperatura y potencia, y `nvml` para el bus de memoria |

En Windows la vista aparece enseguida y se completa en unos segundos: Windows tarda más de uno en
abrir sus contadores, y OpenCL carga los drivers de todas las GPU.

La salud de los discos no necesita otro programa: root en Linux, nada en Windows. Se lee cada 5
minutos, sin despertar a los discos que duermen. No se pregunta a las memorias USB, ni a los discos SAS
o tras una controladora RAID. En Windows casi ninguna caja USB responde, y los discos SATA no dicen
cuánto se ha escrito en unidades conocidas, así que solo sale el número en bruto. El desgaste sale en
los NVMe y, en Linux, en los SSD SATA que llevan las estadísticas estándar.

En Windows, la temperatura de los discos también sale de ahí, y no hay ventiladores ni voltajes:
Windows no los da sin un driver propio.

Cómo leer los datos:

- La memoria compartida es un límite, no una reserva: lo libre nunca pasa de la RAM libre.
- Los vatios de la CPU son los del procesador entero, con su GPU y su NPU.
- `TZ01` y similares son zonas térmicas de la placa, no la temperatura de la CPU, que Windows no
  da sin un driver propio.
- Los TFLOPS f32 son el máximo teórico: shaders × 2 × el reloj nominal que da OpenCL. Los núcleos
  tensor y shaders de NVIDIA se deducen de su generación, porque OpenCL no los da. Los tensor operan sobre
  todo en f16 y enteros, así que no suman a los f32.
- El ancho de banda PCIe es el máximo del enlace en cada sentido, no el tráfico. En reposo, las
  NVIDIA bajan de generación: es la línea "PCIe right now". Las GPU y NPU integradas anuncian un
  enlace, pero van dentro del chip.
- Las NPU no publican unidades ni formatos.
- En Linux no hay datos de cómputo, y los módulos de RAM solo se ven como root.

`-` significa que el driver no publica el dato. Sin root, en Linux solo ves los dispositivos que usan tus procesos,
y el uso de las GPU Intel solo cuenta esos.

La memoria por proceso es la residente total (VRAM más memoria compartida). En NVIDIA sobre Linux
solo se listan procesos de cómputo (CUDA), no los gráficos.

## Compilar

Necesita Blood 0.0.28 y Clang 16+. En Windows, también Visual Studio Build Tools con el SDK.

```bash
blood build --opt z --lto full --strip-blame -o brainz   # brainz.exe en Windows; LTO necesita lld en Linux
blood test
```

## Licencia

[MIT](LICENSE)
