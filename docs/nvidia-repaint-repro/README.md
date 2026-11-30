# Repaint memory-growth repro (NVIDIA, Wayland)

A one-file Qt Quick window that never changes but is repainted by a timer at 8 Hz. On the NVIDIA proprietary userspace driver (open kernel modules) under Wayland the
process's RSS keeps growing; the same file through Mesa's software OpenGL stays flat. It is a reproduction of what we saw in plasmashell, with no Kove code in it.
**Not filed anywhere yet.**

## Run

```bash
QSG_RHI_BACKEND=opengl qml repaint-leak.qml
```

Watch the memory (one reading a minute):

```bash
while true; do awk '/VmRSS/{print int($2/1024) " MB"}' /proc/$(pgrep -nx qml)/status; sleep 60; done
```

Controls (the first two stay flat):

```bash
# Mesa llvmpipe (no NVIDIA library loaded)
LIBGL_ALWAYS_SOFTWARE=1 __EGL_VENDOR_LIBRARY_FILENAMES=/usr/share/glvnd/egl_vendor.d/50_mesa.json QSG_RHI_BACKEND=opengl qml repaint-leak.qml
# Qt's software renderer (not QSG_RHI_BACKEND=software, which is not a Qt 6 value)
QT_QUICK_BACKEND=software qml repaint-leak.qml
# NVIDIA OpenGL with explicit sync disabled (workaround from the NVIDIA forum thread below)
__NV_DISABLE_EXPLICIT_SYNC=1 QSG_RHI_BACKEND=opengl qml repaint-leak.qml
```

## What we measured (20 minutes each, one reading a minute, slope from minute 3)

| Run | RSS start to end | Slope |
|---|---|---|
| NVIDIA OpenGL, default | 324.4 to 326.4 MB | +6.36 MB/h |
| Mesa llvmpipe | 238.9 to 238.9 MB | +0.13 MB/h |
| NVIDIA OpenGL, `__NV_DISABLE_EXPLICIT_SYNC=1` | 259.1 to 259.4 MB | +1.12 MB/h (about twice the CPU) |

Each OpenGL run also has a one-time warm-up step of about 16 MB in the first minutes. Vulkan on NVIDIA and AMD and the Qt software renderer were flat in the 30-minute runs
of the full harness. Numbers and method: [docs/PERFORMANCE.md](../PERFORMANCE.md) ("After Story B").

## System

CachyOS, KDE Plasma 6.8.3 on Wayland, Qt 6.12.1, NVIDIA driver 620.73.04 (RTX 4060; NVIDIA's open kernel modules with proprietary userspace), an AMD iGPU also present,
Mesa 26.3.1. One machine, one driver version.

## Related reports

- NVIDIA developer forum, host-memory growth per `eglSwapBuffers` with explicit sync on Wayland (driver 610.43.02): https://forums.developer.nvidia.com/t/host-memory-leak-in-wayland-explicit-sync-present-path-eglgears-wayland-repro-rtx-5080-610-43-02/371770
- KDE bug 506197, a duplicate of 480693 (closed upstream as an NVIDIA driver issue): https://bugs.kde.org/show_bug.cgi?id=506197
- Qt QTBUG-140503 (OpenGL RHI only, NVIDIA, Windows): https://bugreports.qt.io/browse/QTBUG-140503
