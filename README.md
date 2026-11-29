# Linked resize for Xfwm4

I adjust window splits throughout the day, and resizing each window
separately gets old.  This patch lets me drag the shared edge to resize both
windows and snap a replacement into the gap when one closes.

Targets Xfwm4 **4.20.0** on **X11**.  Tested on Ubuntu 26.04 with Xfce.

![Brave windows resize side by side and top to bottom.  A replacement window snaps into the gap left by a closed window.](assets/linked-resize-both-directions.gif)

## Build on Ubuntu

```sh
sudo apt install build-essential pkg-config gettext curl bzip2 patch \
  libgtk-3-dev libxfce4ui-2-dev libxfconf-0-dev libwnck-3-dev \
  libxinerama-dev libxres-dev libxdamage-dev libxcomposite-dev \
  libxpresent-dev libxrandr-dev libepoxy-dev libstartup-notification0-dev
./build.sh
```

`build.sh` checks the official tarball's SHA-256, applies the patch, runs
`make check`, and installs to `~/.local/opt/xfwm4-linked-resize-4.20.0`.
To install elsewhere, pass the absolute path of a new directory.

Building manually?
Apply the [standalone patch](patches/xfwm4-4.20.0-linked-resize.patch)
with `patch --fuzz=0 -p1` from the root of the extracted
[4.20.0 tarball](https://archive.xfce.org/src/xfce/xfwm4/4.20/xfwm4-4.20.0.tar.bz2),
then configure and build as usual.

## Try it

`build.sh` installs the binary.  Run this command from your Xfce X11 session
to switch window managers for the current session.
It doesn't configure future logins.

```sh
nohup "$HOME/.local/opt/xfwm4-linked-resize-4.20.0/bin/xfwm4" --replace \
  >"$HOME/.cache/xfwm4-linked-resize.log" 2>&1 </dev/null &
```

Snap two windows left/right or top/bottom on the same monitor, then left-drag
their shared edge.  The bar uses the GTK selection color and stops at either
window's size limit.  **Escape** cancels the drag.

Move or close one window in a resized pair, then snap a replacement to
that side to keep the split.
If it can't fit, Xfwm4 uses the usual 50/50 snap.

Re-snap windows that were tiled before switching builds.
Linked resize requires full-height left/right or full-width top/bottom
tiles and live resizing (turn off **Hide content of windows when resizing**).
Quarter tiles keep their usual behavior.
Windows with aspect-ratio constraints or multi-pixel size increments along
the resize axis resize independently.

To switch back to Ubuntu's build:

```sh
nohup /usr/bin/xfwm4 --replace \
  >"$HOME/.cache/xfwm4-rollback.log" 2>&1 </dev/null &
```

APT updates Ubuntu's binary separately.  To pick up new Xfwm4 fixes, rebuild
with a patch tested against the newer source.

## Snap shortcuts (optional)

In **Settings → Window Manager → Keyboard**, assign **Super+Arrow** to
the matching **Tile window** action for each direction.
If **Super+Up** already runs **Fill Window**, move Fill Window to
**Super+Shift+Up** first.

## Use it at login (optional)

After trying the build, set it as Xfce's default window manager for new X11
sessions:

```sh
xfconf-query -c xfce4-session -p /sessions/Failsafe/Client0_Command \
  -a -t string -s "$HOME/.local/opt/xfwm4-linked-resize-4.20.0/bin/xfwm4"
```

Use your actual install path if you chose a different prefix.
A saved Xfce session can override this default.  If it does, clear the saved
session in **Settings → Session and Startup → Saved Sessions**, then log out
without saving the session and log back in.

To restore the distro default for future logins, run this before removing
the patched build:

```sh
xfconf-query -c xfce4-session -p /sessions/Failsafe/Client0_Command -r
```

## Install with a coding agent

> Follow [AGENT_SETUP.md](https://github.com/jasonmit/xfwm4-linked-resize-patch/blob/main/AGENT_SETUP.md) to help me build and try this patch on my Xfce desktop.

[Upstream feature request](https://gitlab.xfce.org/xfce/xfwm4/-/issues/386) ·
[Xfwm4 source](https://gitlab.xfce.org/xfce/xfwm4) · [License](COPYING)
