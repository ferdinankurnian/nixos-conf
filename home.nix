{ config, pkgs, ... }:

{
 
  # Info basic user
  home.username = "iydheko";  # sesuain sama username lu
  home.homeDirectory = "/home/iydheko";  # sesuain juga
  
  # Jangan lupa ini, penting!
  home.stateVersion = "25.11";  # sesuain sama NixOS version lu
  
  # Install packages khusus user
  home.packages = with pkgs; [
    (writeShellScriptBin "spotify-fixed" ''
        ${pkgs.spotify}/bin/spotify --disable-gpu-compositing "$@"
      '')
  ];

  home.sessionVariables = {
    
  };

  # Setting cursor Adwaita
  home.pointerCursor = {
    name = "Adwaita";
    package = pkgs.adwaita-icon-theme;  # ✅ GANTI JADI INI
    size = 24;
    gtk.enable = true;
    x11.enable = true;
  };

  # GTK theme settings (bonus biar lebih bagus)
  gtk = {
    enable = true;
    theme = {
      name = "Adwaita-dark";  # atau "Adwaita" kalo mau light
      package = pkgs.gnome-themes-extra;
    };
  };

  # Biar home-manager bisa manage dotfiles
  programs.home-manager.enable = true;
}
