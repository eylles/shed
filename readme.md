# SHED

**Session sHell Execution Daemon** — an init-agnostic session leader and user
service manager written in portable POSIX `/bin/sh`.

<p align="center">
<a href="https://github.com/eylles/shed" alt="GitHub"><img src="https://img.shields.io/badge/Github-2B3137?style=for-the-badge&logo=Github&logoColor=FFFFFF"></a>
<a href="https://gitlab.com/eylles/shed" alt="GitLab"><img src="https://img.shields.io/badge/Gitlab-380D75?style=for-the-badge&logo=Gitlab"></a>
<a href="https://codeberg.org/eylles/shed" alt="CodeBerg"><img src="https://img.shields.io/badge/Codeberg-2185D0?style=for-the-badge&logo=codeberg&logoColor=F2F8FC"></a>
<a href="https://git.devuan.org/eylles/shed" alt="Devuan"><img src="https://img.shields.io/badge/Devuan-6A6578?style=for-the-badge&logo=devuan&logoColor=F2F2F2"></a>
<br>
<br>
<a href="./LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0--or--later-green.svg"></a>
<a href="https://liberapay.com/eylles/donate"><img alt="Donate using Liberapay" src="https://img.shields.io/liberapay/receives/eylles.svg?logo=liberapay"></a>
<a href="https://liberapay.com/eylles/donate"><img alt="Donate using Liberapay" src="https://img.shields.io/liberapay/patrons/eylles.svg?logo=liberapay"></a>
</p>

Community & development threads:
<p align="center">
<a href="https://dev1galaxy.org/viewtopic.php?id=5160"><img src="https://img.shields.io/badge/devuan%20forum-00509F?style=for-the-badge"></a>
<a href="https://forum.artixlinux.org/index.php/topic,4410.new.html"><img src="https://img.shields.io/badge/artix%20forum-07A1CD?style=for-the-badge"></a>
<a href="https://devuanusers.com/thread-shed-init-independient-agnostic-user-services--42"><img src="https://img.shields.io/badge/devuan%20users%20forum-800080?style=for-the-badge"></a>
</p>

## Overview

`shed` replaces desktop-coupled session managers (`xfce4-session`, `lxsession`,
`gnome-session`) and fragile `.xinitrc` backgrounding chains with a clean,
declarative user session supervisor.

It bootstraps your XDG session environment, manages long-running user daemons
(`pipewire`, `wireplumber`, `picom`, `polkit`, screen lockers, clipboard
managers), and tears everything down cleanly on logout—without requiring
`systemd --user`, D-Bus activation, or a specific display server.

This program is something that should have been written 10, 15 maybe even 20
years ago by someone much smarter but it was only when i could no longer bear
the situation of there being no generic program with the capabilites of shed
that i forced myself into writing it.

### Key Architectural Highlights

* **Zero-Dependency POSIX `/bin/sh`:** Runs cleanly on `dash`, `busybox ash`, or
  `bash` using only standard core utilities (`awk`, `mkfifo`, `kill`, `date`).
* **Native X11 & Wayland Support (`shallow` → `transient`):** Bootstraps session
  variables (`XDG_RUNTIME_DIR`, `XDG_SESSION_ID`) and hands off the
  session-leader PID via `exec` to a `transient` wrapper (such as `sway` or
  `tmux`), which then spawns the persistent `shed` supervisor as its child.
* **Event-Driven Atomic IPC:** Uses a background FIFO reader that atomically
  renames action queues (`mv queue queue.N.work`) and nudges the main loop via
  `SIGUSR1`—eliminating polling, busy-waits, and partial-read race conditions.
* **Components vs. Services Separation:** Core session processes (`components/`,
  such as your window manager) are shielded from bulk service restarts (`shedc
  restart all`) and live daemon reloads (`shedc reload`).
* **Zero-Downtime Hot-Reloads:** `shedc reload` re-executes `shed` in-place
  under the exact same PID while preserving active session state and running
  daemons.
* **Multi-Session Profiles (`SHED_SESSION`):** Run isolated configurations side
  by side (e.g., `shed shed_awesome` for X11 and `shed shed_sway` for Wayland).

## Why SHED?

| Feature | `.xinitrc` / Shell Scripts | `turnstile` | `systemd --user` | `shed` |
| :--- | :--- | :--- | :--- | :--- |
| **Init / Service-Manager Agnostic** | Yes | Partial (requires `runit`/`s6`/`dinit`/`openrc`) | No (`systemd` only) | **Yes (100% init-independent)** |
| **D-Bus Required** | No | Often paired with `dbus` | Mandatory | **No (Zero D-Bus dependency)** |
| **Runtime Service Control (`start`/`stop`/`hup`)** | No | Via underlying service supervisor | Yes (`systemctl --user`) | **Yes (`shedc`)** |
| **Wayland & X11 Session Handoff** | Manual | Yes | Yes | **Built-in (`shallow` → `transient`)** |
| **Service Definition Format** | Ad-hoc shell | Supervisor-specific run scripts | INI unit files | **Flat `KEY=val` text files** |

> For a deeper breakdown of the non-systemd user-service problem (such as
PipeWire session lifecycle issues), see [Why SHED?](docs/why_shed.md).

## Dependencies & Installation

### dependencies

- posix compatible `/bin/sh` shell interpreter (`dash`, `busybox ash`, `bash`)
- posix compliant unix utilities (awk, date, kill, mkdir, mkfifo, cat, stat)

### portability

Built primarily on Linux, with OS abstraction wrappers for FreeBSD and other
Unix-like systems

For details check [PORTING](docs/porting.md)

### Quick start

```sh
git clone https://github.com/eylles/shed
cd shed

# Review installation paths in config.mk (defaults to /usr/local)
make
make install
make install-examples
make install-completions
```

Complete X11 (shed_awesome) and Wayland (shed_sway) reference configurations
along with `/usr/share/xsessions` and `/usr/share/wayland-sessions` `.desktop`
entries are installed to `$(PREFIX)/share/doc/shed/examples`

you can figure out the rest, i believe in you!


## ROADMAP

Completed milestones and planned features [Roadmap](docs/roadmap.md)

## Contributing

For issue reporting, PR conventions and AI disclosure check the
[CONTRIBUTING](CONTRIBUTING.md) guidelines.

## Documentation

Additional documentation.

[how it works](docs/how_it_works.md) - session life cycle, service properties
  and session setting.
[architecture](docs/architecture.md) - `shallow` and `transient` execution
  phases, session flow.
[internals](docs/internals.md) - env var propagation and runtime invariants
  chart.


## use the latest release

As of release v0.3.0 there is no reason whatsoever to use older releases, the
master branch is where development happens, i try to keep it stable but read the
commit history and know why you want to use the master branch rather than a
release, always mention if you are using a release tag or the master branch at
some commit before opening issues.

# LICENSE

All files in the repo are licensed under GPLv3.0 or later
