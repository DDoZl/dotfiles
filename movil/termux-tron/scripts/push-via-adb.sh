#!/usr/bin/env bash
# push vía ADB USB — correr desde Arch en ~/Proyectos/dot-files/movil/neo2-termux-tron
set -e
adb devices
echo "--- desactivando phantom-killer (Android 12/13) ---"
adb shell "/system/bin/device_config set_sync_disabled_for_tests persistent" || true
adb shell "/system/bin/device_config put activity_manager max_phantom_processes 2147483647" || true
adb shell settings put global settings_enable_monitor_phantom_procs false || true
echo "--- push dotfiles Tron ---"
adb push .termux/colors.properties /data/data/com.termux/files/home/.termux/colors.properties
adb push .termux/termux.properties /data/data/com.termux/files/home/.termux/termux.properties
adb push .termux/banner /data/data/com.termux/files/home/.termux/banner
adb push .config/starship.toml /data/data/com.termux/files/home/.config/starship.toml
adb push .config/fastfetch.jsonc /data/data/com.termux/files/home/.config/fastfetch.jsonc
adb push .zshrc /data/data/com.termux/files/home/.zshrc
adb push scripts/bootstrap-termux.sh /data/data/com.termux/files/home/bootstrap-termux.sh
adb shell "chmod +x /data/data/com.termux/files/home/bootstrap-termux.sh && termux-reload-settings" || true
echo "OK. En Termux ejecuta: bash ~/bootstrap-termux.sh"
