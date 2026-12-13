#!/usr/bin/env bash
set -eu
sudo apt-get update
sudo apt-get install -y build-essential cmake qt6-base-dev qt6-declarative-dev \
  qml6-module-qtquick qml6-module-qtquick-window qml6-module-qtquick-controls \
  qml6-module-qtquick-templates qml6-module-qtqml-workerscript \
  qml6-module-qt-labs-settings qml6-module-qtquick-dialogs qml6-module-qtmultimedia \
  qml6-module-qtquick-layouts qml6-module-qtquick-nativestyle fonts-dejavu-core \
  gstreamer1.0-plugins-good gstreamer1.0-libav libxkbcommon-dev
bash launch.sh --check
ctest --test-dir "$HOME/nova-build" --output-on-failure
