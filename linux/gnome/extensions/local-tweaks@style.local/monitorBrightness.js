// External monitor brightness sliders for the quick settings panel.
//
// Talks to monitors over DDC/CI through the `ddcutil` command line tool.
// If ddcutil is missing, or no monitor answers, nothing is added.

import Gio from 'gi://Gio';
import GLib from 'gi://GLib';
import GObject from 'gi://GObject';

import {Extension} from 'resource:///org/gnome/shell/extensions/extension.js';
import * as Main from 'resource:///org/gnome/shell/ui/main.js';
import {QuickSlider} from 'resource:///org/gnome/shell/ui/quickSettings.js';

const UUID = 'local-tweaks@style.local';
const SCHEMA = 'org.gnome.shell.extensions.local-tweaks';
const VCP_BRIGHTNESS = '10';
const REDETECT_DELAY_MS = 3000;
const N_COLUMNS = 2;

function isCancelled(error) {
    return error instanceof GLib.Error &&
        error.matches(Gio.io_error_quark(), Gio.IOErrorEnum.CANCELLED);
}

function ddcutil(args, cancellable) {
    return new Promise((resolve, reject) => {
        let proc;
        try {
            proc = Gio.Subprocess.new(['ddcutil', ...args],
                Gio.SubprocessFlags.STDOUT_PIPE |
                Gio.SubprocessFlags.STDERR_SILENCE);
        } catch (e) {
            reject(e);
            return;
        }

        proc.communicate_utf8_async(null, cancellable, (p, res) => {
            try {
                const [, stdout] = p.communicate_utf8_finish(res);
                if (p.get_successful())
                    resolve(stdout ?? '');
                else
                    reject(new Error(`ddcutil ${args.join(' ')} failed`));
            } catch (e) {
                p.force_exit();
                reject(e);
            }
        });
    });
}

// True when GNOME's own brightness slider already drives this monitor,
// which is the case for the laptop panel and for monitors in HDR mode.
function hasNativeBrightness(connector) {
    if (!connector)
        return false;

    return global.backend.get_monitor_manager().get_monitors().some(
        m => m.get_connector() === connector && m.is_active() &&
            m.get_backlight());
}

// Parses `ddcutil detect --brief` into [{bus, name, connector}].
function parseDetect(output) {
    const displays = [];
    for (const block of output.split(/\n(?=\S)/)) {
        if (!/^Display \d+/.test(block))
            continue;

        const bus = block.match(/I2C bus:\s*\/dev\/i2c-(\d+)/)?.[1];
        if (!bus)
            continue;

        const monitor = block.match(/Monitor:\s*(.+)/)?.[1] ?? '';
        const name = monitor.split(':')[1]?.trim() || 'Monitor';
        // "card1-DP-4" -> "DP-4", the name Mutter uses.
        const connector =
            block.match(/DRM[ _]connector:\s*card\d+-(\S+)/)?.[1] ?? null;
        displays.push({bus, name, connector});
    }
    return displays;
}

// Parses `ddcutil getvcp 10 --brief` ("VCP 10 C <current> <max>").
function parseBrightness(output) {
    const match = output.match(/VCP\s+10\s+C\s+(\d+)\s+(\d+)/i);
    if (!match)
        return null;

    const max = parseInt(match[2]);
    if (!(max > 0))
        return null;

    return {current: parseInt(match[1]), max};
}

// extension.js re-imports this file on every enable (hot reload), so the
// GType name has to be unique per load.
const MonitorBrightnessItem = GObject.registerClass({
    GTypeName: `LocalTweaksMonitorBrightnessItem_${Date.now()}`,
},
class MonitorBrightnessItem extends QuickSlider {
    _init(display, brightness, cancellable) {
        super._init({iconName: 'video-display-symbolic'});

        this._bus = display.bus;
        this._max = brightness.max;
        this._cancellable = cancellable;
        this._sent = brightness.current;
        this._pending = null;
        this._writing = false;
        this._dragging = false;
        this._blockWrite = false;
        this._destroyed = false;
        this.connect('destroy', () => (this._destroyed = true));

        this.slider.accessible_name = `${display.name} Brightness`;
        this._setSliderValue(brightness.current);

        this.slider.connect('notify::value', () => {
            if (!this._blockWrite)
                this._queueWrite(Math.round(this.slider.value * this._max));
        });
        this.slider.connect('drag-begin', () => (this._dragging = true));
        this.slider.connect('drag-end', () => (this._dragging = false));
    }

    get bus() {
        return this._bus;
    }

    _setSliderValue(current) {
        this._blockWrite = true;
        this.slider.value = current / this._max;
        this._blockWrite = false;
    }

    _queueWrite(value) {
        this._pending = value;
        if (!this._writing)
            this._flush();
    }

    // One ddcutil process at a time; only the latest value is kept
    // while a write is in flight.
    async _flush() {
        this._writing = true;
        while (this._pending !== null) {
            const value = this._pending;
            this._pending = null;
            if (value === this._sent)
                continue;

            try {
                await ddcutil(['--bus', this._bus, 'setvcp',
                    VCP_BRIGHTNESS, `${value}`], this._cancellable);
                this._sent = value;
            } catch (e) {
                if (isCancelled(e))
                    break;
                console.warn(`Monitor brightness: ${e.message}`);
            }
        }
        this._writing = false;
    }

    // Picks up changes made with the monitor's own buttons.
    async refresh() {
        if (this._destroyed || this._writing || this._dragging)
            return;

        try {
            const brightness = parseBrightness(await ddcutil(
                ['--bus', this._bus, 'getvcp', VCP_BRIGHTNESS, '--brief'],
                this._cancellable));
            if (!brightness || this._destroyed || this._writing || this._dragging)
                return;

            this._max = brightness.max;
            this._sent = brightness.current;
            this._setSliderValue(brightness.current);
        } catch (e) {
            if (!isCancelled(e))
                console.warn(`Monitor brightness: ${e.message}`);
        }
    }
});

