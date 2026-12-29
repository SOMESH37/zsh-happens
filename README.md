# zsh-happens

A checklist for setting up a new machine the way I like it, plus the config files it refers to. Covers macOS and Linux with GNOME (Fedora, Ubuntu, Arch, Kali).

Every machine is different, so take what fits and skip the rest. Copy a config if this machine should have its own version. Or link it, if you want it to follow your clone of this repo:

```sh
ln -s "$PWD/home/.zshrc" ~/.zshrc
```

Move any existing file out of the way first.

## 1. Command-line tools

- [ ] **macOS:** install [Homebrew](https://brew.sh), then:

  ```sh
  brew install antidote eza fastfetch fd fzf gh podman ripgrep scrcpy starship zoxide
  brew install --cask android-cli font-fira-code-nerd-font
  ```

- [ ] **Linux:** install the tools with the distro's own package manager

  ```sh
  # Fedora
  sudo dnf install zsh git eza fastfetch fd-find fzf gh podman ripgrep zoxide
  sudo dnf copr enable atim/starship && sudo dnf install starship
  # Ubuntu (fd is called fdfind there, and on Kali)
  sudo apt install zsh git eza fastfetch fd-find fzf gh podman ripgrep starship zoxide
  # Kali: gh and starship aren't in its repositories; get them from cli.github.com and starship.rs
  sudo apt install zsh git eza fastfetch fd-find fzf podman ripgrep zoxide
  # Arch
  sudo pacman -S zsh git eza fastfetch fd fzf github-cli podman ripgrep starship zoxide
  ```

  Then, on any of them:

  ```sh
  git clone --depth=1 https://github.com/mattmc3/antidote.git ~/.antidote
  chsh -s "$(command -v zsh)"
  ```

- [ ] Node and npm never go on the host; they run in Podman containers. Check what a package pulls in first: `brew deps <name>`. Cloudflare's CLI is left out for this reason.

## 2. Shell

- [ ] `home/.zshrc`, `home/.zsh_plugins.txt`
- [ ] `home/.zshenv`: keeps SDKs and their caches together in `~/dev`, and turns telemetry off. Log out and back in on Linux so desktop apps see it.

  | In `~/dev` | Holds |
  |---|---|
  | `flutter`, `android-sdk`, `rustup`, `cargo` | SDKs |
  | `.gradle`, `.pub-cache`, `.dartServer`, `.npm`, `.uv-cache` | Caches, safe to delete when no build is running |
  | `.android` | Emulators, adb and debug signing keys. Not a cache. |

- [ ] adb ignores the setting for its folder, so link it: `ln -s ~/dev/.android ~/.android`
- [ ] **Telemetry that needs its own switch:**
  - Flutter and Dart: `flutter --disable-analytics` and `dart --disable-analytics`
  - Go: `go telemetry off`
  - VS Code: in `vscode/settings.json`
  - Android Studio: Settings → Appearance & Behavior → System Settings → Data Sharing
  - Codex: `enabled = false` under `[analytics]` in `~/.codex/config.toml`
  - Chrome: Settings → Google services
- [ ] `home/.config/starship.toml`, `home/.config/fastfetch/config.jsonc`
- [ ] macOS: `macos/home/.zprofile`
- [ ] Lines for one machine only go in `~/.zshrc.local`, which `.zshrc` loads if it exists

## 3. Desktop tools

- [ ] **macOS:**

  ```sh
  brew install --cask iterm2 visual-studio-code hammerspoon linearmouse maccy monitorcontrol stats kde-connect
  ```

- [ ] Allow Hammerspoon, LinearMouse, MonitorControl and Maccy under Privacy & Security → Accessibility
- [ ] **iTerm2:** copy the files in `macos/home/Library/Application Support/iTerm2/DynamicProfiles/` to the same place in your home folder. `drop-down.json` slides down with Option+`; `window.json` has the same look in a normal window and needs the first one.
- [ ] **Linux:** the Flatpak apps in `linux/flatpaks.txt`, from [Flathub](https://flathub.org/setup). Install all of them, or pick:

  ```sh
  xargs flatpak install flathub < linux/flatpaks.txt
  ```

  | App | For |
  |---|---|
  | Extension Manager | Installing and setting up GNOME extensions |
  | Refine | GNOME settings that the Settings app leaves out |
  | Junction | Choosing which browser or app opens a link |
  | Resources | System monitor |
  | Zen | Browser |

- [ ] **Linux:** from the distro: GNOME Tweaks (`gnome-tweaks`), VLC (`vlc`), `ddcutil` and `brightnessctl` (screen brightness), LibreOffice
- [ ] **Linux:** from their own sites or repositories: scrcpy (Fedora: `zeno/scrcpy` on COPR), VS Code, Chrome, Antigravity, Android Studio
- [ ] **VS Code:** `vscode/settings.json`, and the extensions in `vscode/extensions.txt`

## 4. Shortcuts and habits

How to get these depends on the machine.

- [ ] **Open the Nth Dock app with a modifier and a number**
  - macOS: Hammerspoon with `dock.lua` (Option+1…9)
  - GNOME: built in as Super+1…9
- [ ] **Swap Caps Lock and Escape** (use only one way, or they cancel out)
  - In the keyboard itself, if its firmware can remap keys
  - macOS: `macos/optional/local.swap-caps-escape.plist` in `~/Library/LaunchAgents/`, active from the next login
  - macOS: a remapping app that starts at login, such as Karabiner-Elements
  - GNOME: the last lines of `linux/gnome/shortcuts.ini` (replaces any options already set)
- [ ] **Arrange windows** (macOS: set by `macos/defaults.sh`)

  | Input | Action |
  |---|---|
  | Ctrl+Option+Up | Fill the screen |
  | Ctrl+Option+Down | Return to the previous size |
  | Ctrl+Option+Left/Right | Left/right half of the screen |
  | Ctrl+1…5 | Go to desktop 1…5 (they have to exist) |

- [ ] **Move windows between desktops** (macOS: Hammerspoon with `desktops.lua`)

  | Input | Action |
  |---|---|
  | Ctrl+Option+Shift+Left/Right | Move the window to the next desktop and follow it |

- [ ] **Mouse gestures** (macOS: `mouse.lua`, needs `desktops.lua`; skip it on a trackpad)

  | Input | Action |
  |---|---|
  | Middle button, swipe left/right | Switch desktop |
  | Middle button, swipe up | Mission Control |
  | Middle button, swipe down | Drag the window; hold it at a screen edge to change desktop |
  | Scroll in Mission Control | One desktop per scroll |

- [ ] **GNOME shortcuts:** `linux/gnome/shortcuts.ini`, loaded as in section 6

  | Input | Action |
  |---|---|
  | Alt+Tab, Alt+` | Next window, next window of the same app |
  | Super+Alt+1…4, 0 | Go to workspace 1…4, the last one |
  | Super+E, Super+S, Super+N | Files, Settings, notifications |
  | Super+Alt+Delete | Screenshot |
  | F11 | Full screen |
  | F3, F5, F6, F10 | Mute, volume down, volume up, mute the microphone |
  | F8, F9 | Laptop screen brightness down, up |
  | Super+` | Drop-down terminal (ddterm) |
  | Alt+Menu, Alt+, and Alt+. | Clipboard history, previous and next entry |
  | Super + horizontal scroll | Move the window to the next workspace and follow it (Local Tweaks) |

The Hammerspoon files are in `macos/home/.hammerspoon/` and go in `~/.hammerspoon/`. Take `init.lua` plus any of the others; it loads what is there. macOS 27.3.1 ignores apps that try to move windows between desktops directly, so Hammerspoon briefly holds the title bar and presses Ctrl+arrow instead. The pointer jumps for a moment.

## 5. macOS settings

- [ ] `macos/defaults.sh`: dark mode, key repeat, Dock, hot corners, Finder and the window shortcuts above. Read it, then run the lines you want.

## 6. GNOME settings and extensions

The same on every distro. The `.ini` files hold only what differs from GNOME's defaults, and loading one changes only the keys in it. Read it and delete the lines you don't want first. Save the current settings before you start: `dconf dump / > ~/dconf-backup.ini`

- [ ] **Fonts and cursor:** Ubuntu Sans, Google Sans Code and FiraCode Nerd Font in `~/.local/share/fonts/`; the macOS-White cursor in `~/.local/share/icons/`
- [ ] **Settings:** `dconf load / < linux/gnome/settings.ini`. It also blocks the camera, turns location off and stops the screen blanking.
- [ ] **Shortcuts:** `dconf load / < linux/gnome/shortcuts.ini`
- [ ] **Extensions:** install the ones in `linux/gnome/extensions.txt` with Extension Manager, or let GNOME ask about each one:

  ```sh
  while read -r uuid; do
    gdbus call --session --timeout 300 --dest org.gnome.Shell.Extensions \
      --object-path /org/gnome/Shell/Extensions \
      --method org.gnome.Shell.Extensions.InstallRemoteExtension "$uuid" </dev/null
  done < linux/gnome/extensions.txt
  ```

  Top Bar Organizer (version 16) stops at GNOME 50, so GNOME 51 won't run it.
- [ ] **Apps menu and Places menu** come from the distro: `gnome-shell-extension-apps-menu gnome-shell-extension-places-menu` on Fedora, `gnome-shell-extensions` elsewhere
- [ ] **Local Tweaks**, my own extension: a brightness slider for external monitors, and Super + horizontal scroll to move a window to the next workspace. Needs GNOME 50 or 51, and `ddcutil` for the slider.

  ```sh
  mkdir -p ~/.local/share/gnome-shell/extensions
  cp -r linux/gnome/extensions/local-tweaks@style.local ~/.local/share/gnome-shell/extensions/
  glib-compile-schemas ~/.local/share/gnome-shell/extensions/local-tweaks@style.local/schemas/
  # log out and back in, then
  gnome-extensions enable local-tweaks@style.local
  ```

- [ ] **Extension settings:** `dconf load / < linux/gnome/extensions.ini`. This includes where each item sits in the top bar: Activities and Vitals on the left, Places, the clock and Apps in the middle, the rest on the right.

## 7. Optional

- [ ] **Everyday apps (macOS):** `brew install --cask` with any of `zen`, `google-chrome`, `claude`, `antigravity`, `antigravity-ide`
- [ ] **Zen privacy settings:** `zen/user.js` in the profile folder. Strict tracking protection, DNS over HTTPS (NextDNS), always private browsing.
- [ ] **Rive (macOS):** `brew install --cask rive-app/tap/rive-cli`
- [ ] **Java for Flutter and Android (macOS):** `brew install --cask temurin@25`
- [ ] **mise**, to manage Flutter, Go, Java and Rust instead
  - macOS: `brew install mise`
  - Fedora: `sudo dnf copr enable jdxcode/mise && sudo dnf install mise`
  - Arch: `sudo pacman -S mise`
  - Ubuntu, Kali: see [mise's install page](https://mise.jdx.dev/installing-mise.html)
  - Then `optional/mise.toml` as `~/.config/mise/config.toml`, and `mise install`

## 8. Last

- [ ] Set your own Git name and email; they aren't part of this repo
