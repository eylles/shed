# Why SHED?

## The Session Service Gap on Non-Systemd Systems

On distributions using `systemd`, user-level session daemons (audio servers,
portals, screen lockers, clipboard managers, polkit agents) are managed by
`systemd --user` and activated via D-Bus.

On distributions running alternative init systems (`sysvinit`, `OpenRC`,
`runit`, `s6`, `dinit`), managing per-user session daemons presents a recurring
architectural problem.
Programs designed around a managed user-session lifecycle often misbehave when
launched as fire-and-forget background jobs inside `.xinitrc` or a window
manager's autostart script.

### Case Study: PipeWire Session Lifecycle

A prominent example is **PipeWire** (`pipewire`, `pipewire-pulse`,
`wireplumber`), documented in upstream issues
[pipewire #1099](https://gitlab.freedesktop.org/pipewire/pipewire/-/issues/1099)
and
[pipewire #1135](https://gitlab.freedesktop.org/pipewire/pipewire/-/issues/1135)

* **Custom Wrapper Scripts (Gentoo):** Distributions had to ship custom launcher
  wrappers (`gentoo-pipewire-launcher`) to coordinate startup ordering and
  teardown, requiring maintainers to write a bespoke wrapper for every
  misbehaving daemon.
* **External Process Wrappers (Slackware):** Using standalone C process
  supervisors such as [daemon](https://github.com/raforg/daemon) solves basic
  backgrounding, but adds extra runtime dependencies and still lacks native
  session-level orchestration.

### Limitations of Ad-Hoc Wrappers

Both approaches fall short of dedicated user service managers (`systemd --user`,
`runit` user services, or `s6-rc` user trees) because they lack:

1. **Runtime Lifecycle Control:** No unified CLI to `start`, `stop`, `restart`,
  or send `SIGHUP` to individual session daemons without manually hunting down
  PIDs, and even then there is the need to manually run the wrappers anew to
  start a new instance.
2. **Session-Boundary Awareness:** No clean separation between core session
  leaders/components (window managers, Wayland compositors) and reloadable
  background daemons.
3. **Deterministic Teardown:** Backgrounded processes often outlive the
  graphical session or leave stale sockets/state behind after logout,
  slackware's demon program can bind to the session but still needs to have
  either elogind or a full systemd session behind to attach to.

## How SHED Solves It

`shed` takes the model of debian's enhanced `sysvinit` service management to
the user session layer without binding you to a specific init system, desktop
environment, or display protocol.

* **Init & Service-Manager Agnostic:** Works identically on `sysvinit`,
  `OpenRC`, `runit`, `s6`, `dinit`, or even `systemd` systems where you prefer
  a lightweight, D-Bus-free session supervisor.
* **No Need for logind**: `shed` can use multiple methods to gather a session id
  and it is also capable of creating an `$XDG_RUNTIME_DIR` if one did not exist,
  starting as the session leader in the shallow phase and later seating in the
  session leader tree means that shed can completely manage a session without
  the need for a logind program, elogind still being a piece of code extracted
  from systemd that many non-systemd systems have to rely upon.
* **Display-Protocol Agnostic:** Built ready to supervise X11 window managers,
  Wayland compositors (via the `shallow` -> `transient` handoff),
  [Arcan](https://github.com/letoram/arcan), `tmux` sessions,
  TTY logins, or SSH sessions.
* **Zero-Dependency POSIX `/bin/sh`:** Written in portable POSIX shell with
  standard core utilities and `awk`, making it straightforward to audit,
  maintain, and port across Linux, FreeBSD, and other Unix-like systems, in fact
  it was already ported to FreeBSD (see [PORTING.md](porting.md)).
* **Opt-In Design:** Every environment helper (`XDG_SESSION_TYPE`,
  `XDG_CURRENT_DESKTOP`, `XDG_CONFIG_HOME` user dirs, `start-stop-daemon`
  integration) is strictly opt-in via flat `KEY=val` configuration files.
