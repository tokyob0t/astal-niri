namespace AstalNiri {

public class Message : Object {

    private static string stringify(Variant v) {
        return Json.to_string(Json.gvariant_serialize(v), false);
    }

    private static Variant variantify(string s, string? signature = null) throws Error {
        return Json.gvariant_deserialize(Json.from_string(s), signature);
    }

    public static Variant kv_number(string key, int32 value) {
        return new Variant("{sv}", key, new Variant.int32(value));
    }

    public static Variant kv_string(string key, string value) {
        return new Variant("{sv}", key, new Variant.string(value));
    }

    public static Variant kv_bool(string key, bool value) {
        return new Variant("{sv}", key, new Variant.boolean(value));
    }

    public static Variant kv_double(string key, double value) {
        return new Variant("{sv}", key, new Variant.double(value));
    }

    public static Variant kv_str_array(string key, string[] value) {
        return new Variant("{sv}", key, new Variant.strv(value));
    }

    public static Variant kv_object(string key, Variant[] key_value_pairs) {
        return new Variant("{sv}", key, new Variant.array(new VariantType("{sv}"), key_value_pairs));
    }

    //
    // Raw Messsages
    //

    public static string? send(string message) {
        IPC? ipc = null;

        try {
            ipc = IPC.connect();

            if (ipc == null)
                return null;

            var istream = ipc.send(message);
            return istream.read_line();
        } catch (Error err) {
            critical("Command error: %s", err.message);
            return err.message;
        } finally {
            if (ipc != null)
                ipc.close();
        }
    }

    public static async string? send_async(string message) {
        IPC? ipc = null;

        try {
            ipc = yield IPC.connect_async();

            if (ipc == null)
                return null;

            var istream = yield ipc.send_async(message);
            return yield istream.read_line_async();
        } catch (Error err) {
            critical("Command error: %s", err.message);
            return err.message;
        } finally {
            if (ipc != null)
                yield ipc.close_async();
        }
    }

    //
    // Generic dispatchers
    //

    public static Variant? action(string name, Variant[] fields) {
        var message = stringify(kv_object("Action", {
            kv_object(name, fields)
        }));

        var response = send(message);

        return variantify(response);
    }

    public static async Variant? action_async(string name, Variant[] fields) {
        var message = stringify(kv_object("Action", {
            kv_object(name, fields)
        }));

        var response = yield send_async(message);

        return variantify(response);
    }

    //
    // Niri Actions (used internally by domain objects)
    //

    public static async Variant? close_window_async(int? id) {
        return yield action_async("CloseWindow", { kv_number("id", id) });
    }

    public static async Variant? focus_window_async(int id) {
        return yield action_async("FocusWindow", { kv_number("id", id) });
    }

    public static async Variant? set_dynamic_cast_window_async(int? id) {
        return yield action_async("SetDynamicCastWindow", { kv_number("id", id) });
    }

    public static async Variant? toggle_window_urgent_async(int id) {
        return yield action_async("ToggleWindowUrgent", { kv_number("id", id) });
    }

    public static async Variant? move_window_to_workspace_by_id_async(int? window_id, int workspace_id, bool focus) {
        return yield action_async("MoveWindowToWorkspace", {
            kv_object("reference", { kv_number("Id", workspace_id) }),
            kv_number("window_id", window_id),
            kv_bool("focus", focus)
        });
    }

    public static async Variant? move_window_to_monitor_async(int? id, string output) {
        return yield action_async("MoveWindowToMonitor", { kv_number("id", id), kv_string("output", output) });
    }

    public static async Variant? focus_workspace_by_id_async(int workspace_id) {
        return yield action_async("FocusWorkspace", { kv_object("reference", { kv_number("Id", workspace_id) }) });
    }

    public static async Variant? set_workspace_name_by_id_async(int workspace_id, string new_name) {
        return yield action_async("SetWorkspaceName", {
            kv_object("reference", { kv_number("Id", workspace_id) }),
            kv_string("name", new_name)
        });
    }

    public static async Variant? move_workspace_to_monitor_by_id_async(string output, int workspace_id) {
        return yield action_async("MoveWorkspaceToMonitor", {
            kv_string("output", output),
            kv_object("reference", { kv_number("Id", workspace_id) })
        });
    }

    public static async Variant? set_dynamic_cast_monitor_async(string output) {
        return yield action_async("SetDynamicCastMonitor", { kv_string("output", output) });
    }

    public static async Variant? focus_monitor_async(string output) {
        return yield action_async("FocusMonitor", { kv_string("output", output) });
    }

    public static async Variant? toggle_overview_async() {
        return yield action_async("ToggleOverview", {});
    }

    public static async Variant? stop_cast_async(int? id) {
        return yield action_async("StopCast", { kv_number("session_id", id) });
    }
}

[Version (deprecated = true, deprecated_since = "0.2")]
public class msg : Message {}
}
