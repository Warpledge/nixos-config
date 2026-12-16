#=====================================================================#
# SCREEN MCP - DESKTOP CAPTURE AND INPUT SERVER PACKAGE
#=====================================================================#
#- Shared by shared/mcp.nix and opencode/opencode.nix so both launch the same wrapper
{pkgs}: let
  runtime = [
    pkgs.python3
    pkgs.grim
    pkgs.tesseract
    pkgs.ydotool
  ];
in
  pkgs.writeShellApplication {
    name = "screen-mcp";
    runtimeInputs = runtime;
    text = ''
      exec python3 ${./screen_mcp.py} "$@"
    '';
  }
