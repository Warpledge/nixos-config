#=====================================================================#
# DESKTOP MACHINE SETTINGS
#=====================================================================#
#- Machine-wide settings for the desktop. Apps are chosen per user in
#- users/<name>/settings.nix; machines/_template/settings.nix lists every
#- setting this file can hold.
{
  #--------------------------------------------------------------------#
  #-- Users
  #--------------------------------------------------------------------#
  users = {
    warpledge = {
      gaming.retroshelf = false;
      fileBrowsers.dolphin = false;
      wallpaper = "carousel";
      editors.vscodium = false;
      localAi.edit = null;
      localAi.models = [];
      llamaSwap.enable = false;
      media.moku = true;
      media.boorusama = true;
      defaultApps.fileManager = "duxFiles";
      fileBrowsers.nautilus = true;
      fileBrowsers.yazi = false;
      claudeDesktop.enable = true;
      artcraft.photocraft = false;
      artcraft.lightcraft = false;
      artcraft.vectorcraft = false;
      artcraft.designcraft = false;
      artcraft.figcraft = false;
      artcraft.effectcraft = false;
      artcraft.filmcraft = false;
      artcraft.soundcraft = false;
      artcraft.cadcraft = false;
      artcraft.pdfcraft = false;
      artcraft.wordcraft = false;
      artcraft.gridcraft = false;
      artcraft.deckcraft = false;
      discord.vesktop = true;
      discord.goofcord = false;
      userPackages = {};
      env = {};
      autostart = {};
      mimeTypes = {};
      scrcpy.enable = true;
      audio.reaper = false;
      audio.guitarix = false;
      audio.easyeffects = false;
      dev.go = false;
      dev.node = false;
      dev.rust = false;
      editors.helix = false;
      fileBrowsers.duxFiles = false;
      gaming.satisfactoryModManager = false;
      gaming.r2modman = false;
      gaming.ludusavi = false;
      media.ytDlp = false;
      media.aniCli = false;
      security.keepassxc = false;
      opencodeDesktop.enable = true;
      pi.enable = true;
      openWebui.enable = false;
      claude.plugins.claudeSecurity = false;
      claude.accountSkills.docx = true;
      claude.accountSkills.morning = true;
      claude.accountSkills.pdf = true;
      claude.accountSkills.pptx = true;
      claude.accountSkills.xlsx = true;
      claude.skills.addApp = "on";
      claude.skills.apparmorCheck = "on";
      claude.skills.commit = "on";
      claude.skills.designPicks = "on";
      claude.skills.flakeUpdate = "on";
      claude.skills.handoff = "on";
      claude.skills.mokuBump = "on";
      claude.skills.onboard = "on";
      claude.skills.prReview = "on";
      claude.skills.upstream = "on";
      claude.skillModels.addApp = null;
      claude.skillModels.apparmorCheck = null;
      claude.skillModels.commit = null;
      claude.skillModels.designPicks = null;
      claude.skillModels.flakeUpdate = null;
      claude.skillModels.handoff = null;
      claude.skillModels.mokuBump = null;
      claude.skillModels.onboard = null;
      claude.skillModels.prReview = null;
      claude.skillModels.upstream = null;
      claude.agents.buildTriager = "on";
      claude.agents.docsDriftAuditor = "on";
      claude.agents.proseReviewer = "on";
      claude.agents.publicRepoAuditor = "on";
      claude.agentModels.buildTriager = null;
      claude.agentModels.docsDriftAuditor = null;
      claude.agentModels.proseReviewer = null;
      claude.agentModels.publicRepoAuditor = null;
      windowRules = {
        custom-side-rail-terminal = {
          name = "side-rail-terminal";
          matches = [{app-id = "^side-rail-terminal$";}];
          translucent = true;
        };
        custom-chrome-search-brave-com-ask-default = {
          name = "chrome-search.brave.com__ask-Default";
          matches = [{app-id = "^chrome-search\\.brave\\.com__ask-Default$";}];
          translucent = true;
        };
        custom-chrome-127-0-0-1-ui-default = {
          name = "chrome-127.0.0.1__ui-Default";
          matches = [{app-id = "^chrome-127\\.0\\.0\\.1__ui-Default$";}];
          translucent = true;
        };
      };
      sideRail = {};
      mangohud.show = ["fps"];
      mangohud.position = "top-right";
      mangohud.fontSize = 16;
      mangohud.textColor = "00FF00";
      mangohud.background = 0;
      gpuOffload = [];
      steamGames = {
        "438130" = {launchOptions = "nix-vn-720p %command%";};
        "948740" = {launchOptions = "nix-vn-1080p %command%";};
        "1698960" = {launchOptions = "";};
        "2694490" = {
          launchOptions = "PROTON_FSR4_UPGRADE=1 PROTON_XESS_UPGRADE=1 %command%";
          proton = "Proton-GE Latest";
        };
        "3469850" = {launchOptions = "nix-rpgm %command%";};
        "4256180" = {launchOptions = "nix-vn-768p %command%";};
        "4570720" = {
          launchOptions = "STEAMDECK=1 SteamOS=1 WINEDLLOVERRIDES=\"dwmapi=n,b\" nix-performance %command%";
          proton = "Proton-GE Latest";
        };
        "4732690" = {launchOptions = "PROTON_LOG=1 ENABLE_LAYER_MESA_ANTI_LAG=1 nix-performance %command%";};
      };
      claude.mods.usageBand = true;
      claude.mods.rebuildPrompt = true;
      keybinds = {};
      backups.folder = "~/SyncBackups";
      backups.skip = [];
      claude.mods.blastRadius = false;
      claude.statusLine = false;
      claude.mods.fileTree = false;
      localAi.default = null;
      gaming.pathOfBuilding = true;
      gaming.moonlight = true; # The laptop's screen, over Sunshine
      opencode.skills.addApp = "on";
      opencode.skills.androidDebloatRedo = "on";
      opencode.skills.apparmorCheck = "on";
      opencode.skills.commit = "on";
      opencode.skills.designPicks = "on";
      opencode.skills.disablePackage = "on";
      opencode.skills.flakeUpdate = "on";
      opencode.skills.freetubeSync = "on";
      opencode.skills.gameTroubleshooting = "on";
      opencode.skills.gtnhModUpdates = "on";
      opencode.skills.handoff = "on";
      opencode.skills.mokuBump = "on";
      opencode.skills.onboard = "on";
      opencode.skills.prReview = "on";
      opencode.skills.rpgmSetup = "on";
      opencode.skills.todo = "on";
      opencode.skills.upstream = "on";
      opencode.skills.vnSetup = "on";
      claude.mods.replayTheater = false;
      claude.mods.savvyProgress = false;
      claude.builtins.youShouldKnow = false;
      claude.skills.minecraftTest = "on";
      claude.skillModels.minecraftTest = null;
      opencode.skills.minecraftTest = "on";
    };
  };

  #--------------------------------------------------------------------#
  #-- System (NixOS modules)
  #--------------------------------------------------------------------#
  #--- DO NOT CHANGE
  stateVersion = "25.11";

  #--- Language & Keyboard
  timeZone = "America/Chicago";
  locale = "en_US.UTF-8";
  keyboardLayout = "us";
  consoleKeyMap = "us";

  #--- Caps Lock: Escape when tapped, Ctrl when held
  capsLockRemap = true;

  #--- Window Manager Selection
  # Options: "niri"
  windowManager = "niri";

  #--- Kernel Selection
  # Options: "zen" | "latest" | "xanmod" | "cachyos"
  kernel = "cachyos";

  #--- Mouse Cursor
  # Options: "bibata" | "catppuccin"
  cursor = "bibata";
  cursorSize = 24;

  #--- Local AI Models
  localModels.profile = "rx-9070-xt";

  #--- Bluetooth
  bluetooth.enable = true;

  #--- Printing (CUPS)
  printing.enable = false;

  #--- Firewall: ports other devices may connect to
  firewall.openTCPPorts = [
    7777 # Terraria server
    25566 # GTNH Minecraft server (Omni Server)
  ];
  firewall.openUDPPorts = [];

  #--- Ad & Tracker Blocking (Steven Black hosts list)
  blocklist.enable = true;
  blocklist.extra = ["fakenews" "gambling"];

  #--- Mullvad VPN
  mullvad.enable = true;
  # Apps always routed around the VPN (see nixos/security/mullvad/)
  mullvad.splitTunnel = [
    "steam"
    "heroic"
    "prismlauncher"
    "opencode"
    "claude"
    "claude-desktop"
    "lm-studio"
    "spotify"
    "freetube"
    "ferdium"
    "omni-settings"
    "protonplus"
    "nix-daemon"
    "omni-server"
  ];

  #--- SSH Server
  # Key-only openssh + fail2ban. Add a public key to ssh.authorizedKeys in
  # users/<name>/settings.nix before enabling, or there is no way in.
  ssh.enable = false;

  #--- ClamAV Antivirus
  # Background scanner, definition updates and the ClamTK window
  clamav.enable = false;

  #--- Docker Containerization
  # Docker and Docker Compose; admins join the docker group
  docker = {
    enable = false;
  };

  #--- Suwayomi Manga Server
  # Local manga reader, web UI at http://localhost:4567
  suwayomi.enable = true;

  #--- Syncthing File Sync
  # Peer-to-peer sync, web UI at http://127.0.0.1:8384
  syncthing.enable = true;

  #--- Sunshine Game Streaming
  # Streams games to Moonlight clients on the LAN, web UI at https://localhost:47990
  sunshine.enable = false;

  #--- Flatpak (the Hytale launcher), with Flatseal
  flatpak.enable = true;
  smb.enable = false;
  boot.menu.timeout = 5;
  boot.menu.entries = 10;
  apparmor.enforce = ["evince" "file-roller" "katana-floorboard" "mpv" "obsidian" "streamlink" "tonkatsu-box" "tsunagu" "unrar" "yt-dlp"];
  blocklist.allow = [];
  maintenance.clean = "weekly";
  maintenance.keepDays = 5;
  maintenance.keepGenerations = 10;
  maintenance.optimise = "daily";
  maintenance.updateReminderDays = 30;
  localModels.backend = "vulkan";
  faceAuth.enable = false;
  faceAuth.darkThreshold = 90;
  drives.mounts = [];
  localModels.models = {};
}
