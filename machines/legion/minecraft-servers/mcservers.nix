#=====================================================================#
# MCSERVERS - MINECRAFT SERVER PICKER
#=====================================================================#
#- fzf-based picker to start any configured Minecraft server.
#- A terminal fallback: Omni Server is what normally launches and manages them.
#-
#- Commands:
#-   mcservers — Open server picker and launch selected server
{pkgs, ...}: let
  mcservers =
    pkgs.writeShellScriptBin "mcservers"
    # bash
    ''
      choice=$(printf "%s\n" \
        "󰮯  GregTech: New Horizons 2.9.2" \
        "󰮯  GregTech Odyssey 0.6.0-dev33" \
        "󰮯  TerraFirmaGreg Modern 0.13.21" \
      | ${pkgs.fzf}/bin/fzf \
          --prompt="  Select Server > " \
          --height=7 \
          --border \
          --no-info)

      [[ -z "$choice" ]] && exit 0

      case "$choice" in
        *"New Horizons"*)
          exec gtnh
          ;;
        *"Odyssey"*)
          exec gtoserver
          ;;
        *"TerraFirmaGreg"*)
          exec tfg
          ;;
      esac
    '';
in {
  home.packages = [mcservers];
}
