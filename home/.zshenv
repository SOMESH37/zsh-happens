# Environment for every zsh (login, interactive, scripts). Shared by Linux and macOS.
# On Linux, apps started from the desktop get it too, from the next login.

# SDKs live in ~/dev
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
export UV_CACHE_DIR=$HOME/dev/.uv-cache

# No telemetry. DO_NOT_TRACK covers the tools that honour it (gh, Claude Code, and others)
export DO_NOT_TRACK=1
export DISABLE_ERROR_REPORTING=1   # Claude Code crash reports
export DOTNET_CLI_TELEMETRY_OPTOUT=1
export HF_HUB_DISABLE_TELEMETRY=1
export HOMEBREW_NO_ANALYTICS=1

# macOS reorders PATH after this file, so there .zshrc does this instead
[[ $OSTYPE != darwin* && -r $CARGO_HOME/env ]] && source $CARGO_HOME/env
true
