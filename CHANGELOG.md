# Changelog

## 1.0.1 — 2026-11-25

- Saving settings keeps working after a monitor goes away: the shared state
  kept only the last output's save path, which could be the widget that left.

## 1.0.0 — 2026-11-24

- First release as a plugin, moved out of Cybex OS, where it was the built-in
  Fusebox widget (Cybex OS commit `4665bfd6`).
- Server address and management key are entered in the dashboard;
  **Settings** opens Cybex OS Settings.
- The dashboard is split into one file per part.
- Right-click the widget to reconnect.
- IPC target renamed to `digitalpals.fusebox`.
- Keeps the built-in's key file and dismissed-fault state.
