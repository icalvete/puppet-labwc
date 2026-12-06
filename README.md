# puppet-labwc

[labwc](https://labwc.github.io), a light stacking (floating windows) Wayland compositor in
the spirit of Openbox, as an extra login session next to the desktop a machine already
has. Packages come from the distribution.

It only adds. The existing desktop (GNOME, for instance) stays as it is and stays the
default session: you pick labwc at the login screen when you want it.

## What it does

| Parameter | Default | What |
|---|---|---|
| `ensure` | `present` | `absent` takes back everything this class added. |

Packages, all with `--no-install-recommends`:

- labwc, which brings its own login session (`/usr/share/wayland-sessions/labwc.desktop`);
- waybar (bar and dock), foot (terminal), fuzzel (launcher), fonts-jetbrains-mono;
- what is useful one click away: network-manager-applet (network, wifi and VPN in the
  tray), blueman (bluetooth), sway-notification-center (quick settings and notifications)
  and pavucontrol (sound);
- xdg-desktop-portal-wlr (screen sharing), swaybg, swaylock, swayidle, wlr-randr and wlopm
  (turn outputs off when idle);
- slurp and wl-clipboard, for screenshots of an area and to the clipboard. grim is left out:
  Ubuntu's desktop often has it already, and absent would purge it.

`ensure => absent` purges exactly that list, so it must not include anything the machine
had before.

Ubuntu's waybar, swaync and foot packages enable their user services for every graphical
session, GNOME included. This class turns that off (it removes those links from
`/etc/systemd/user/graphical-session.target.wants`): labwc starts its bar and
notifications from its own autostart, and under GNOME they would only fail or double up.

blueman's `/etc/xdg/autostart/blueman.desktop` has no `NotShowIn`, so its tray applet also
starts under GNOME. The file belongs to the package and this class leaves it alone; hide it
per user with a `~/.config/autostart/blueman.desktop` that says `Hidden=true`.

## Taking it back

```puppet
class { 'labwc':
  ensure => absent,
}
```

Apply once: the packages are purged. Then remove the class from the node. Dependencies apt
pulled in are left as automatic; `apt autoremove --purge` takes them.

## What it leaves to the user

The configuration in their home (`~/.config/labwc`, `~/.config/waybar`…), and which
session the login screen remembers for them.
