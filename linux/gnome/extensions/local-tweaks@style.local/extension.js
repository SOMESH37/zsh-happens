// Thin loader. The real code lives in the feature modules below, which are
// re-imported from disk on every enable(), so edits can be picked up without
// logging out:
//
//     ./reload.sh
//
// Changes to this file itself (or metadata.json) still need a new login.

import GLib from 'gi://GLib';

import {Extension} from 'resource:///org/gnome/shell/extensions/extension.js';

const FEATURES = [
    ['scrollMove.js', 'ScrollMove'],
    ['monitorBrightness.js', 'MonitorBrightness'],
];

export default class LocalTweaksExtension extends Extension {
    enable() {
        this._features = [];
        const generation = this._generation = (this._generation ?? 0) + 1;
        // A new query string makes GJS load the file again instead of
        // returning the cached module.
        const stamp = GLib.get_monotonic_time();

        for (const [file, className] of FEATURES) {
            // Each feature loads on its own so one failing can't take the
            // other down.
            import(`./${file}?v=${stamp}`).then(module => {
                // Disabled (or re-enabled) while the import was in flight.
                if (generation !== this._generation)
                    return;

                const feature = new module[className]();
                feature.enable();
                this._features.push(feature);
            }).catch(e => console.error(`${this.uuid}: ${file}:`, e));
        }
    }

    disable() {
        this._generation++;
        for (const feature of this._features) {
            try {
                feature.disable();
            } catch (e) {
                console.error(e);
            }
        }
        this._features = [];
    }
}
