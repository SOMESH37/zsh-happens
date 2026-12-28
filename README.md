# zsh-happens

A checklist for setting up a new machine the way I like it, plus the config files it refers to. Covers macOS and Fedora.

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

- [ ] **Fedora:**

  ```sh
  sudo dnf install zsh git eza fastfetch fd-find fzf gh podman ripgrep zoxide
  sudo dnf copr enable atim/starship && sudo dnf install starship
  git clone --depth=1 https://github.com/mattmc3/antidote.git ~/.antidote
  chsh -s "$(command -v zsh)"
  ```

- [ ] Node and npm never go on the host; they run in Podman containers. Check what a package pulls in first: `brew deps <name>`. Cloudflare's CLI is left out for this reason.

## 2. Shell

- [ ] `home/.zshrc`, `home/.zsh_plugins.txt`
- [ ] `home/.zshenv`: SDK and cache paths. Change them to match the machine.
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
  - GNOME: `gsettings set org.gnome.desktop.input-sources xkb-options "['caps:swapescape']"` (replaces any options already set)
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

The Hammerspoon files are in `macos/home/.hammerspoon/` and go in `~/.hammerspoon/`. Take `init.lua` plus any of the others; it loads what is there. macOS 27.3.1 ignores apps that try to move windows between desktops directly, so Hammerspoon briefly holds the title bar and presses Ctrl+arrow instead. The pointer jumps for a moment.

## 5. macOS settings

- [ ] `macos/defaults.sh`: dark mode, key repeat, Dock, hot corners, Finder and the window shortcuts above. Read it, then run the lines you want.

## 6. Optional

- [ ] **Everyday apps (macOS):** `brew install --cask` with any of `zen`, `google-chrome`, `claude`, `antigravity`, `antigravity-ide`
- [ ] **Zen privacy settings:** `zen/user.js` in the profile folder. Strict tracking protection, DNS over HTTPS (NextDNS), always private browsing.
- [ ] **Rive (macOS):** `brew install --cask rive-app/tap/rive-cli`
- [ ] **Java for Flutter and Android (macOS):** `brew install --cask temurin@25`
- [ ] **mise**, to manage Flutter, Go, Java and Rust instead
  - macOS: `brew install mise`
  - Fedora: `sudo dnf copr enable jdxcode/mise && sudo dnf install mise`
  - Then `optional/mise.toml` as `~/.config/mise/config.toml`, and `mise install`

## 7. Last

- [ ] Set your own Git name and email; they aren't part of this repo
