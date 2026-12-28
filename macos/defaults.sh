#!/bin/bash
# The macOS preferences I changed on purpose; everything else stays at its default.
# Copy the lines you want, or run the whole file with: bash macos/defaults.sh
set -eu

# Dark mode, file extensions, keyboard navigation, fast key repeat
defaults write -g AppleInterfaceStyle -string Dark
defaults write -g AppleShowAllExtensions -bool true
defaults write -g AppleKeyboardUIMode -int 2
defaults write -g InitialKeyRepeat -int 15
defaults write -g KeyRepeat -int 2

# Dock
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock tilesize -int 79
defaults write com.apple.dock minimize-to-application -bool true
defaults write com.apple.dock show-recents -bool false
# Hot corners: top left Mission Control, top right Desktop, bottom left Lock Screen, bottom right Apps
defaults write com.apple.dock wvous-tl-corner -int 2
defaults write com.apple.dock wvous-tr-corner -int 4
defaults write com.apple.dock wvous-bl-corner -int 13
defaults write com.apple.dock wvous-br-corner -int 11
for c in tl tr bl br; do defaults write com.apple.dock "wvous-$c-modifier" -int 0; done

# Finder and windows
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder ShowStatusBar -bool true
defaults write com.apple.finder ShowExternalHardDrivesOnDesktop -bool false
defaults write com.apple.finder FXRemoveOldTrashItems -bool true
defaults write com.apple.WindowManager EnableStandardClickToShowDesktop -bool false
defaults write com.apple.WindowManager EnableTiledWindowMargins -bool false

# Keyboard shortcuts that differ from Apple's: id, on/off, character, key code, modifiers
# (262144 = Ctrl, 9175040 = Ctrl+Option+arrow key)
while read -r id on char key mods _; do
  defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add "$id" \
    "<dict><key>enabled</key><$on/><key>value</key><dict><key>type</key><string>standard</string><key>parameters</key><array><integer>$char</integer><integer>$key</integer><integer>$mods</integer></array></dict></dict>"
done <<'KEYS'
118 true 65535 18 262144    Ctrl+1: desktop 1
119 true 65535 19 262144    Ctrl+2: desktop 2
120 true 65535 20 262144    Ctrl+3: desktop 3
121 true 65535 21 262144    Ctrl+4: desktop 4
122 true 65535 23 262144    Ctrl+5: desktop 5
237 true 65535 126 9175040  Ctrl+Option+Up: fill the screen
239 true 65535 125 9175040  Ctrl+Option+Down: return to previous size
240 true 65535 123 9175040  Ctrl+Option+Left: left half
241 true 65535 124 9175040  Ctrl+Option+Right: right half
60 false 32 49 262144       Ctrl+Space no longer switches the input source
KEYS

# Homebrew updates these apps, so their own update checks are off
for d in org.hammerspoon.Hammerspoon com.lujjjh.LinearMouse app.monitorcontrol.MonitorControl; do
  defaults write "$d" SUEnableAutomaticChecks -bool false
  defaults write "$d" SUAutomaticallyUpdate -bool false
done
defaults write org.hammerspoon.Hammerspoon HSUploadCrashData -bool false

killall Dock Finder || true
echo "Log out and back in for the keyboard and shortcut changes."
