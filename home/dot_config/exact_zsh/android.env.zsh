# Android
if [ -d ${HOME}/Library/Android/sdk ]; then
  export ANDROID_HOME=${HOME}/Library/Android/sdk
fi

if [ -d ${ANDROID_HOME}/emulator ]; then
  export PATH=${PATH}:${ANDROID_HOME}/emulator
fi

if [ -d ${ANDROID_HOME}/platform-tools ]; then
  export PATH=${PATH}:${ANDROID_HOME}/platform-tools
fi

if [ -d ${ANDROID_HOME}/cmdline-tools/latest/bin ]; then
  export PATH=${PATH}:${ANDROID_HOME}/cmdline-tools/latest/bin
fi


# ASDF Java

function asdf_update_java_home {
  if asdf current java >/dev/null 2>&1
  then
      export JAVA_HOME=$(asdf where java)
  fi
}

# add-zsh-hook adds to precmd_functions; a plain precmd() would replace other hooks
if command -v asdf >/dev/null 2>&1; then
  autoload -Uz add-zsh-hook
  add-zsh-hook precmd asdf_update_java_home
fi
