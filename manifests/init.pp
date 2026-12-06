# @summary labwc, a light stacking (floating windows) Wayland compositor, as an extra login
#   session next to the desktop the machine already has.
#
# It only adds: packages from the distribution. The labwc package brings its own login
# session (/usr/share/wayland-sessions/labwc.desktop). It never changes or removes the
# existing desktop, and it does not touch any file a package owns. Each user's
# configuration (~/.config/labwc and friends) is up to them, not this class.
#
# With ensure => absent it takes back everything it added: its packages, purged.
#
# Only core resource types (package, file): no dependency on other modules.
# Tested on Ubuntu 26.04 (resolute) with OpenVox 8.
#
# @param ensure
#   present to install, absent to take everything back.
#
# @example
#   include labwc
class labwc (
  Enum['present', 'absent'] $ensure = 'present',
) {
  if $facts['os']['family'] != 'Debian' {
    fail("labwc: only Debian and Ubuntu are supported, not ${facts['os']['name']}")
  }

  # absent purges exactly this list: it must not include anything the machine had before.
  $packages = [
    'labwc',
    # bar and dock, terminal, launcher, font
    'waybar', 'foot', 'fuzzel', 'fonts-jetbrains-mono',
    # what is useful, one click away: network, wifi and VPN (nm-applet) and bluetooth
    # (blueman) in the tray, quick settings with notifications (swaync), sound mixer
    'network-manager-applet', 'blueman', 'sway-notification-center', 'pavucontrol',
    # screen sharing, background, lock, idle, outputs and their power
    'xdg-desktop-portal-wlr', 'swaybg', 'swaylock', 'swayidle', 'wlr-randr', 'wlopm',
    # screenshots: pick an area and copy to the clipboard (grim is often there already: left out)
    'slurp', 'wl-clipboard',
  ]

  if $ensure == 'present' {
    package { $packages:
      ensure          => installed,
      install_options => ['--no-install-recommends'],
    }

    # Ubuntu's waybar, swaync and foot packages enable their user services for every
    # graphical session, GNOME included. labwc starts its bar and notifications from its
    # own autostart, so these would fail under GNOME and double up under labwc.
    $wants = '/etc/systemd/user/graphical-session.target.wants'
    file { ["${wants}/waybar.service", "${wants}/swaync.service",
            "${wants}/foot-server.service", "${wants}/foot-server.socket"]:
      ensure  => absent,
      require => Package[$packages],
    }
  } else {
    package { $packages:
      ensure => purged,
    }
  }
}
