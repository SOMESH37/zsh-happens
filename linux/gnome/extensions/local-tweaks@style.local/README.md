# Local Tweaks

A small GNOME Shell extension that adds two things GNOME doesn't do on its
own:

- **A brightness slider for external monitors** in the quick settings panel,
  alongside volume and the built-in display brightness.
- **Super + horizontal scroll to move a window** to the workspace on the left
  or right.

## Features

### External monitor brightness

Each external monitor that can be controlled gets its own slider in quick
settings. Brightness is set on the monitor itself over DDC/CI, the same as
pressing the monitor's own buttons, so it changes the real backlight rather
than dimming the picture in software. Changes made with the monitor's buttons
are picked up the next time the panel is opened.

GNOME shows its own brightness slider for a monitor once HDR is turned on. In
the default *Auto* mode the extension steps aside for those monitors, so you
never get two sliders for the same screen.

### Move windows with the scroll wheel

Hold Super and tilt the horizontal scroll wheel to send the focused window to
the neighbouring workspace and follow it there. This replaces GNOME's default
Super + horizontal scroll, which only switches workspace. The modifier follows
GNOME's own "mouse button modifier" setting.

## Requirements

**Software**

- GNOME Shell 50 or 51
- [`ddcutil`](https://www.ddcutil.com/) for the brightness slider. Without it
  the slider is simply not shown; the scroll feature still works.

**Hardware**

- For the brightness slider: an external monitor that supports DDC/CI, with
  DDC/CI enabled in the monitor's on-screen menu. Most monitors connected by
  DisplayPort or HDMI qualify. Some docks, adapters and KVM switches do not
  pass DDC/CI through. Built-in laptop panels are not handled here; GNOME
  already controls those.
- For the scroll feature: a mouse with a horizontal scroll wheel, either a
  tilting wheel or a separate thumb wheel.

**Permissions**

Your user needs access to the I2C devices (`/dev/i2c-*`). Recent `ddcutil`
packages set this up for the logged-in user. If `ddcutil detect` reports
permission errors, load the `i2c-dev` kernel module and add yourself to the
`i2c` group, then log in again.

A quick check that everything is in place:

    ddcutil detect
    ddcutil getvcp 10

If the second command prints a brightness value, the slider will work.

## Install

From the top of this repo:

    mkdir -p ~/.local/share/gnome-shell/extensions
    cp -r linux/gnome/extensions/local-tweaks@style.local ~/.local/share/gnome-shell/extensions/
    cd ~/.local/share/gnome-shell/extensions/local-tweaks@style.local
    glib-compile-schemas schemas/

Log out and back in, then enable it:

    gnome-extensions enable local-tweaks@style.local

The folder name must match the UUID exactly.

## Settings

Open with the gear button in the Extensions app, or:

    gnome-extensions prefs local-tweaks@style.local

| Setting | Options | Default |
|---|---|---|
| Show brightness slider | Auto / Show / Hide | Auto |
| Super + horizontal scroll moves window | on / off | on |
| Reverse direction | on / off | off |

- **Auto** shows the slider only for monitors GNOME is not already
  controlling. **Show** always shows it, **Hide** never does.
- Turning the scroll feature off gives Super + scroll back to GNOME.

Changes apply immediately.

## Development

| File | Purpose |
|---|---|
| `extension.js` | Thin loader that imports the feature modules |
| `monitorBrightness.js` | The brightness slider |
| `scrollMove.js` | Super + horizontal scroll |
| `prefs.js` | The settings window |
| `schemas/` | Settings schema |
| `reload.sh` | Reloads the feature modules without logging out |

The feature modules are re-imported on every enable, so after editing one of
them, or `prefs.js`, run:

    ./reload.sh

After editing the schema, run `glib-compile-schemas schemas/` first. Changes
to `extension.js` or `metadata.json` need a new login.

## Status

Written for personal use and tested on Fedora Workstation with GNOME 51 on
Wayland. It should work on other distributions with a supported GNOME
version, but that is untested.
