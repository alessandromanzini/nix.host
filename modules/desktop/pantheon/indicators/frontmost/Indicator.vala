/*
 * The focused app's name at the left of the panel, with a menu of its actions,
 * like the app menu in the macOS menu bar.
 *
 * Gala tells us which app has focus through its DesktopIntegration D-Bus
 * interface. The FocusedAppChanged signal, GetFocusedApp and QuitApp come from
 * this repo's Gala patch; ShowWindowsFor is upstream.
 */

namespace Frontmost {
    [DBus (name = "org.pantheon.gala.DesktopIntegration")]
    interface Gala : Object {
        public signal void focused_app_changed (string app_id, string name);
        public abstract async void get_focused_app (out string app_id, out string name) throws Error;
        public abstract async void quit_app (string app_id) throws Error;
        public abstract async void show_windows_for (string app_id) throws Error;
    }

    public class Indicator : Wingpanel.Indicator {
        private Gtk.Label label;
        private Gtk.Box menu;
        private Gala? gala = null;

        private string app_id = "";
        private string app_name = "";
        private DesktopAppInfo? app_info = null;

        public Indicator () {
            // The code name places an indicator. This one is reserved for the
            // left edge, which the removed Applications menu used to hold.
            Object (code_name: Wingpanel.Indicator.APP_LAUNCHER);
        }

        // macOS-style menu: compact rows inset from the edge, a rounded
        // highlight in the selection colour, hairline separators. Scoped to
        // this indicator's own classes, so the rest of the panel is untouched.
        private const string CSS = """
            .frontmost-menu {
                padding: 5px;
                min-width: 220px;
            }

            .frontmost-item {
                min-height: 22px;
                padding: 2px 10px;
                border: none;
                border-radius: 6px;
                background: none;
                box-shadow: none;
            }

            .frontmost-item:hover,
            .frontmost-item:focus {
                background-color: @theme_selected_bg_color;
            }

            .frontmost-item:hover label,
            .frontmost-item:focus label {
                color: @theme_selected_fg_color;
            }

            .frontmost-separator {
                min-height: 1px;
                margin: 5px 10px;
                background-color: alpha(@theme_fg_color, 0.12);
            }
        """;

        construct {
            var provider = new Gtk.CssProvider ();
            try {
                provider.load_from_data (CSS);
                Gtk.StyleContext.add_provider_for_screen (
                    Gdk.Screen.get_default (), provider, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION
                );
            } catch (Error e) {
                warning ("Can't load the menu's style: %s", e.message);
            }

            label = new Gtk.Label (null) {
                use_markup = true,
            };

            menu = new Gtk.Box (Gtk.Orientation.VERTICAL, 0);
            menu.get_style_context ().add_class ("frontmost-menu");

            connect_to_gala.begin ();
        }

        private async void connect_to_gala () {
            try {
                gala = yield Bus.get_proxy<Gala> (
                    BusType.SESSION,
                    "org.pantheon.gala",
                    "/org/pantheon/gala/DesktopInterface"
                );
                gala.focused_app_changed.connect (show_app);

                string id, name;
                yield gala.get_focused_app (out id, out name);
                show_app (id, name);
            } catch (Error e) {
                warning ("Can't reach Gala: %s", e.message);
            }
        }

        private void show_app (string id, string name) {
            app_id = id;
            // Apps without a .desktop file get an id Gala makes up, and the
            // window's class as their name.
            app_info = id.has_suffix (".desktop") ? new DesktopAppInfo (id) : null;
            app_name = app_info != null ? app_info.get_name () : name;

            label.label = "<b>%s</b>".printf (Markup.escape_text (app_name));
            visible = app_name != "";
        }

        public override Gtk.Widget get_display_widget () {
            return label;
        }

        public override Gtk.Widget? get_widget () {
            return menu;
        }

        // The menu is rebuilt each time it opens, for whichever app has focus.
        public override void opened () {
            menu.foreach ((child) => child.destroy ());

            if (app_info != null) {
                foreach (unowned var action in app_info.list_actions ()) {
                    add_item (app_info.get_action_name (action), () => {
                        app_info.launch_action (action, Gdk.Display.get_default ().get_app_launch_context ());
                    });
                }

                if (app_info.list_actions ().length > 0) {
                    add_separator ();
                }

                // Gala only finds apps with a .desktop file here.
                add_item ("Show All Windows", () => gala.show_windows_for.begin (app_id));
                add_separator ();
            }

            add_item ("Quit %s".printf (app_name), () => gala.quit_app.begin (app_id));
            menu.show_all ();
        }

        public override void closed () {
        }

        private delegate void Activate ();

        private void add_item (string text, owned Activate activate) {
            var item = new Gtk.Button () {
                child = new Gtk.Label (text) {
                    xalign = 0,
                },
                relief = Gtk.ReliefStyle.NONE,
            };
            item.get_style_context ().add_class ("frontmost-item");
            item.clicked.connect (() => {
                close ();
                activate ();
            });
            menu.add (item);
        }

        private void add_separator () {
            var separator = new Gtk.Separator (Gtk.Orientation.HORIZONTAL);
            separator.get_style_context ().add_class ("frontmost-separator");
            menu.add (separator);
        }
    }
}

public Wingpanel.Indicator? get_indicator (Module module, Wingpanel.IndicatorManager.ServerType server_type) {
    // Only in a user's session, not on the login screen.
    if (server_type != Wingpanel.IndicatorManager.ServerType.SESSION) {
        return null;
    }

    return new Frontmost.Indicator ();
}