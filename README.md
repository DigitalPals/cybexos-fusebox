# Fusebox

A Cybex OS menu bar plugin that watches a [Fusebox](https://github.com/DigitalPals/Fusebox)
server. The bar shows the Fusebox mark and one live figure (recent sessions by
default), with a dot when something needs attention. A click opens the
dashboard: faults first, the last hour of load, every account with its quota
meters and breaker, connected clients and budgets, and the latest requests.

This was the built-in **Fusebox** widget of Cybex OS until 2026-11. It now
lives here so it can be updated on its own.

## Install

```sh
cybex plugin add https://github.com/DigitalPals/cybexos-fusebox
```

Then turn it on in **Settings → Plugins** (or `cybex plugin enable
digitalpals.fusebox`). The bar shows **Set up** until it is connected: click
it and enter the server's address and its management key.

## Requirements

- A Fusebox server with a management key (`management-key` in its config).
- `python3` 3.9 or newer on the shell's `PATH`, with the `websockets` package
  for live updates. Cybex OS's shell has both. Without `websockets` the
  dashboard says so and shows nothing live.
- `xdg-open` for **Dashboard ↗**, and `notify-send` if fault notifications are
  on.

## Settings

Settings → Bar & Control Center → Fusebox lists every option except the key.
The dashboard's **Server** link edits the address and key.

| Key | Default | Meaning |
| --- | --- | --- |
| `url` | empty | The address of Fusebox's dashboard, e.g. `https://fusebox.example.ts.net`. |
| `metric` | `sessions` | Menu bar figure: `sessions`, `serving`, `rpm`, `faults` or `clients`. |
| `quotaDisplay` | `used` | Quota meters show the share `used` or `remaining`. |
| `hideEmails` | `true` | Accounts read as provider and number; client names and addresses are hidden. |
| `notify` | `false` | A desktop notification when an account trips (not for rate limits). |

The bar's dot is amber for a fault that clears by itself or a banked reset
that needs review, and red for one that fails requests, a rejected key, a
lockout or a connection lost for more than half a minute. Right-click the
widget to reconnect. Diagnostics over IPC (counts and states only):

```sh
omarchy-shell digitalpals.fusebox status
omarchy-shell digitalpals.fusebox refresh
```

## Privacy and security

- **The management key** is never a setting and never in `plugins.json`,
  arguments, URLs or logs. The setup form sends it over stdin to
  `scripts/fusebox.py`, which keeps it in
  `~/.config/cybexos/fusebox/management.key` (mode 0600, refused if it is not a
  private file you own) and sends it only in an `Authorization` header to the
  configured server. **Forget key** deletes the file.
- After a rejected key the widget does not try it again (Fusebox locks a
  computer out after five wrong keys); it waits for a new key, or an hour.
- Only allowlisted fields reach the shell. Fusebox's overview and settings
  also carry client API keys, paths and secrets; the helper drops them.
- Redirects are refused, so the key cannot be forwarded to another host.
  HTTPS certificates are verified.
- Breaker switches, priorities and banked resets act on the server. A banked
  reset is spent only from its confirmation in the dashboard, never by IPC or
  a retry.
- Dismissed faults are kept in `~/.local/state/cybexos/shell/fusebox.json`.
- One connection serves every monitor. It runs only while the widget is on a
  bar; disabling the plugin stops it.

## Differences from the built-in widget

- The dashboard opens as a plugin card under the widget instead of Cybex OS's
  own popout, and the widget has a fixed width (change it with
  `cybex plugin enable digitalpals.fusebox --width 120`).
- The server address and key are entered in the dashboard; the settings
  dialog has no secret field. **Settings** in its footer opens Cybex OS
  Settings on the Bar page, not straight at this widget.
- Text is English only; the built-in's Dutch translation is not included.
- The IPC target is `digitalpals.fusebox` (was `fusebox`), and
  `cybexos-runtime ipc popouts open fusebox` no longer opens it.
- The built-in's settings are not carried over: enter the server address
  again. The saved key and dismissed faults are kept, at the same paths.
- The menu bar mark does not brighten on hover.

## Development

`./tests/run` runs the JavaScript helper and source tests (`node --test`) and
the helper script's tests (`python3 -m unittest`). They need Node 18+ and
Python 3.9+; the live-stream tests also need `websockets` and are skipped
without it. Nothing from Cybex OS is required.

## License

MIT, see [LICENSE](LICENSE). Tabler icons: MIT, see
[assets/tabler/LICENSE](assets/tabler/LICENSE). The provider marks in
`assets/brands/` are trademarks of their owners and are used only to identify
their services.
