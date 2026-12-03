---
title: "DOSBox + 4DOS & Assembly Setup"
date: 2024-11-15T00:00:00+05:30
lastmod: 2024-12-10T00:00:00+05:30
description: "A complete guide to customizing DOSBox with the 4DOS command shell, AFD debugger, and NASM assembly tooling."
author: "Akshay Pratap Singh"
type: "post"
draft: false
categories: ["Hardware & Retro"]
stage: "evergreen"
tags: ["dosbox", "assembly", "retro"]
alt: "DOSBox running 4DOS shell"
toc: true
aliases: ["/dosbox-4dos/"]
---

<div class="inline-gallery">
  <figure>
    <img src="dosbox.png" alt="DOSBox icon">
    <figcaption>DOSBox Emulator</figcaption>
  </figure>
  <figure>
    <img src="beauty.png" alt="Custom 4DOS prompt inside DOSBox">
    <figcaption>Customized ANSI prompt strip in 4DOS</figcaption>
  </figure>
</div>

## Installing & Configuring DOSBox

You can download DOSBox from the [official DOSBox website](https://www.dosbox.com/). In my case, I installed DOSBox inside Ubuntu on WSL2 and customized its main config file:

```shell
nano ~/.dosbox/dosbox-0.74-3.conf
```

Key sections I modified in `dosbox-0.74-3.conf`:

```ini
[sdl]
fullresolution=desktop
windowresolution=1920x1108
output=opengl
usescancodes=false

[render]
scaler=tv2x forced

[autoexec]
mount c /home/akshay/code/asm
c:

SET PROMPT=$E[0;32mAkshay$E[0;35m$M $E[0;33m[$P]$E[0m$g
4DOS.COM

[config]
#install=z:\mount.com c ./
#shell=c:\4dos.com @c:\4dos.ini z:\autoexec.bat
```

---

## Setting Up 4DOS

<div class="inline-gallery">
  <img src="4dos_31988.webp" alt="4DOS Shell">
  <img src="download.jpg" alt="4DOS Logo">
</div>

### Prompt Escape & `4DOS.INI` Tips

```text
BASE PROMPT:
$E[0;32m Akshay $E[0;35m $M
  $E[0;33m[$P] $E[0m $g

Colors: 32=Green 33=Yellow 34=Blue
        35=Magenta 36=Cyan 37=White
Tokens: $T hh:mm:ss | $M hh:mm | $N User
        $P Path | $g > | $D Date

4DOS.INI extras:
CursorIns   = 010           ; Insert cursor
CursorOver  = 010           ; Overstrike cursor
EditMode    = Insert        ; Insert|Overstrike
InputColors = Cyan ON Black ; CLI input colors
BeepFreq    = 0
BeepLength  =
```

---

## NASM & AFD Debugger

![AFD Debugger](AFD.png)

The ultimate goal of this setup was running **AFD** (Advanced Full-screen Debugger) alongside **NASM** to learn x86 assembly:

![AFD debugger running assembly code](afd01.png)

---

## Notes on Path, Aliases & Batch Files

*(Added 10 Dec 2024)*

### Path Variable
Set `Path` inside your DOSBox configuration so tools are available everywhere, e.g. `Path=z:\;c:\apps\vim;c:\apps\edit`.

### Handy 4DOS Navigation Commands
- Use `\` or `/` from any folder to jump back to the drive root (`C:\`).
- Use partial directory names (`cd l`, `cd a`) and `Z:` for the virtual DOSBox drive.
- `Dir /2` displays a compact two-column directory listing.
- `Cdd /s` or `/u` builds/updates the directory index for fast `cdd` jumps.

### Aliases & `.bat` Shortcuts
Define aliases right after `4dos.com` in your config (for example, `alias cdir=dir /2 %$`), or create small `.bat` wrappers like `cdir.bat`:

```bat
@echo off
cd %1
dir /2
```

---

## Download Source Files & Reference Archives

| Package | Category | Description | Link |
|---|---|---|---|
| `4dos800.zip` | 4DOS Shell | 4DOS v8.00 executable & runtime files | [Download](/downloads/dosbox-4dos-assembly-setup/4dos800.zip) |
| `4DOS.INI` | Configuration | Personal customized 4DOS config | [Download](/downloads/dosbox-4dos-assembly-setup/4DOS.INI) |
| `4DOS_customize.txt` | Configuration | Customization notes and prompt escapes | [View](/downloads/dosbox-4dos-assembly-setup/4DOS_customize.txt) |
| `4dosinf.zip` | 4DOS Shell | Official `.inf` documentation archive | [Download](/downloads/dosbox-4dos-assembly-setup/4dosinf.zip) |
| `4dosini.zip` | Configuration | Sample `4DOS.INI` starter templates | [Download](/downloads/dosbox-4dos-assembly-setup/4dosini.zip) |
| `4dosbof7.zip` | Reference | 4DOS Books-on-File archive | [Download](/downloads/dosbox-4dos-assembly-setup/4dosbof7.zip) |
| `jpref50.zip` | Reference | JP Software Reference Guide | [Download](/downloads/dosbox-4dos-assembly-setup/jpref50.zip) |
| `alias_help.pdf` | Reference | Printable 4DOS alias command reference | [Open PDF](/downloads/dosbox-4dos-assembly-setup/alias_help.pdf) |
| `nasm-2.16.03-dos.zip` | Assembly | Netwide Assembler (NASM 2.16.03) for DOS | [Download](/downloads/dosbox-4dos-assembly-setup/nasm-2.16.03-dos.zip) |
| `AssmSoft.zip` | Assembly | AFD Debugger & DOS assembly toolset | [Download](/downloads/dosbox-4dos-assembly-setup/AssmSoft.zip) |
| `assembly-lang-course-master.zip` | Coursework | Recluze x86 assembly course exercises | [Download](/downloads/dosbox-4dos-assembly-setup/assembly-lang-course-master.zip) |

---

## External Links

- [4DOS Official Info](https://4dos.info/v4dos.htm)
- [DOSBox Official Site](https://www.dosbox.com/)
- [4DOS 6.01 on Internet Archive](https://archive.org/details/4dos-6.01#)
- [Recluze Assembly Language Course](https://github.com/recluze/assembly-lang-course)
