#!/usr/bin/env bash
# Optional Android setup. Run this script manually; chezmoi does not run it.
set -e
source "$(dirname "$0")/include"

if question_yn ' - Install Android Studio? [y/N]'; then
  info 'Installing Android Studio. This will take a while...'
else
  info 'Skipping Android Studio.'
  exit 0
fi

brew install --cask android-studio
success '  Installed Android Studio for you'

# The SDK does not exist until Android Studio has run once, so the rest is manual.
# ~/.config/zsh/android.env.zsh sets ANDROID_HOME and PATH once the SDK is there.
info 'Next steps:'
info '  1. Open Android Studio and complete the setup wizard. It installs the SDK.'
info '  2. In Settings > Languages & Frameworks > Android SDK > SDK Tools,'
info '     tick "Android SDK Command-line Tools (latest)" and apply.'
info '  3. Open a new shell. adb, emulator and sdkmanager are now on your PATH.'
info '  4. Create an emulator in Device Manager.'
info 'Each project installs the platforms, NDK and CMake that it needs on Gradle sync.'
