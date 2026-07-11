namespace AstalNiri {
/**
 * Helper class for IPC.
 */

internal class IPC {
    private SocketConnection conn;
    private DataInputStream istream;
    private DataOutputStream ostream;
    public signal void event_stream(string event_type, Json.Object payload);

    private IPC(SocketConnection _conn) {
        conn = _conn;
        istream = new DataInputStream(conn.input_stream);
        ostream = new DataOutputStream(conn.output_stream);
    }

    public async void watch() {
        try {
            var _istream = yield send_async("\"EventStream\"");
            yield _istream.read_line_async();
            stream.begin();
        } catch (Error err) {
            critical(err.message);
        }
    }

    public async void stream() throws Error {
        while (true) {
            var ev = Json.from_string(yield istream.read_line_async());
            var obj = ev.get_object();

            if (obj == null || obj.get_size() != 1U)
                continue;

            var event_type = obj.get_members().data;
            var payload = ev.get_object().get_object_member(event_type);

            event_stream(event_type, payload);
        }
    }

    public static IPC? connect() {
        string? NIRI_SOCKET = Environment.get_variable("NIRI_SOCKET");

        if (NIRI_SOCKET == null || NIRI_SOCKET == "")
            critical ("Niri is not running");

        try {
            var conn = new SocketClient().connect(
                new UnixSocketAddress(NIRI_SOCKET)
            );

            return new IPC (conn);
        } catch (Error err) {
            critical ("%s", err.message);
            return null;
        }
    }

    public async static IPC? connect_async() {
        string? NIRI_SOCKET = Environment.get_variable("NIRI_SOCKET");

        if (NIRI_SOCKET == null || NIRI_SOCKET == "")
            critical ("Niri is not running");

        try {
            var conn = yield new SocketClient().connect_async(
                new UnixSocketAddress(NIRI_SOCKET)
            );

            return new IPC(conn);
        } catch (Error err) {
            critical ("%s", err.message);
            return null;
        }
    }


    public DataInputStream send(string message) throws Error {
        ostream.put_string(message);
        ostream.put_string("\n");
        ostream.flush();

        return istream;
    }

    public async DataInputStream send_async(string message) throws Error {
        ostream.put_string(message);
        ostream.put_string("\n");
        yield ostream.flush_async();

        return istream;
    }


    public void close() {
        try {
            conn.close();
        } catch (Error err) {
            critical("%s", err.message);
        }
    }

    public async void close_async() {
        try {
            yield conn.close_async(Priority.DEFAULT);
        } catch (Error err) {
            critical("%s", err.message);
        }
    }
}
}
