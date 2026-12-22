#=====================================================================#
# DESKTOP SYSTEM CONFIGURATION
#=====================================================================#
{
  lib,
  machine,
  ...
}: {
  #--------------------------------------------------------------------#
  #-- Desktop Settings (Top Level)
  #--------------------------------------------------------------------#
  #--- The hostname comes from settings.nix (hostName, else the folder name)

  #--- Bluetooth is bluetooth.enable in settings.nix
  hardware = {
    #--- DDC/CI monitor brightness, for DMS's brightness slider and keys
    i2c.enable = true;
  };
  #--- Every user: access to /dev/i2c-* (above)
  users.users = lib.mapAttrs (_: _: {extraGroups = ["i2c"];}) machine.users;

  #--- `ssh legion`: the laptop beside this desktop, over the LAN
  programs.ssh.extraConfig = ''
    Host legion
      HostName 192.168.55.226
      User ${machine.mainUser}
      IdentityFile ~/.ssh/id_ed25519
      IdentitiesOnly yes
      ConnectTimeout 5
  '';

  #--- CPU Frequency Scaling Optimization for Ryzen 7 5800X3D
  #--- The 5800X3D benefits from staying in performance mode during gaming
  powerManagement = {
    cpuFreqGovernor = "performance";
  };

  #--- Disable suspend (GPU/compositor fails to resume properly on RX 9070 XT)
  systemd.sleep.settings.Sleep.AllowSuspend = lib.mkForce false;
  services.logind.settings.Login = {
    HandleSuspendKey = "ignore";
    HandlePowerKey = "poweroff";
    IdleAction = "ignore";
  };

  #--------------------------------------------------------------------#
  #-- Imports
  #--------------------------------------------------------------------#
  imports =
    [
      ./hardware/gpu.nix
      ./hardware/hardware-configuration.nix
      ./hardware/storage.nix

      ../../modules
    ]
    #--- Disk-unlock lines setup.sh copied from the installer's configuration.nix
    ++ lib.optional (builtins.pathExists ./hardware/boot.nix) ./hardware/boot.nix
    ++ (lib.optional (machine.windowManager == "niri") ./wm/niri.nix);

  #--- Desktop-only home-manager modules: xsystem4, Qwen4 and Muse Glimmer
  #--- always, Tobira (its game sits on /mnt/games) with EasyRPG
  home-manager.users.${machine.mainUser}.imports =
    [./games/xsystem4 ./ai/qwen4.nix ./ai/glimmer.nix]
    ++ lib.optional machine.users.${machine.mainUser}.gaming.easyrpg ./games/tobira-no-densetsu.nix;
}
