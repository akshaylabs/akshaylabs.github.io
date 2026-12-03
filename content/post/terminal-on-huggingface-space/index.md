---
title: "SSH & Remote Shell on Hugging Face Spaces via Gsocket"
date: 2025-01-28T00:00:00+05:30
description: "Iterative Dockerfile experiments for running SSH and root-equivalent shell access inside Hugging Face Spaces over gsocket."
author: "Akshay Pratap Singh"
type: "post"
draft: false
categories: ["Self-Hosted & DevOps"]
series: ["Cloud & Remote Dev Environments"]
stage: "budding"
tags: ["ssh", "gsocket", "huggingface-spaces", "linux", "docker", "tunneling", "devops"]
alt: "Terminal on Hugging Face Spaces"
toc: true
aliases: ["/terminal-on-hfspace/"]
---

Iterative Dockerfile experiments for getting reliable SSH and root-equivalent shell access inside a **Hugging Face Space** container over **gsocket**.

## 1. Basic SSH + Gsocket Container (Working Baseline)

Key-based SSH on port `7860` paired with `gsocket` so no public inbound ports are needed:

```dockerfile
FROM python:3.9

RUN apt-get update && apt-get install -y \
    openssh-server curl build-essential libssl-dev git \
    automake autoconf nano npm net-tools wget sudo \
    gnupg ca-certificates libcap2-bin && \
    rm -rf /var/lib/apt/lists/*

RUN useradd -m -u 1000 -s /bin/bash user && \
    mkdir -p /var/run/sshd && \
    ssh-keygen -A && \
    chmod 644 /etc/ssh/ssh_host_*_key

RUN sed -i -E 's/#?Port 22/Port 7860/' /etc/ssh/sshd_config && \
    sed -i -E 's/#?PasswordAuthentication yes/PasswordAuthentication no/' /etc/ssh/sshd_config && \
    sed -i -E 's/#?UsePAM yes/UsePAM no/' /etc/ssh/sshd_config && \
    sed -i -E 's/#?PermitEmptyPasswords .*/PermitEmptyPasswords yes/' /etc/ssh/sshd_config && \
    sed -i -E 's/#?ChallengeResponseAuthentication .*/ChallengeResponseAuthentication no/' /etc/ssh/sshd_config && \
    sed -i -E 's/#?PermitRootLogin .*/PermitRootLogin forced-commands-only/' /etc/ssh/sshd_config

RUN echo 'Match User user\n\tForceCommand /bin/bash' >> /etc/ssh/sshd_config

RUN curl -sSL https://gsocket.io/install.sh | bash && \
    cd gsocket && ./install.sh && make install

RUN mkdir -p /home/user/.ssh && \
    echo "ssh-rsa YOUR_PUBLIC_KEY your_email@example.com" > /home/user/.ssh/authorized_keys && \
    chmod 700 /home/user/.ssh && chmod 600 /home/user/.ssh/authorized_keys && \
    chown -R user:user /home/user/.ssh

EXPOSE 7860
CMD ["gsocket", "-s", "your-secret-pass", "/usr/sbin/sshd", "-D"]
```

---

## 2. Adding `code-server` & `cloudflared` (Complete Iteration)

If you also want a browser IDE alongside SSH, this full standalone Dockerfile adds `code-server` and `cloudflared` on top of the SSH + `gsocket` base (`PermitRootLogin yes`, key-based auth):

<details>
<summary>View Complete Dockerfile — Iteration 2 (code-server + cloudflared + gsocket)</summary>

```dockerfile
FROM python:3.9

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y \
    openssh-server curl build-essential libssl-dev git \
    automake autoconf nano npm systemctl net-tools wget && \
    rm -rf /var/lib/apt/lists/*

RUN mkdir -p /var/run/sshd && \
    ssh-keygen -A && \
    chmod 644 /etc/ssh/ssh_host_*_key

RUN sed -i -E 's/#?Port 22/Port 7860/' /etc/ssh/sshd_config && \
    sed -i -E 's/#?PasswordAuthentication yes/PasswordAuthentication no/' \
        /etc/ssh/sshd_config && \
    sed -i -E 's/#?UsePAM yes/UsePAM no/' /etc/ssh/sshd_config && \
    sed -i -E 's/#?PermitRootLogin .*/PermitRootLogin yes/' \
        /etc/ssh/sshd_config

RUN useradd -m -u 1000 user

USER user
RUN mkdir -p /home/user/.ssh && \
    echo "ssh-rsa YOUR_PUBLIC_KEY your_email@example.com" \
        > /home/user/.ssh/authorized_keys && \
    chmod 700 /home/user/.ssh && \
    chmod 600 /home/user/.ssh/authorized_keys && \
    chown -R user:user /home/user/.ssh

USER root
RUN curl -fsSL https://code-server.dev/install.sh | sh && \
    wget -q https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64.deb && \
    dpkg -i cloudflared-linux-amd64.deb && \
    curl -sSL https://gsocket.io/install.sh | bash && \
    cd gsocket && ./install.sh && make install

USER user
WORKDIR /app
COPY . /app
CMD ["/bin/sh", "-c", "gsocket -s your-secret-pass /usr/sbin/sshd -D"]
```

