# Warpledge's NixOS Configuration

The NixOS setup I run on my desktop and laptop, with the [Niri][niri] window manager and [Dux Shell][dms]. It's designed to install on anyone's computer, and the Omni Settings app handles most day-to-day management, to make NixOS simpler for the average user.

Every module in the config (packages, services, settings) can be switched on or off from Omni Settings. The repo also carries rules and skills so local and cloud AI models can work efficiently within the system.

## Contents

- [Screenshots](#screenshots)
- [Theming](#theming)
- [Install](#install)
- [Using It](#using-it)
- [Getting My Updates](#getting-my-updates)
- [Keybinds](#keybinds)
- [Shell Shortcuts](#shell-shortcuts)
- [How It Works](#how-it-works)
- [System Management TUI Script](#system-management-tui-script)
- [Components](#components)
- [Structure](#structure)
- [Flake Inputs](#flake-inputs)

## Screenshots

**Niri WM**

![Niri desktop with fastfetch and Omni Settings](./docs/screenshots/niri-desktop.png)

## Theming

Colors change live from the shell, with no rebuild:

- **[Dux Shell][dms] + [matugen][matugen]:** Picking a theme in the shell's settings (a preset, a custom theme or the wallpaper's colors) runs matugen, which writes a color file for each app. Some apps get the shell's own templates (GTK, Qt, Kitty, Zed, Vesktop); the rest use templates in this repo, mostly in `modules/theme/matugen/` and made from the official Catppuccin ports. The default theme is Catppuccin Mocha Mauve. (still being worked on)
- **[Stylix][stylix]:** Sets the TTY, fonts and the mouse cursor at the system level with Catppuccin mocha theme.
- **[catppuccin/nix][catppuccin-nix]:** Only themes the boot splash.

## Install

1. Install NixOS with the graphical installer. Disk encryption is fine; the computer has to boot in UEFI mode.
2. Log in with the account the installer made, open a terminal and paste:

   ```bash
   nix-shell -p git --run "git clone https://github.com/Warpledge/nixos-config ~/nixos-config" && cd ~/nixos-config && ./setup.sh
   ```

3. Answer its questions: a name for the computer, who uses it, and which extra apps you want.
4. Restart when it finishes.

<details>
<summary>What setup.sh does</summary>

- Makes a folder for your computer in `machines/` and one for each person in `users/`
- Fills in your hardware, time zone, language, keyboard, graphics drivers, monitors and disk unlock from what the installer set up
- Moves the repo to `/etc/nixos-config`, so every admin can edit it (`~/nixos-config` stays as a link)
- Builds the new system to start on the next boot; the first build downloads a lot, so it takes a while

Everyone starts with Zen, kitty, Helix, Zed, Nautilus, yazi, mpv, Steam and Omni Settings.

Other uses:

- **Add a person:** `./setup.sh add-user`, or the Users page in Omni Settings
- **Reinstall a computer already in the repo:** run `./setup.sh` and pick it; its settings are kept
- **Move an older clone to `/etc/nixos-config`:** `./setup.sh share`

</details>

## Using It

Open **Omni Settings** with `Mod+S` (`Mod` is the Windows key). Change what you want and press **Apply**: it saves, checks and rebuilds, asking for your password once. The rebuild button at the top rebuilds without changes, and offers **Preview** (build and show what would change) and **At Next Restart**.

The tabs across the top:

| To | Go to |
| --- | --- |
| Update everything | **Maintenance** → Maintenance → Update Now |
| Go back to an earlier version | **Maintenance** → Maintenance → Versions |
| Free up disk space | **Maintenance** → Maintenance → Free Up Space |
| Commit or pull the config, back up app data, manage Flatpaks | **Maintenance** → Git, Backups, Flatpaks |
| Change the kernel, services, language or keyboard | **System** |
| Add a person | **System** → Users |
| Set environment variables, autostart or which app opens a file type | **System** → Startup, File Types |
| Turn apps on or off | **Packages** → Default Packages |
| Install any other app from nixpkgs | **Packages** → Search → Install |
| Change monitors, mouse, bar or theme | **Niri** → Shell (opens Dux Shell's settings on that page) |
| Make a window float, size or open on a workspace | **Niri** → Window Rules |
| Change keybinds or the `Mod+A` app rail | **Niri** → Keybinds, Side Rail |
| Wi-Fi, firewall, ad blocking, VPN, connection checks | **Network** |
| SSH, antivirus, app sandboxing, face unlock | **Security** |
| Firmware updates, disks, battery limit, CPU scheduler | **Hardware** |
| Set a Steam game's launch options and Proton version | **Gaming** → Games |
| Copy a launch option, add Proton builds, set up the in-game overlay | **Gaming** → Launch Options, Proton Versions, MangoHud |
| Set up Claude, opencode and local models | **AI** |
| Read the guides | **Docs** |

<details>
<summary>Everything Omni Settings does, tab by tab</summary>

The search box at the top finds any page or setting, including Dux Shell's own. Settings added to the templates since you last looked show on a **What's New** card. Each person changes only their own apps; computer-wide settings, updates and versions are for admins.

#### Maintenance

- **Maintenance:** check for and install updates, pin a package to the version it has now, free up disk space, switch to an earlier version, and set what runs on a schedule (cleaning up old versions, store optimizing, a reminder to update)
- **Git:** the config's changed files, recent commits, commits waiting to pull and open pull requests, and backing up your settings to a repo of your own ([how](#back-up-your-settings))
- **Flatpaks:** apps nixpkgs doesn't have, from Flathub: install, update, switch each on or off and clean up
- **Backups:** pick which apps' data to back up and where, run a backup, see what the last run saved and restore a copy
- **Disabled Packages:** packages switched off after an update broke them, and whether they build again

#### System

- **Users:** who can log in, who's an admin, and the name and email on your git commits
- **System, Boot, Language & Input, Devices, Services:** the computer's name, kernel, boot menu, time zone, language, keyboard layout, Bluetooth, printing, mouse pointer and background services
- **Default Apps, Startup, File Types:** the apps for links, text, the terminal and folders, environment variables, autostart, and which app opens each file type

#### Packages

- **Search:** find any package in nixpkgs and install it
- **User Packages:** the packages you added from Search, to move or uninstall
- **Default Packages:** the apps the config has settings for, as cards by category with each one's options

#### Niri

- **Shell:** tiles that open Dux Shell's settings on the right page: wallpaper and theme, monitors and night light, keyboard, mouse and sound, the bar, dock, launcher and notifications, idle timers and the lock screen
- **Window Rules:** builds niri rules without writing any config. Press **Pick a Window** and click the window (or choose one from **Open Windows**), and its app ID and title fill in. Pick what should happen to it, such as open floating, at a set width or height, maximized, on a workspace or monitor, translucent or hidden from screen capture, then **Add Rule**. The list shows every rule, the config's and yours, each with a switch to turn it off; the config's stay in [`window-rules.json`](./modules/wm/niri/home/core/window-rules.json)
- **Side Rail:** the apps on the `Mod+A` rail: turn one off, reorder them, set the width, or add a web page or app of your own
- **Keybinds:** change a key, turn a keybind off, or add your own, including one that opens or focuses an app you pick

#### Network

- **Connections, Firewall, Blocking, VPN:** Wi-Fi and wired connections, finding file shares, what other devices may reach, the ad and tracker blocklists, and Mullvad with the apps that skip it
- **Tools:** check the connection and its speed, and how DNS is resolved

#### Security

- **SSH, Antivirus:** logging in from another device, your own SSH keys, and ClamAV scanning
- **AppArmor:** each app profile's mode and what it would have blocked since boot
- **Face Auth:** Howdy face unlock, the camera it uses and how dark is too dark

#### Hardware

- **Firmware:** device firmware from fwupd and updates waiting
- **Drives:** disks, free space and health, and which mount at startup
- **Battery:** charge, health and where charging stops (laptops)
- **Run on dGPU:** apps whose launcher starts them on the NVIDIA GPU (hybrid graphics)
- **CPU Scheduler:** the sched_ext scheduler running now, and switching it until the next restart

#### Gaming

- **Games:** your Steam games, with launch options built for each and its Proton version; they reach Steam once it's closed
- **Launch Options:** launch options for Steam, Heroic and Lutris to copy, or pick a game's window for its upscaling option
- **Proton Versions:** the Proton and Wine builds each launcher can use
- **MangoHud:** what the in-game overlay shows and where, with a test window that shows changes as you make them

#### AI

- **Claude:** Claude Code and Claude Desktop, their plugins and claude.ai connectors, and what Claude sees of each skill and subagent
- **OpenCode:** MCP servers shared by OpenCode, Claude Code and Pi, opencode's usage bars, rebuild badge, Session Cockpit panel, Dank theme and look settings, and spoken reply summaries through a local Kokoro voice shared with Claude Code
- **Local AI:** the local model server and its chat page, the models it serves, and tuning how each one loads on the GPU, with a test and a fit check

#### Docs

- **Guides:** the how-tos in `docs/guide/`, starting from the basics
- **Gaming:** the launch options reference

</details>

If a rebuild fails, the run page offers **Undo My Changes**. If the computer won't start properly, pick an earlier version from the boot menu.

## Getting My Updates

Your computer's folder (`machines/<name>/`) and your folder (`users/<name>/`) exist only in your copy, so pulling my changes in keeps your settings.

There are two kinds of update, both on Omni Settings' **Maintenance** page under **Updates**:

- **Update Now** gets newer versions of your apps.
- **Pull** gets my changes to the config: new apps, fixes and settings.

### Pull My Changes

When my repo has new commits, a **Config** row under Updates says how many, with a **Pull** button for admins; the Git page lists the commits under **To Pull**.

1. Press **Pull**.
2. Pick **Pull Now**. **Preview** only builds and shows what would change, then puts everything back; **At Next Restart** applies it when you next boot.
3. It takes my commits, puts any of yours back on top, and rebuilds. Settings you changed but haven't saved to git are set aside and put back too.

If it went wrong, the run page offers **Undo the Pull**. If one of your changes clashes with one of mine, it stops before changing anything and names the files; use the terminal steps below for those. Settings I've added since show up on the **What's New** card.

### Back Up Your Settings

Your `machines/<name>/` and `users/<name>/` folders exist only on your computer. To keep a copy online, give Omni Settings an empty repo of your own; you don't need to fork mine.

1. Make an empty private repo on GitHub (no README or licence), for example `my-nixos-backup`.
2. Let git push there without asking for a password. With the GitHub CLI, run these once in a terminal:

   ```bash
   run gh auth login
   ```

   ```bash
   run gh auth setup-git
   ```

   An SSH key on your GitHub account works too; then paste the repo's `git@github.com:` address in the next step.
3. In Omni Settings, go to **Maintenance** → **Git** → **Backup**, paste the repo's address and press **Back Up Here**.

From then on, each successful Apply, Rebuild, Update or Pull saves what changed in your computer's and your own folder as a commit (`chore(<computer>): save settings from Omni Settings`) and pushes it there. Updates still come from my repo. Give each computer its own backup repo: it won't overwrite a push another computer made. **Stop** on the same page turns backups off and leaves what's already there.

<details>
<summary>Pull my changes from the terminal</summary>

For a fork, or when **Pull** reports a clash. Run these in a terminal:

```bash
cd /etc/nixos-config
git checkout flake.lock                # skip your own app update, take mine
git add -A && git commit -m "My settings"
git pull --rebase
```

The commit saves your settings first, so the pull can put my changes underneath them. That's what `--rebase` means: git takes my new commits, then replays yours on top. If there's nothing new of yours to save, the commit says so and stops; run `git pull --rebase` on its own.

Then open Omni Settings, press the rebuild button at the top and pick **Rebuild Now**.

**If you forked the repo on GitHub**, your fork is `origin` and mine has to be added once:

```bash
git remote add upstream https://github.com/Warpledge/nixos-config
```

After that, use `git pull --rebase upstream main` in place of `git pull --rebase`, then `git push --force-with-lease` to save the result to your fork.

**If git stops with "CONFLICT"**, we both changed the same lines of a file; `git status` lists it under "both modified". Either way out is safe:

- **Back out:** `git rebase --abort` puts everything back the way it was before the pull.
- **Take my version of that file** and drop your change to it:

  ```bash
  git checkout --ours path/to/file       # during a pull --rebase, "ours" is GitHub's side
  git add path/to/file
  git -c core.editor=true rebase --continue
  ```

  If git then says there's nothing left to commit, run `git rebase --skip`.

</details>

## Keybinds

`Mod` is the Super (Windows) key. `Mod+/` shows every keybind. To add or change one, open Dux Shell's settings (`Mod+Comma`) → Keyboard Shortcuts; yours override the config's.

The few to know first:

| Keybind | Action |
| --- | --- |
| `Mod+/` | Keybind cheatsheet |
| `Mod+Space` | App launcher |
| `Mod+Return` / `Mod+T` | Terminal |
| `Mod+S` | Omni Settings |
| `Mod+Comma` | Dux Shell settings |
| `Mod+Q` | Close window |
| `Mod+Tab` | Overview of all windows |
| `Mod+A` | App side rail |

## Shell Shortcuts

Short commands I use in place of longer ones, all set up in [`zsh.nix`](./modules/home/programs/shell/zsh.nix). The ones marked _(fn)_ take an argument.

<details>
<summary>⚡ All shell shortcuts</summary>

#### Editors & Files

| Shortcut | Runs |
| --- | --- |
| `v` / `vi` / `vim` | `hx` ([Helix][helix]) |
| `nano` | `micro` |
| `zed` | `zeditor` |
| `cat` | `bat` |
| `ls` / `l` / `ll` | `eza` |
| `tree` | `eza --tree` |
| `y` | `yazi` |
| `icat <image>` | show an image in Kitty |
| `open <file>` | `xdg-open` |

#### Navigation

| Shortcut | Runs |
| --- | --- |
| `temp` | `cd /tmp` |
| `cdnix` | open the config (`flakePath`) in Zed |

#### Git

| Shortcut | Runs |
| --- | --- |
| `g` | `lazygit` |
| `ga` | `git add` |
| `gc` / `gcm` | `git commit` / `git commit -m` |
| `gcu` | `git add . && git commit -m 'Update'` |
| `gp` / `gpl` | `git push` / `git pull` |
| `gs` / `gd` | `git status` / `git diff` |
| `gco` / `gcb` | `git checkout` / `git checkout -b` |
| `gbr` | `git branch` |

#### Nix

| Shortcut | Runs |
| --- | --- |
| `run <pkg>` _(fn)_ | try a package once without installing it (`nix run nixpkgs#<pkg>`) |
| `listgen` | list system generations |
| `bloat` | show current system closure size |
| `cleanup` | `nh clean all --keep 5` (keeps 5 generations to roll back to) |
| `nixremove` | `nix-store --gc` |

#### System & Misc

| Shortcut | Runs |
| --- | --- |
| `c` / `e` | `clear` / `exit` |
| `us` / `rs` | `systemctl --user` / `sudo systemctl` |
| `cleanram` | drop filesystem caches |
| `trimall` | `sudo fstrim -va` (TRIM every SSD) |
| `fetch` | `fastfetch` |
| `anime` | `ani-cli` |
| `f` | `figlet` |

</details>

## How It Works

<details>
<summary>Settings files and what reads them</summary>

Everything you can change sits in two kinds of file:

- `machines/<name>/settings.nix`: the computer (kernel, services, firewall, graphics card, who can log in)
- `users/<name>/settings.nix`: one person's apps, on every computer they use

Omni Settings edits these files for you. You can also edit them by hand and run `nixm rebuild`. The `_template` folders list every setting with a comment, and any setting your file leaves out is off.

Everything else (`modules/`, `lib/`) is the config those settings switch on. You edit it for what the app has no setting for, such as an app's own options or a new module. `nixm` is a terminal menu for the same jobs as the app; see [below](#system-management-tui-script).

Each app and service lives in its own module and loads only when its setting is on. Adding one is a module, a setting in the template and one import line; the `add-app` skill below does all three.

My two computers:

- **Desktop:** Ryzen 5800X3D + RX 9070 XT, 280Hz OLED + 144Hz
- **Laptop:** Legion Slim 5, Ryzen 7735HS + AMD 680M / RTX 4070, 1600p@165Hz

</details>

<details>
<summary>Managing it with AI</summary>

Turn the tools on in Omni Settings: Claude Code and Claude Desktop under **AI > Claude**, the model server and the models under **AI > Local AI**, and opencode in **Default Packages**. opencode's plugins and the shared MCP servers are switches under **AI > OpenCode**.

- **Rules:** `CLAUDE.md` (plus one in several folders) tells Claude Code how the repo is laid out and what not to do, such as rebuilding on its own or committing a secret. `AGENTS.md` is opencode's primary rulebook, tuned for DeepSeek V4.1 Flash 1214, with the question and design workflows it needs; Qwen4 reads the same rules locally. The AI tooling is split under `modules/home/programs/ai/` into `opencode/`, `local/`, `shared/` and `claude/`, each with its own docs.
- **Skills:** step-by-step jobs split between `modules/home/programs/ai/opencode/skills/` for opencode and DeepSeek (`todo`, `game-troubleshooting` and others) and `modules/home/programs/ai/shared/skills/` for both clients (`add-app`, `design-picks`, `flake-update`, `commit` and others). Claude Code reads only its shared set with Claude metadata; opencode and Zed's agent read the full opencode set from `~/.agents/skills`. `claude.impeccable` and `opencode.impeccable` add [Impeccable][impeccable]'s `/impeccable` frontend design skill, pinned with its engine; Claude also gets its subagents but not its edit hooks, which `/impeccable hooks on` adds to one project.
- **Mods:** `claude.mods.usageBand` adds a band above Claude Code's prompt, built on [Ribbon][ribbon] and coloured by matugen, with the usage used and whether the prompt cache is warm or cold; `claude.mods.rebuildPrompt` adds Rebuild and Restart DMS buttons to it; and `claude.statusLine` adds a status line with the context used. Others, each behind its own `claude.mods.*` toggle: [Skins][claude-skins] (with a matugen skin that follows the wallpaper), [File Tree][claude-filetree], [Savvy Progress][savvy-progress], and Anthropic's [Blast Radius and Replay Theater][claude-playground]. The repo's own `claude.mods.voice` reads each reply's short summary aloud through the local Kokoro voice opencode also uses.
- **Lookups and screen:** MCP servers search nixpkgs and NixOS options, library docs and GitHub, so answers come from current sources rather than the model's memory (`ai/shared/mcp.nix`). The `screen` server (`ai/shared/screen_mcp.py`, behind `ai.mcp.screen`) captures the Niri desktop and returns screenshots with actions.
- **Local models:** [llama-swap][llama-swap] serves the models you pick to opencode, Zed, Pi and Open WebUI, with no cloud account.

</details>

## System Management TUI Script

Run `nixm` from the terminal to open the interactive selector of quick commands.

![nixm top level menu](./docs/screenshots/nixm-tui-main.png)

The top level is a set of categories. Pick one and it opens into its own menu of sub-commands.

![nixm NixOS submenu](./docs/screenshots/nixm-tui-nixos.png)

`nixm` is the script I use to manage the system day to day (it lives in [`modules/home/nixm.nix`](./modules/home/nixm.nix)).

<details>
<summary>📋 All nixm commands</summary>

#### NixOS Operations

| Command | Description |
| --- | --- |
| `nixm rebuild` | Apply the current config (`nh os switch`) |
| `nixm boot` | Build the config and apply it on next boot (`nh os boot`) |
| `nixm upgrade` | Update all flake inputs and rebuild |
| `nixm flake-update` | Update flake inputs without rebuilding |
| `nixm check-updates` | List upstream apps and inputs with a newer version out |
| `nixm dryrun` | Preview what a rebuild would change |
| `nixm gc` | Garbage collect, keeping last 5 generations |
| `nixm optimize` | Hardlink identical files in the Nix store |
| `nixm rollback` | Switch to a previous system generation |
| `nixm lint` | Run `deadnix` + `statix` to check for unused args and Nix antipatterns |

#### System Monitoring

| Command | Description |
| --- | --- |
| `nixm monitor` | Resource monitor (btop) |
| `nixm disk` | Interactive disk usage (ncdu) |
| `nixm health` | Show running and failed systemd services |
| `nixm temps` | Temperature readout (lm_sensors) |

#### Network

| Command | Description |
| --- | --- |
| `nixm network` | NetworkManager TUI (nmtui) |
| `nixm speedtest` | Internet speed test |
| `nixm ping` | Quick connectivity check (ping 8.8.8.8) |

#### Flatpak

| Command | Description |
| --- | --- |
| `nixm flatpak-update` | Update all Flatpaks |
| `nixm flatpak-list` | List installed Flatpak apps |

#### Firmware

| Command | Description |
| --- | --- |
| `nixm firmware-check` | Check for available firmware updates (fwupd) |
| `nixm firmware-update` | Install firmware updates |
| `nixm firmware-devices` | List devices with firmware support |

#### Backup

Each run drops a `YYYY-MM-DD_HH-MM-SS` folder into `~/SyncBackups/<hostname>/FreeTube` and `~/SyncBackups/<hostname>/Zen`, and the 10 most recent runs of each are kept. Each host gets its own folder so [Syncthing][syncthing] can share `~/SyncBackups` between machines without one pruning the other's runs. The FreeTube files use its own Export format, so Settings → Data Settings → Import reads them straight back; close FreeTube first, since it rewrites its databases on exit. The Zen folder holds only a `bookmarks.html`, the standard bookmark file that any browser can import (Zen and Firefox included), with folders intact.

| Command | Description |
| --- | --- |
| `nixm backup` | Run both backups below with one shared timestamp |
| `nixm freetube-backup` | Export FreeTube subscriptions, playlists and watch history |
| `nixm zen-backup` | Export Zen's bookmarks as an HTML file any browser imports |

#### Tools

| Command | Description |
| --- | --- |
| `nixm vulkan` | Print Vulkan capabilities (vulkaninfo) |

#### Android

| Command | Description |
| --- | --- |
| `nixm adb-devices` | List attached adb devices |
| `nixm vpn-list` | Show the VPN lockdown allowlist on a connected phone or tablet |
| `nixm vpn-edit` | Edit that allowlist in `$EDITOR`, applies after the device reboots |
| `nixm debloater` | Launch Universal Android Debloater |

#### Proton

| Command | Description |
| --- | --- |
| `nixm launch-params` | Pick a game launch option (the `nix-vn` and `nix-rpgm` presets and other wrappers) and copy it to the clipboard |

</details>

## Components

Most of what's below is optional: apps are switched on per person in `users/<name>/settings.nix`, services per machine in `machines/<name>/settings.nix`.

<details>
<summary>🖥️ Desktop Environment</summary>

| | |
| --- | --- |
| **Window Manager** | [Niri][niri] |
| **Status Bar / Notifier / Launcher / Lock** | [Dux Shell][dms] (formerly DankMaterialShell) |
| **Display Manager** | [dux-greeter][dms-greeter] via [greetd][greetd] |
| **Color Scheme** | Picked live in [Dux Shell][dms] and written to each app by [matugen][matugen]; [Catppuccin][catppuccin] Mocha Mauve by default |
| **Fonts** | [JetBrains Mono Nerd Font][nerd-fonts], Monaspace, Roboto, Nerd Fonts Symbols |
| **Window Switcher** | Niri's built-in recent-windows switcher |
| **Scratchpad** | [nirius][nirius] (Niri only) |
</details>

<details>
<summary>💻 Shell & Terminal</summary>

| | |
| --- | --- |
| **Shell** | [Zsh][zsh] with the [Powerlevel10k][p10k] prompt ([Starship][starship] is configured too, but zsh doesn't load it), plus [atuin][atuin], [fzf][fzf], [zoxide][zoxide], [eza][eza], and [direnv][direnv] with [nix-direnv][nix-direnv] for per-project dev shells |
| **Terminal Emulator** | [Kitty][kitty] / [Ghostty][ghostty] (off by default) |
| **Terminal Multiplexer** | [tmux][tmux] (run many terminals in one window) |
| **Quick Run** | `run <pkg>`: try a package one time without installing it (`nix run` wrapper). `, <cmd>` ([comma][comma]) does the same by command name, and typing a command that isn't installed prints the package that has it ([nix-index-database][nix-index-database]) |
</details>

<details>
<summary>🛠️ Development</summary>

| | |
| --- | --- |
| **Editors / IDE** | [Zed][zed], [Helix][helix], [VSCodium][vscodium], [micro][micro] (quick edits) |
| **Terminal Toys** | [cmatrix][cmatrix], [figlet][figlet], [ttyper][ttyper] (typing test) |
| **Developer Tools** | [Rust][rustup] through rustup, [Go][go], Node.js, gdb, make, [lazygit][lazygit], onefetch and ilspycmd |
| **Formatter** | [alejandra][alejandra] |
| **Rebuild Wrapper** | [`nixm`](./modules/home/nixm.nix) (fzf menu over [nh][nh]) |
</details>

<details>
<summary>📦 Applications</summary>

| | |
| --- | --- |
| **Browsers** | [Zen][zen] / [Mullvad Browser][mullvad-browser] / [Helium][helium] |
| **File Manager** | [Nautilus][nautilus] (with an open-in-Kitty menu entry from [nautilus-open-any-terminal][nautilus-open-any-terminal]), [Dolphin][dolphin] (optional, colored from the shell's theme, with [Ark][ark] for archives and a Convert Media menu entry using [FFmpeg][ffmpeg]), [Yazi][yazi] (terminal file manager), [Dux Files][dux-files] (standalone file manager from Dux Labs) |
| **Media Player** | [mpv][mpv], [Spotify][spotify] via [spicetify-nix][spicetify], [FreeTube][freetube], [yt-dlp][yt-dlp] (downloader), [ani-cli][ani-cli] (anime in mpv) |
| **Twitch** | [Streamlink Twitch GUI][streamlink-twitch-gui] browses Twitch and hands the stream to [Streamlink][streamlink], which plays it in mpv, so there are no ads and the follow list stays local with no Twitch account attached; wrapped from the upstream AppImage with `appimageTools`, since it is not in nixpkgs |
| **Screenshot / Recording** | [Quick Capture][quick-capture] (Niri), [gpu-screen-recorder][gpu-screen-recorder] |
| **Clipboard** | DMS's built-in clipboard history (Niri) |
| **Wallpaper Picker** | [Wallpaper Carousel][wallpaper-carousel] over the images in `modules/theme/wallpapers` (Niri), the default; each user picks it or Wallpaper Engine with `wallpaper` in their settings |
| **Animated Wallpaper** | [linux-wallpaperengine][linux-wallpaperengine] plays Wallpaper Engine scenes and videos from the Steam Workshop, in place of DMS's wallpaper; the [Linux Wallpaper Engine][dms-wallpaperengine] DMS plugin picks them (Niri, `wallpaper = "engine"`; needs Wallpaper Engine bought on Steam) |
| **Graphics** | [Blender][blender], [Krita][krita], [Affinity Suite v3][affinity-nix] (via Wine), all off by default |
| **ArtCraft** | The [ArtCraft][artcraft] apps, each its own toggle and off by default: PhotoCraft, LightCraft, VectorCraft, DesignCraft, FigCraft, EffectCraft, FilmCraft, SoundCraft, CADCraft, PdfCraft, WordCraft, GridCraft and DeckCraft; wrapped from the upstream AppImages with `appimageTools`, since they are not in nixpkgs |
| **Audio** | [Reaper][reaper] (DAW, with [SWS][sws] and [ReaPack][reapack]), [EasyEffects][easyeffects] (a limiter on the output) |
| **Guitar** | [TONE3000][tone3000] (official NAM player, browses its capture and IR library in-app), [Guitarix][guitarix] (modular amp rig), [qpwgraph][qpwgraph] for patching, plus [FxFloorBoard][katana-fxfloorboard] to edit patches on the Boss Katana itself |
| **Rhythm Games** | [feedBack][feedback] plays Guitar Pro tabs through its own audio engine, with VST hosting and amp modeling, so the Katana DI feed doubles as the game input; wrapped from the upstream AppImage with `appimageTools`, since it is not in nixpkgs. [Rocksmith 2014][rocksmith] runs on Proton and reads the same DI through [PipeASIO][pipeasio] and [RS_ASIO][rs-asio]; the module writes their config, and the hand-done install steps live in `docs/personal/gaming/rocksmith-2014.md` |
| **Chat / Productivity** | [GoofCord][goofcord] or [Vesktop][vesktop] (follows the shell's theme live) via [nixcord][nixcord] (Vencord, with [arRPC][arrpc] running alongside it so Steam and Proton games show up as rich presence), [Ferdium][ferdium] (all your web messengers in one window), [Thunderbird][thunderbird], [Obsidian][obsidian] |
| **AI Tooling** | [Claude Code][claude-code], [Claude Desktop][claude-desktop], [OpenCode][opencode], [OpenCode Desktop][opencode-desktop], [Pi][pi], [LM Studio][lmstudio], [llama-swap][llama-swap], [Open WebUI][open-webui] |
| **Android** | [scrcpy][scrcpy] (mirror and control a device over USB or wifi, nothing to install on the phone), [Flutter][flutter] and [Gradle][gradle] with adb |
| **Video Trimming** | [Video Trimmer][video-trimmer] (cut a clip out of a video without re-encoding it), [Constrict][constrict] (re-encode a video to fit a chosen file size) |
| **Manga / Anime Reader** | [Suwayomi][suwayomi] is a local manga reader, opened from the launcher as a [Helium][helium] app window (`localhost:4567`) after a password prompt. [Moku][moku] covers manga, light novels and anime, built from source with a fix for overlapping search results, a per-source filter panel and a button that opens the current episode in mpv, with a local [FlareSolverr][flaresolverr] for Cloudflare-protected sources |
| **Image Boards** | [Boorusama][boorusama] browses booru sites; it's the desktop build of the Android client, wrapped from the upstream AppImage with `appimageTools` since it is not in nixpkgs. Its data, cache and backups sit in a [gocryptfs][gocryptfs] vault that the launcher unlocks with a password and locks again on exit |
| **Finance** | [HomeBank][homebank] (personal accounting with labeled transactions and a running balance) |
| **Collection Tracking** | [Tonkatsu Box][tonkatsu-box] (games, film, anime, manga, visual novels, books and music in one local database, imports from Steam and AniList; a prebuilt bundle kept in `~/.local/opt/` instead of nixpkgs) |
| **Task Manager** | [Resources][resources] (system and process monitor) |
| **Settings App** | Omni Settings ([`modules/home/programs/system/omni-settings/`](./modules/home/programs/system/omni-settings/)), a [Quickshell][quickshell] app over the settings files, as a Dux Shell panel or a window, that rebuilds through a [polkit][polkit] helper (see [Using It](#using-it)). Each person changes only their own apps; only admins change computer-wide settings, update or switch versions. |
| **Japanese** | [fcitx5][fcitx5] + [Mozc][mozc] for typing hiragana, katakana and kanji, plus [innoextract][innoextract], [cabextract][cabextract] and [mdf2iso][mdf2iso] for unpacking raw Japanese visual novels (off by default) |
</details>

<details>
<summary>🎮 Gaming</summary>

| | |
| --- | --- |
| **Launchers** | [Steam][steam] ([Gamescope][gamescope]), [Heroic][heroic], [Prism Launcher][prismlauncher], [Hytale][hytale] (a Flatpak, installed by hand), [EasyRPG Player][easyrpg] (RPG Maker 2000/2003 games, plus a Tobira no Densetsu launcher upscaled in gamescope), [xsystem4][xsystem4] (System 4 engine games, on the desktop), [Faugus Launcher][faugus-launcher], plus [Twintail][twintail] (gacha games) and [Lutris][lutris], those two off by default |
| **Tools** | [GameMode][gamemode], [MangoHud][mangohud], [Goverlay][goverlay], [r2modman][r2modman], [ProtonPlus][protonplus], [Satisfactory Mod Manager][smm], [AntimicroX][antimicrox], [Rusty PoB][rpob], [Ludusavi][ludusavi] (daily game save backups), [RetroShelf][retroshelf] (ES-DE / RetroDECK library tidier) |
| **Minecraft Servers** | Omni Server ([`modules/home/programs/gaming/omni-server/`](./modules/home/programs/gaming/omni-server/)), a [Quickshell][quickshell] app that runs modded servers from their folders as systemd user services, with live TPS, players, chat and a console, plus editors for settings, the whitelist, backups, mods and scheduled restarts (off by default) |
| **Game Streaming** | [Sunshine][sunshine] streams games and the desktop to [Moonlight][moonlight] clients on the LAN (both off by default) |
| **Granblue Relink Mods** | [RelinkModOrganizer][rmo] for data mods and [Reloaded-II][reloaded-ii] for code mods, both prebuilt bundles kept out of nixpkgs: RelinkModOrganizer in `~/.local/opt/`, Reloaded-II in the Desktop folder its installer makes, run in the game's Proton prefix (off by default) |
</details>

<details>
<summary>⚙️ System</summary>

| | |
| --- | --- |
| **Audio** | [PipeWire][pipewire] (ALSA + PulseAudio compat) |
| **Containers** | [Docker][docker], off by default |
| **Flatpak** | [nix-flatpak][nix-flatpak] (declarative Flatpak management) with [Flatseal][flatseal] for app permissions, when the machine's `flatpak.enable` is on |
| **Networking** | [systemd-resolved][resolved] + [NetworkManager][networkmanager] (iwd), and [Mullvad][mullvad] over WireGuard with multihop, [DAITA][daita] and a kill switch that blocks traffic while the tunnel is down |
| **Key Remapping** | [keyd][keyd] makes Caps Lock Escape on tap and Ctrl on hold (`capsLockRemap`) |
| **Bluetooth** | [BlueZ][bluez], per machine (`bluetooth.enable`) |
| **Printing** | [CUPS][cups], with [Avahi][avahi] finding network printers (`printing.enable`, off by default) |
| **GPU Tuning** | [LACT][lact] for the desktop's RX 9070 XT, with amdgpu overdrive on so it can undervolt |
| **Bootloader** | [systemd-boot][systemd-boot] |
| **Kernel** | zen by default, or latest, xanmod or the [CachyOS kernel][cachyos-kernel] (`kernel`), with the [scx_lavd][scx] sched_ext scheduler |
</details>

<details>
<summary>🔒 Security & Privacy</summary>

| | |
| --- | --- |
| **Disk** | ext4 on a [LUKS][luks]-encrypted partition, unlocked at boot |
| **Access Control** | [AppArmor][apparmor] profiles for the apps that open untrusted files or run third-party code (mpv, yt-dlp, streamlink, Evince, File Roller, Ark, unrar, Obsidian, Prism Launcher, Moku's Tsunagu backend, and the prebuilt Tonkatsu Box and Katana FloorBoard bundles), limiting each to the files it needs. They run in log-only mode for now. Crash dumps are switched off so a crash cannot spill memory contents to disk |
| **Kernel Hardening** | Boot settings that make the system harder to attack: the core of the OS refuses to be modified while running, memory is placed unpredictably so an attacker cannot count on where things are, kernel memory is zeroed before it's handed out, and io_uring, a kernel interface behind many recent exploits, is switched off |
| **Network Hardening** | The usual anti-spoofing settings: packets claiming to come from an address they cannot have come from get dropped, requests to reroute traffic are ignored, and the machine stays up under a basic flood attack |
| **Auditing** | [auditd][auditd], with a daily timer to keep the log from growing forever |
| **Hosts Blocklists** | [StevenBlack][stevenblack] (the base ads and malware list, plus the categories a machine's `blocklist.extra` names, fake news and gambling on both), from the nixpkgs package |
| **Browser** | [Zen][zen] with [Arkenfox][arkenfox] and [Securefox][securefox] tweaks, plus [Mullvad Browser][mullvad-browser] |
| **Secrets** | [GNOME Keyring][gnome-keyring] |
| **Passwords** | [KeePassXC][keepassxc], with the vault file synced between devices by [Syncthing][syncthing] |
| **Antivirus** | [ClamAV][clamav] (off by default) |
| **Face Auth** | [Howdy][howdy] for sudo, polkit and the lock screen, with the password as fallback (off by default) |
| **Remote Access** | [OpenSSH][openssh] with key-only login and no root login, plus [fail2ban][fail2ban], which bans an address for 12 hours after 3 failed attempts (off by default) |
| **Cleanup** | [BleachBit][bleachbit] clears caches, logs and browser leftovers when run by hand; nothing runs on a schedule |

</details>

[niri]: https://github.com/YaLTeR/niri
[dms]: https://github.com/duxlabs-dev/dux-shell
[matugen]: https://github.com/InioX/matugen
[dms-greeter]: https://github.com/duxlabs-dev/dux-greeter
[greetd]: https://git.sr.ht/~kennylevinsen/greetd
[catppuccin]: https://github.com/catppuccin/catppuccin
[catppuccin-nix]: https://github.com/catppuccin/nix
[stylix]: https://github.com/nix-community/stylix
[nerd-fonts]: https://www.nerdfonts.com
[zsh]: https://www.zsh.org
[p10k]: https://github.com/romkatv/powerlevel10k
[starship]: https://starship.rs
[atuin]: https://atuin.sh
[fzf]: https://github.com/junegunn/fzf
[zoxide]: https://github.com/ajeetdsouza/zoxide
[eza]: https://github.com/eza-community/eza
[direnv]: https://direnv.net
[nix-direnv]: https://github.com/nix-community/nix-direnv
[comma]: https://github.com/nix-community/comma
[nix-index-database]: https://github.com/nix-community/nix-index-database
[kitty]: https://sw.kovidgoyal.net/kitty
[ghostty]: https://ghostty.org
[tmux]: https://github.com/tmux/tmux
[zed]: https://zed.dev
[cmatrix]: https://github.com/abishekvashok/cmatrix
[figlet]: http://www.figlet.org/
[ttyper]: https://github.com/max-niederman/ttyper
[yt-dlp]: https://github.com/yt-dlp/yt-dlp/
[ani-cli]: https://github.com/pystardust/ani-cli
[rustup]: https://www.rustup.rs/
[go]: https://go.dev/
[lazygit]: https://github.com/jesseduffield/lazygit
[helix]: https://helix-editor.com
[micro]: https://micro-editor.github.io
[vscodium]: https://github.com/VSCodium/vscodium
[zen]: https://zen-browser.app
[mullvad-browser]: https://mullvad.net/en/browser
[helium]: https://github.com/schembriaiden/helium-browser-nix-flake
[ark]: https://invent.kde.org/utilities/ark
[dolphin]: https://invent.kde.org/system/dolphin
[ffmpeg]: https://www.ffmpeg.org/
[nautilus]: https://apps.gnome.org/Nautilus
[nautilus-open-any-terminal]: https://github.com/Stunkymonkey/nautilus-open-any-terminal
[mpv]: https://mpv.io
[spotify]: https://www.spotify.com
[spicetify]: https://github.com/Gerg-L/spicetify-nix
[freetube]: https://freetubeapp.io
[gpu-screen-recorder]: https://git.dec05eba.com/gpu-screen-recorder
[quick-capture]: https://github.com/hthienloc/dms-plugins
[wallpaper-carousel]: https://github.com/motor-dev/wallpaperCarousel
[linux-wallpaperengine]: https://github.com/Almamu/linux-wallpaperengine
[dms-wallpaperengine]: https://github.com/sgtaziz/dms-wallpaperengine
[blender]: https://www.blender.org
[krita]: https://krita.org
[affinity-nix]: https://github.com/mrshmllow/affinity-nix
[artcraft]: https://github.com/storytold
[reaper]: https://www.reaper.fm
[easyeffects]: https://github.com/wwmm/easyeffects
[sws]: https://www.sws-extension.org
[reapack]: https://reapack.com
[tone3000]: https://www.tone3000.com/plugin
[tonkatsu-box]: https://github.com/hacan359/tonkatsu_box
[guitarix]: https://guitarix.org
[qpwgraph]: https://gitlab.freedesktop.org/rncbc/qpwgraph
[katana-fxfloorboard]: https://github.com/gumtown/Katana-MK2-FxFloorBoard
[goofcord]: https://github.com/Milkshiift/GoofCord
[vesktop]: https://github.com/Vencord/Vesktop
[nixcord]: https://github.com/KaylorBen/nixcord
[ferdium]: https://ferdium.org
[thunderbird]: https://www.thunderbird.net
[obsidian]: https://obsidian.md
[scrcpy]: https://github.com/Genymobile/scrcpy
[flutter]: https://flutter.dev
[gradle]: https://www.gradle.org/
[yazi]: https://github.com/sxyazi/yazi
[dux-files]: https://github.com/duxlabs-dev/dux-files
[arrpc]: https://arrpc.openasar.dev
[video-trimmer]: https://gitlab.gnome.org/YaLTeR/video-trimmer
[constrict]: https://gitlab.gnome.org/World/Constrict
[moku]: https://github.com/moku-project/Moku
[flaresolverr]: https://github.com/FlareSolverr/FlareSolverr
[suwayomi]: https://github.com/Suwayomi/Suwayomi-Server
[boorusama]: https://github.com/khoadng/Boorusama
[gocryptfs]: https://nuetzlich.net/gocryptfs/
[resources]: https://gitlab.gnome.org/GNOME/Incubator/resources
[polkit]: https://github.com/polkit-org/polkit
[quickshell]: https://quickshell.org
[streamlink-twitch-gui]: https://github.com/streamlink/streamlink-twitch-gui
[feedback]: https://github.com/got-feedBack/feedBack-desktop
[rocksmith]: https://store.steampowered.com/app/221680/
[pipeasio]: https://github.com/M0n7y5/pipeasio
[rs-asio]: https://github.com/mdias/rs_asio
[streamlink]: https://streamlink.github.io/
[homebank]: https://www.gethomebank.org
[fcitx5]: https://github.com/fcitx/fcitx5
[mozc]: https://github.com/fcitx/mozc
[innoextract]: https://constexpr.org/innoextract
[cabextract]: https://www.cabextract.org.uk
[mdf2iso]: https://salsa.debian.org/debian/mdf2iso
[steam]: https://store.steampowered.com
[heroic]: https://heroicgameslauncher.com
[prismlauncher]: https://prismlauncher.org
[faugus-launcher]: https://github.com/Faugus/faugus-launcher
[gamemode]: https://github.com/FeralInteractive/gamemode
[mangohud]: https://github.com/flightlessmango/MangoHud
[goverlay]: https://github.com/benjamimgois/goverlay
[r2modman]: https://github.com/ebkr/r2modmanPlus
[protonplus]: https://github.com/vysp3r/proton-plus
[smm]: https://github.com/satisfactorymodding/SatisfactoryModManager
[antimicrox]: https://github.com/AntiMicroX/antimicrox
[lutris]: https://lutris.net
[rpob]: https://pathofbuilding.community
[twintail]: https://github.com/TwintailTeam/TwintailLauncher
[hytale]: https://hytale.com
[easyrpg]: https://easyrpg.org/
[xsystem4]: https://github.com/nunuhara/xsystem4
[rmo]: https://github.com/RokyZevon/RelinkModOrganizer
[reloaded-ii]: https://github.com/Reloaded-Project/Reloaded-II
[ludusavi]: https://github.com/mtkennerly/ludusavi
[retroshelf]: https://github.com/votex09/retroshelf
[sunshine]: https://github.com/LizardByte/Sunshine
[moonlight]: https://moonlight-stream.org
[claude-code]: https://github.com/anthropics/claude-code
[claude-desktop]: https://code.claude.com/docs/en/desktop-linux
[opencode]: https://github.com/opencode-ai/opencode
[opencode-desktop]: https://opencode.ai
[pi]: https://pi.dev/
[lmstudio]: https://lmstudio.ai
[llama-swap]: https://github.com/mostlygeek/llama-swap
[open-webui]: https://github.com/open-webui/open-webui
[ribbon]: https://github.com/robonuggets/ribbon
[claude-skins]: https://github.com/hellosverre/claude-skins
[claude-filetree]: https://github.com/data-goblin/claude-code-filetree
[savvy-progress]: https://github.com/JohnnyVizz/claude-kit/tree/main/plugins/savvy-progress
[impeccable]: https://impeccable.style
[claude-playground]: https://github.com/anthropics/claude-code-playground/tree/main/claude-code/mods
[docker]: https://www.docker.com
[mullvad]: https://mullvad.net
[resolved]: https://www.freedesktop.org/software/systemd/man/systemd-resolved.html
[networkmanager]: https://networkmanager.dev
[bluez]: https://bluez.github.io/
[cups]: https://openprinting.github.io/cups/
[avahi]: http://avahi.org
[clamav]: https://www.clamav.net
[howdy]: https://github.com/boltgolt/howdy
[bleachbit]: https://bleachbit.sourceforge.net
[keepassxc]: https://keepassxc.org/
[syncthing]: https://syncthing.net/
[keyd]: https://github.com/rvaiya/keyd
[lact]: https://github.com/ilya-zlobintsev/LACT
[gnome-keyring]: https://wiki.gnome.org/Projects/GnomeKeyring
[luks]: https://gitlab.com/cryptsetup/cryptsetup
[systemd-boot]: https://www.freedesktop.org/software/systemd/man/systemd-boot.html
[cachyos-kernel]: https://github.com/CachyOS/linux-cachyos
[scx]: https://github.com/sched-ext/scx
[alejandra]: https://github.com/kamadorueda/alejandra
[nh]: https://github.com/nix-community/nh
[nirius]: https://git.sr.ht/~tsdh/nirius
[pipewire]: https://pipewire.org
[nix-flatpak]: https://github.com/gmodena/nix-flatpak
[flatseal]: https://github.com/tchx84/Flatseal
[apparmor]: https://apparmor.net
[auditd]: https://github.com/linux-audit/audit-userspace
[stevenblack]: https://github.com/StevenBlack/hosts
[daita]: https://mullvad.net/en/vpn/daita
[arkenfox]: https://github.com/arkenfox/user.js
[securefox]: https://github.com/yokoffing/Betterfox
[openssh]: https://www.openssh.com/
[fail2ban]: https://www.fail2ban.org/
[gamescope]: https://github.com/ValveSoftware/gamescope

## Structure

**Layout:** top-level directories and what lives in each:

```
flake.nix                         # one system per folder in machines/
setup.sh                          # sets up a new computer, or adds a person
lib/settings.nix                  # reads and checks the settings files
machines/
  ├── _template/                  # copied for a new computer
  └── {eclipse,legion}/           # my machine configs
        ├── settings.nix          # machine toggles, and who logs in
        ├── default.nix           # machine entry
        ├── hardware/             # hardware-configuration.nix, GPU, storage, swapfile (laptop)
        ├── wm/                   # per-machine WM settings, monitors included
        ├── games/                # games installed on that machine's drives (desktop)
        └── minecraft-servers/    # GTNH + TerraFirmaGreg servers (laptop)
users/
  ├── _template/                  # copied for a new person
  └── warpledge/                  # my apps, on every machine
modules/
  ├── default.nix                 # NixOS + one home-manager config per user
  ├── nixos/                      # system modules
  ├── home/                       # user modules
  ├── theme/                      # matugen templates, DMS theme, GTK, Qt, fonts
  └── wm/                         # window managers
docs/                             # notes and guides
  ├── guide/                      # how-tos, shown in Omni Settings' Docs tab
  ├── gaming/                     # launch options, also in the Docs tab
  ├── nixpkgs/                    # packages switched off after an update broke them
  ├── security/ wm/               # security and window manager notes
  ├── todo/                       # planned work
  └── personal/                   # notes for hardware and games only I use
```

How everything is wired:

```
flake.nix
  → lib/settings.nix                         # Read the machine's settings and its users'
  → machines/<name>/default.nix              # Pick the machine
    → modules/default.nix                    # Wire up the system + each user's config
      → modules/{nixos,home}/                # Load only the enabled modules
      → modules/wm/${windowManager}/         # Load only the active window manager
```

## Flake Inputs

| Input | Purpose |
| --- | --- |
| [`nixpkgs`](https://github.com/NixOS/nixpkgs) (`nixos-unstable`) | Main package set |
| [`home-manager`](https://github.com/nix-community/home-manager) | User environment management |
| [`nur`](https://github.com/nix-community/NUR) | NixOS User Repository |
| [`niri`](https://github.com/epireyn/niri-flake) (epireyn/niri-flake) | Niri WM |
| [`dms`](https://github.com/duxlabs-dev/dux-shell) (duxlabs-dev, stable) | Dux Shell (formerly DankMaterialShell) |
| [`dms-plugin-registry`](https://github.com/duxlabs-dev/dux-plugin-registry) | Dux Shell plugins (Quick Capture, AMD GPU monitor, Wallpaper Carousel, Linux Wallpaper Engine) |
| [`dux-files`](https://github.com/duxlabs-dev/dux-files) | Dux Files, standalone file manager from Dux Labs |
| [`dux-greeter`](https://github.com/duxlabs-dev/dux-greeter) | Login screen that matches Dux Shell |
| [`stylix`](https://github.com/nix-community/stylix) | Fonts and cursor |
| [`catppuccin`](https://github.com/catppuccin/nix) | Catppuccin boot splash |
| [`nixcord`](https://github.com/kaylorben/nixcord) | GoofCord / Vesktop / Vencord |
| [`spicetify-nix`](https://github.com/gerg-l/spicetify-nix) | Spotify theming |
| [`zen-browser`](https://github.com/0xc000022070/zen-browser-flake) | Zen Browser |
| [`helium`](https://github.com/schembriaiden/helium-browser-nix-flake) | Helium Browser |
| [`moku`](https://github.com/moku-project/Moku) (pinned release) | Moku reader for manga, light novels and anime, built from source |
| [`tsunagu`](https://github.com/moku-project/Tsunagu) (pinned release) | Moku's extension backend, bumped together with `moku` |
| [`retroshelf`](https://github.com/votex09/retroshelf) (main) | RetroShelf, built from source |
| [`cachyos-kernel`](https://github.com/xddxdd/nix-cachyos-kernel) | CachyOS kernel |
| [`nix-flatpak`](https://github.com/gmodena/nix-flatpak) | Declarative Flatpak management |
| [`claude-code`](https://github.com/sadjow/claude-code-nix) | Claude Code, packaged so it updates without waiting on nixpkgs |
| [`claude-desktop`](https://github.com/danielbodart/claude-desktop) | Anthropic's Linux .deb of the Claude desktop app, patched for NixOS and bumped from the signed apt index |
| [`nix-index-database`](https://github.com/nix-community/nix-index-database) | Prebuilt weekly nix-index database for comma and the command-not-found hint |
| [`mcp-nixos`](https://github.com/utensils/mcp-nixos) | MCP server that lets AI tools search nixpkgs and NixOS options |
| [`affinity-nix`](https://github.com/mrshmllow/affinity-nix) | Affinity Suite v3 (Photo, Designer, Publisher) via Wine |
