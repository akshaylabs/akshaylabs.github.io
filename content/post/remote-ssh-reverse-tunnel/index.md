---
title: "Non-Interactive Remote SSH Access"
date: 2025-01-20T14:00:00+05:30
description: "Setting up passwordless, non-interactive SSH access and reverse tunnels for remote servers behind NAT."
author: "Akshay Pratap Singh"
type: "post"
draft: false
categories: ["Self-Hosted & DevOps"]
series: ["Cloud & Remote Dev Environments"]
stage: "budding"
tags: ["ssh", "tunneling", "gsocket", "code-server", "remote-access", "linux", "devops"]
alt: "Remote SSH terminal banner"
toc: true
aliases: ["/non_intractive_server _access/"]
---

Notes and working commands for exposing SSH and `code-server` on remote machines behind NAT or restricted container networks.

## 1. OpenSSH Server Setup

Install OpenSSH and configure a custom listening port (e.g. `8081`) in `/etc/ssh/sshd_config`:

```bash
sudo apt-get update && sudo apt-get install -y openssh-server
sudo nano /etc/ssh/sshd_config
```

---

## 2. Gsocket (NAT-Bypass Relay)

`gsocket` relays encrypted TCP connections without requiring open firewall ports or public IPs.

```bash
curl -sSL https://gsocket.io/install.sh | bash
```

If building from source:

```bash
cd gsocket && ./install.sh && make install
```

**On the server** (use `-D` for daemon foreground mode so `sshd` accepts multiple sessions; enter a shared `PASS_KEY` when prompted):

```bash
gsocket /usr/sbin/sshd -D
```

**On the client:**

```bash
gsocket -s PASS_KEY ssh root@gsocket -p 8081
```

---

## 3. Code-Server with Ngrok & Cloudflared

### Installing `code-server`

> **Security Note:** Replace `--auth none` with `--auth password` (or set `$PASSWORD`) whenever exposing `code-server` on any public tunnel URL.

```bash
curl -fsSL https://code-server.dev/install.sh | sh
code-server --bind-addr 0.0.0.0:7860 --auth password
```

### Option A: Ngrok

```bash
curl -fsSL -o ngrok.zip \
  https://bin.equinox.io/c/4VmDzA7iaHb/ngrok-stable-linux-amd64.zip
unzip ngrok.zip
chmod +x ngrok

# HTTP tunnel for code-server
code-server --bind-addr 0.0.0.0:7860 --auth password &
./ngrok http 7860

# Or raw TCP forwarding for SSH
./ngrok tcp 8081
```

### Option B: Cloudflared (Argo Tunnel)

```bash
apt-get install -y wget
wget -q https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64.deb
dpkg -i cloudflared-linux-amd64.deb
cloudflared --version
```

Launch `code-server` and expose it over a quick Cloudflare tunnel:

```bash
code-server --bind-addr 0.0.0.0:7860 --auth password &
cloudflared tunnel --url http://localhost:7860
```

To keep `cloudflared` running in the background:

```bash
nohup cloudflared tunnel --url http://localhost:8081 > cloudflared.log 2>&1 &
```

---

## 4. Socat Port Forwarding & Reverse SSH Tunnels

### Local Port Forwarding with `socat`

```bash
apt install -y socat
socat TCP-LISTEN:2222,fork TCP:localhost:8081
```

### Localtunnel & Reverse SSH

```bash
npm install -g localtunnel
lt --port 8081
```

If forwarding via an intermediate remote host with a public IP:

```bash
# On the NATed server:
ssh -R 8081:localhost:8081 username@remote-server-ip

# From the client:
ssh -p 8081 username@remote-server-ip
```

---

## 5. Additional Tunneling Tools

- **[Bore](https://github.com/ekzhang/bore)** — lightweight Rust TCP tunnel (`cargo install bore-cli && bore local 8000 --to bore.pub`, or self-hosted via `bore server --secret my_secret_string`).
- **[Expose.sh](https://github.com/exposesh)**
- **[Telebit](https://telebit.cloud/)**
- **[Awesome Tunneling](https://github.com/anderspitman/awesome-tunneling)**
