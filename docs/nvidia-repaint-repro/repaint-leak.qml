// Minimal repro: a small window whose content never changes, repainted at 8 Hz by a timer.
// Run:  QSG_RHI_BACKEND=opengl qml repaint-leak.qml
// Watch: while true; do awk '/VmRSS/{print int($2/1024) " MB"}' /proc/$(pgrep -nx qml)/status; sleep 60; done
// Observed here (NVIDIA proprietary driver on Wayland, Qt 6.12.1): RSS grows ~6-7 MB/h after a one-time warm-up step.
// The same file through Mesa llvmpipe stays flat:
//   LIBGL_ALWAYS_SOFTWARE=1 __EGL_VENDOR_LIBRARY_FILENAMES=/usr/share/glvnd/egl_vendor.d/50_mesa.json QSG_RHI_BACKEND=opengl qml repaint-leak.qml
import QtQuick
import QtQuick.Window

Window {
    id: win
    visible: true
    width: 140
    height: 50
    color: "#101010"
    title: "repaint-leak"

    Rectangle { anchors.centerIn: parent; width: 20; height: 6; color: "#BFC2CC" }

    Timer {
        interval: 125
        running: true
        repeat: true
        onTriggered: win.update()
    }
}
