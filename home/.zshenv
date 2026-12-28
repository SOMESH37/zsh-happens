# Environment for every zsh (login, interactive, scripts). Shared by Fedora and macOS.
if [[ $OSTYPE == darwin* ]]; then
  export RUSTUP_HOME=$HOME/dev/rustup
  export CARGO_HOME=$HOME/dev/cargo
  export ANDROID_HOME=$HOME/dev/android-sdk
  # Caches and tool data, hidden under ~/dev
  export GRADLE_USER_HOME=$HOME/dev/.gradle
  export PUB_CACHE=$HOME/dev/.pub-cache
  export ANALYZER_STATE_LOCATION_OVERRIDE=$HOME/dev/.dartServer
  # adb ignores this one, so ~/.android is a link to the same folder
  export ANDROID_USER_HOME=$HOME/dev/.android
  export npm_config_cache=$HOME/dev/.npm
  export HOMEBREW_NO_ANALYTICS=1
else
  export ANDROID_HOME=$HOME/Android/Sdk
fi

# Opt out of telemetry in tools that honour it (gh, and others)
export DO_NOT_TRACK=1
