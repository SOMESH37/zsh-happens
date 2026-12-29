import Adw from 'gi://Adw';
import Gio from 'gi://Gio';
import Gtk from 'gi://Gtk';

import {ExtensionPreferences} from 'resource:///org/gnome/Shell/Extensions/js/extensions/prefs.js';

const SCHEMA = 'org.gnome.shell.extensions.local-tweaks';

const SLIDER_MODES = [
    ['auto', 'Auto'],
    ['show', 'Show'],
    ['hide', 'Hide'],
];

export default class LocalTweaksPrefs extends ExtensionPreferences {
    fillPreferencesWindow(window) {
        const settings = this.getSettings(SCHEMA);
        const page = new Adw.PreferencesPage();
        window.add(page);

        const brightness = new Adw.PreferencesGroup({
            title: 'Monitor brightness',
            description: 'Needs ddcutil and a monitor that supports DDC/CI.',
        });
        page.add(brightness);

        const sliderRow = new Adw.ComboRow({
            title: 'Show brightness slider',
            subtitle: 'Auto hides it for monitors GNOME already controls, ' +
                'such as when HDR is on',
            model: Gtk.StringList.new(SLIDER_MODES.map(([, label]) => label)),
        });
        const syncSliderRow = () => {
            const mode = settings.get_string('brightness-slider');
            const index = SLIDER_MODES.findIndex(([id]) => id === mode);
            sliderRow.selected = Math.max(index, 0);
        };
        syncSliderRow();
        settings.connect('changed::brightness-slider', syncSliderRow);
        sliderRow.connect('notify::selected', () => {
            const [mode] = SLIDER_MODES[sliderRow.selected];
            if (settings.get_string('brightness-slider') !== mode)
                settings.set_string('brightness-slider', mode);
        });
        brightness.add(sliderRow);

        const scroll = new Adw.PreferencesGroup({
            title: 'Move window with the scroll wheel',
        });
        page.add(scroll);

        const enabledRow = new Adw.SwitchRow({
            title: 'Super + horizontal scroll moves window',
            subtitle: 'Moves the focused window to the workspace on the ' +
                'left or right',
        });
        settings.bind('scroll-move-enabled', enabledRow, 'active',
            Gio.SettingsBindFlags.DEFAULT);
        scroll.add(enabledRow);

        const invertRow = new Adw.SwitchRow({
            title: 'Reverse direction',
        });
        settings.bind('scroll-move-invert', invertRow, 'active',
            Gio.SettingsBindFlags.DEFAULT);
        scroll.add(invertRow);

        // Only matters while the feature is on.
        settings.bind('scroll-move-enabled', invertRow, 'sensitive',
            Gio.SettingsBindFlags.GET);
    }
}
