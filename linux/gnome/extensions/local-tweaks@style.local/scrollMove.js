import Clutter from 'gi://Clutter';
import GLib from 'gi://GLib';
import Meta from 'gi://Meta';
import Shell from 'gi://Shell';

import {Extension} from 'resource:///org/gnome/shell/extensions/extension.js';
import * as Main from 'resource:///org/gnome/shell/ui/main.js';
import {SCROLL_TIMEOUT_TIME} from 'resource:///org/gnome/shell/ui/windowManager.js';

const UUID = 'local-tweaks@style.local';
const SCHEMA = 'org.gnome.shell.extensions.local-tweaks';

// Super + horizontal scroll moves the focused window to the neighbouring
// workspace. Loaded by extension.js.
export class ScrollMove {
    enable() {
        this._canScroll = true;
        // Looked up by UUID so this works after a hot reload too. Without
        // the schema the defaults below apply.
        try {
            this._settings = Extension.lookupByUUID(UUID).getSettings(SCHEMA);
        } catch (e) {
            this._settings = null;
            console.warn(`Scroll move: no settings: ${e.message}`);
        }
        // captured-event runs before GNOME's own stage scroll-event handler,
        // which would otherwise switch workspaces on modifier + horizontal scroll.
        this._eventId = global.stage.connect('captured-event',
            (stage, event) => this._onEvent(event));
    }

    _option(key, fallback) {
        return this._settings?.get_boolean(key) ?? fallback;
    }

    disable() {
        global.stage.disconnect(this._eventId);
        this._eventId = null;
        this._settings = null;
        if (this._timeoutId) {
            GLib.source_remove(this._timeoutId);
            this._timeoutId = null;
        }
    }

    _onEvent(event) {
        if (event.type() !== Clutter.EventType.SCROLL)
            return Clutter.EVENT_PROPAGATE;

        if ((Shell.ActionMode.NORMAL & Main.actionMode) === 0)
            return Clutter.EVENT_PROPAGATE;

        // Switched off: GNOME's own Super + scroll behaviour applies.
        if (!this._option('scroll-move-enabled', true))
            return Clutter.EVENT_PROPAGATE;

        // Same modifier GNOME uses for Super + scroll (mouse-button-modifier).
        const {compositorModifiers} = global.display;
        if (!compositorModifiers ||
            (event.get_state() & compositorModifiers) !== compositorModifiers)
            return Clutter.EVENT_PROPAGATE;

        const direction = event.get_scroll_direction();
        if (direction === Clutter.ScrollDirection.SMOOTH) {
            // Swallow the smooth half of horizontal wheel events so the app
            // under the pointer doesn't also scroll sideways.
            const [dx, dy] = event.get_scroll_delta();
            return Math.abs(dx) > Math.abs(dy)
                ? Clutter.EVENT_STOP : Clutter.EVENT_PROPAGATE;
        }

        let motion;
        if (direction === Clutter.ScrollDirection.LEFT)
            motion = Meta.MotionDirection.LEFT;
        else if (direction === Clutter.ScrollDirection.RIGHT)
            motion = Meta.MotionDirection.RIGHT;
        else
            return Clutter.EVENT_PROPAGATE;

        if (this._option('scroll-move-invert', false)) {
            motion = motion === Meta.MotionDirection.LEFT
                ? Meta.MotionDirection.RIGHT : Meta.MotionDirection.LEFT;
        }

        if (!this._canScroll)
            return Clutter.EVENT_STOP;

        const window = global.display.focus_window;
        if (window && !window.is_on_all_workspaces()) {
            const workspace = window.get_workspace().get_neighbor(motion);
            Main.wm.actionMoveWindow(window, workspace);
        }

        this._canScroll = false;
        this._timeoutId = GLib.timeout_add(GLib.PRIORITY_DEFAULT,
            SCROLL_TIMEOUT_TIME, () => {
                this._canScroll = true;
                this._timeoutId = null;
                return GLib.SOURCE_REMOVE;
            });

        return Clutter.EVENT_STOP;
    }
}