</details>

---

## 3. Experimental `proot` + `debootstrap` Shell Wrapper

An attempt to drop non-root SSH sessions straight into an isolated Debian `bullseye` `proot` rootfs (emulating UID 0 via `proot -0 -r /proot-distro` as the user's login shell):

<details>
<summary>View Complete Dockerfile — Iteration 3 (proot + debootstrap wrapper)</summary>

```dockerfile
FROM python:3.9

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y \
    openssh-server curl build-essential libssl-dev git \
    automake autoconf nano npm systemctl net-tools wget \
    proot debootstrap fakeroot && \
    rm -rf /var/lib/apt/lists/*

RUN mkdir -p /var/run/sshd && \
    ssh-keygen -A && \
    chmod 644 /etc/ssh/ssh_host_*_key

RUN sed -i -E 's/#?Port 22/Port 7860/' /etc/ssh/sshd_config && \
    sed -i -E 's/#?PasswordAuthentication yes/PasswordAuthentication no/' \
        /etc/ssh/sshd_config && \
    sed -i -E 's/#?UsePAM yes/UsePAM no/' /etc/ssh/sshd_config && \
    sed -i -E 's/#?PermitRootLogin .*/PermitRootLogin no/' \
        /etc/ssh/sshd_config

RUN useradd -m -u 1000 user

USER user
RUN mkdir -p /home/user/.ssh && \
    echo "ssh-rsa YOUR_PUBLIC_KEY your_email@example.com" \
        > /home/user/.ssh/authorized_keys && \
    chmod 700 /home/user/.ssh && \
    chmod 600 /home/user/.ssh/authorized_keys && \
    chown -R user:user /home/user/.ssh

USER root
RUN curl -fsSL https://code-server.dev/install.sh | sh && \
    wget -q https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64.deb && \
    dpkg -i cloudflared-linux-amd64.deb && \
    curl -sSL https://gsocket.io/install.sh | bash && \
    cd gsocket && ./install.sh && make install

RUN fakeroot debootstrap --variant=minbase --no-check-gpg \
        bullseye /proot-distro http://deb.debian.org/debian/ && \
    printf '#!/bin/bash\nexec proot -0 -r /proot-distro -b /dev -b /proc -w /root /bin/bash\n' \
        > /usr/local/bin/proot-bash.sh && \
    chmod +x /usr/local/bin/proot-bash.sh && \
    usermod -s /usr/local/bin/proot-bash.sh user

USER user
WORKDIR /app
COPY . /app
CMD ["/bin/sh", "-c", "gsocket -s your-secret-pass /usr/sbin/sshd -D"]
```

</details>

*(Note: `proot` inside constrained Space runtimes caused intermittent SSH connection failures compared to native user UID mapping below.)*

---

## 4. Final Setup: UID-0 Root-Equivalent User

Instead of `proot`, mapping the `user` account UID from `1000` to `0` gives full administrative control over the container without `sudo` prompts:

```dockerfile
FROM python:3.9

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y \
    openssh-server curl build-essential libssl-dev git \
    automake autoconf nano npm net-tools wget sudo \
    gnupg ca-certificates libcap2-bin && \
    rm -rf /var/lib/apt/lists/*

RUN mkdir -p /var/run/sshd && \
    ssh-keygen -A && \
    chmod 644 /etc/ssh/ssh_host_*_key

RUN sed -i -E 's/#?Port 22/Port 7860/' /etc/ssh/sshd_config && \
    sed -i -E 's/#?PasswordAuthentication yes/PasswordAuthentication no/' /etc/ssh/sshd_config && \
    sed -i -E 's/#?UsePAM yes/UsePAM no/' /etc/ssh/sshd_config && \
    sed -i -E 's/#?PermitRootLogin .*/PermitRootLogin without-password/' /etc/ssh/sshd_config

RUN useradd -m -u 1000 -s /bin/bash user && \
    mkdir -p /home/user/.ssh && \
    echo "ssh-rsa YOUR_PUBLIC_KEY your_email@example.com" > /home/user/.ssh/authorized_keys && \
    chmod 700 /home/user/.ssh && chmod 600 /home/user/.ssh/authorized_keys && \
    chown -R user:user /home/user/.ssh && \
    sed -i 's/^user:x:1000:/user:x:0:/' /etc/passwd

RUN curl -fsSL https://code-server.dev/install.sh | sh && \
    wget https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64.deb && \
    dpkg -i cloudflared-linux-amd64.deb && \
    curl -sSL https://gsocket.io/install.sh | bash && \
    cd gsocket && ./install.sh && make install

WORKDIR /app
USER user
EXPOSE 7860
CMD ["gsocket", "-s", "your-secret-pass", "/usr/sbin/sshd", "-D"]
```
