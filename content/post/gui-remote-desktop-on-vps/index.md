---
title: "GUI Remote Desktop on a VPS"
date: 2025-01-23T00:00:00+05:30
description: "Running a lightweight XFCE graphical desktop environment on a headless Linux VPS over VNC/SSH."
author: "Akshay Pratap Singh"
type: "post"
draft: false
categories: ["Self-Hosted & DevOps"]
series: ["Cloud & Remote Dev Environments"]
stage: "budding"
tags: ["remote-access", "vnc", "vps", "devops"]
alt: "GUI Remote Desktop on VPS"
toc: true
aliases: ["/GUI-desktop-on-vps/", "/gui-desktop-on-vps/"]
---

A practical guide to setting up a lightweight **XFCE4** desktop environment on a headless Ubuntu/Debian VPS and accessing it in your browser via **TigerVNC** and **noVNC**.

## 1. Install XFCE, TigerVNC & noVNC

Update your system packages and install the desktop environment and VNC server:

```bash
apt update && apt upgrade -y
apt install -y xfce4 xfce4-goodies tigervnc-standalone-server wget curl git dbus-x11
```

Create your VNC access password:

```bash
vncpasswd
```

Clone **noVNC** and link the proxy script:

```bash
git clone https://github.com/novnc/noVNC.git /opt/novnc
cd /opt/novnc/utils
ln -s ../novnc_proxy .
```

*(We will launch `novnc_proxy` right after starting the VNC server below.)*

---

## 2. Configure `xstartup` & Launch TigerVNC

Open `~/.vnc/xstartup`:

```bash
export DISPLAY=:1
mkdir -p ~/.vnc
nano ~/.vnc/xstartup
```

Use the following startup script to launch XFCE4 cleanly:

```sh
#!/bin/sh
unset SESSION_MANAGER
unset DBUS_SESSION_BUS_ADDRESS
x-window-manager &
[ -x /etc/vnc/xstartup ] && exec /etc/vnc/xstartup
exec /usr/bin/startxfce4
```

Make `xstartup` executable, start the VNC server, and then launch the noVNC proxy in a second terminal (or background with `&`):

```bash
chmod 755 ~/.vnc/xstartup
vncserver :1 -geometry 1535x824
/opt/novnc/utils/novnc_proxy --vnc localhost:5901
```

You can stop the session anytime with:

```bash
vncserver -kill :1
```

Once both `novnc_proxy` and `vncserver :1` are running, open port `6080` in your browser.

---

## 3. Alternative Launch Modes & X11 Forwarding

### Minimal `xterm` Fallback
If `vncserver :1` fails to initialize XFCE directly, launch a bare `xterm` session and start XFCE manually from inside the noVNC terminal:

```bash
tigervncserver -xstartup /usr/bin/xterm
# Inside the noVNC terminal:
xfce4-session --display=:1
```

To log out cleanly:

```bash
xfce4-session-logout --logout
```

### Lightweight Individual X11 Apps
If you only need standalone GUI utilities rather than a full desktop:

```bash
apt install -y x11-apps
xclock
```

### SSH X11 Forwarding
To display GUI apps directly on your local machine over SSH:

```bash
apt install -y openssh-server
# From your local client:
ssh -X user@localhost -p 2222
```

---

## 4. Running Browsers Inside Root Containers

Installing a lightweight browser such as **Falkon**:

```bash
apt install -y falkon
```

Qt/Chromium-based browsers often refuse to start inside `root` or unprivileged containers due to sandboxing. You can launch them with:

```bash
sudo env QTWEBENGINE_DISABLE_SANDBOX=1 falkon
# Or for Chromium-based binaries:
./MyApp --no-sandbox
```

For cleaner isolation, create a dedicated non-root user instead:

```bash
sudo adduser devuser
```
