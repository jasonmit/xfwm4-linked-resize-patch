# Xfwm4 linked-resize setup for coding agents

1. Confirm the target desktop runs Xfce on X11 and the user wants the
   Xfwm4 version pinned in `build.sh`.
2. Follow the [build instructions](README.md#build-on-ubuntu). Ask before
   installing system dependencies. Run `build.sh` as the regular user and
   verify the installed binary with `--version`.
3. For Xephyr tests, export a temporary `XDG_CONFIG_HOME` before launching
   `dbus-run-session`, so it also applies to D-Bus-activated `xfconfd`.
   Use the nested display and verify live Xfce settings didn't change.
4. Ask before [switching the live session](README.md#try-it) or
   [enabling the build at login](README.md#use-it-at-login-optional). Use
   the actual install path. Record the old login setting before changing
   it, and verify the running executable after a live switch.
5. Offer the [Super+Arrow snap shortcuts](README.md#snap-shortcuts-optional).
   Check for conflicts and ask before changing existing bindings.

Report the install path, what passed, and where the build is active.
Include the relevant rollback instructions.