export class MonitorBrightness {
    enable() {
        this._cancellable = new Gio.Cancellable();
        this._items = [];
        this._generation = 0;
        this._redetectId = 0;

        // The Shell notes whether an extension has a settings page once, at
        // login. Refresh that so a prefs.js added since then opens without
        // logging out.
        const entry = Main.extensionManager.lookup(UUID);
        if (entry && !entry.hasPrefs)
            entry.hasPrefs = entry.dir.get_child('prefs.js').query_exists(null);

        // Looked up by UUID so this works after a hot reload too. Without
        // the schema the slider behaves as in "auto".
        try {
            this._settings = Extension.lookupByUUID(UUID).getSettings(SCHEMA);
            this._settings.connectObject('changed::brightness-slider',
                () => this._detect(), this);
        } catch (e) {
            this._settings = null;
            console.warn(`Monitor brightness: no settings: ${e.message}`);
        }

        Main.layoutManager.connectObject('monitors-changed',
            () => this._scheduleDetect(), this);
        Main.panel.statusArea.quickSettings?.menu.connectObject(
            'open-state-changed', (menu, isOpen) => {
                if (isOpen)
                    this._items.forEach(item => item.refresh());
            }, this);

        this._detect();
    }

    disable() {
        this._settings?.disconnectObject(this);
        this._settings = null;
        Main.layoutManager.disconnectObject(this);
        Main.panel.statusArea.quickSettings?.menu.disconnectObject(this);

        if (this._redetectId) {
            GLib.source_remove(this._redetectId);
            this._redetectId = 0;
        }

        this._cancellable.cancel();
        this._cancellable = null;
        this._generation++;
        this._clearItems();
    }

    _clearItems() {
        this._items.forEach(item => item.destroy());
        this._items = [];
    }

    _scheduleDetect() {
        if (this._redetectId)
            GLib.source_remove(this._redetectId);

        // Monitors need a moment before they answer DDC after a hotplug.
        this._redetectId = GLib.timeout_add(GLib.PRIORITY_DEFAULT,
            REDETECT_DELAY_MS, () => {
                this._redetectId = 0;
                this._detect();
                return GLib.SOURCE_REMOVE;
            });
    }

    async _detect() {
        const generation = ++this._generation;
        const cancellable = this._cancellable;
        const found = [];
        const mode = this._settings?.get_string('brightness-slider') ?? 'auto';

        try {
            const displays = mode === 'hide' ? [] : parseDetect(
                await ddcutil(['detect', '--brief'], cancellable));

            for (const display of displays) {
                if (mode === 'auto' && hasNativeBrightness(display.connector))
                    continue;

                try {
                    const brightness = parseBrightness(await ddcutil(
                        ['--bus', display.bus, 'getvcp', VCP_BRIGHTNESS,
                            '--brief'], cancellable));
                    if (brightness)
                        found.push({display, brightness});
                } catch (e) {
                    if (isCancelled(e))
                        return;
                }
            }
        } catch (e) {
            if (isCancelled(e))
                return;
            // ddcutil not installed or no access: show nothing.
            console.debug(`Monitor brightness unavailable: ${e.message}`);
        }

        if (generation !== this._generation)
            return;

        this._clearItems();

        const quickSettings = Main.panel.statusArea.quickSettings;
        if (!quickSettings)
            return;

        // Right below the built-in brightness slider; before the
        // background apps section if that can't be found.
        const builtin = quickSettings._brightness?.quickSettingsItems?.[0];
        const sibling = builtin?.get_next_sibling() ??
            quickSettings._backgroundApps?.quickSettingsItems?.at(-1) ?? null;

        for (const {display, brightness} of found) {
            const item = new MonitorBrightnessItem(
                display, brightness, cancellable);
            if (sibling)
                quickSettings.menu.insertItemBefore(item, sibling, N_COLUMNS);
            else
                quickSettings.menu.addItem(item, N_COLUMNS);
            this._items.push(item);
        }
    }
}
