{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    minegrub-world-sel-theme.url = "github:Lxtharia/minegrub-world-sel-theme";
    hyprlauncher.url = "github:hyprwm/hyprlauncher";
    spicetify-nix.url = "github:Gerg-L/spicetify-nix";
    
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs @ { nixpkgs, minegrub-world-sel-theme, hyprlauncher, home-manager, spicetify-nix, ... }: let
    system = "x86_64-linux";
    pkgs = nixpkgs.legacyPackages.${system};

    bun-baseline = pkgs.stdenv.mkDerivation rec {
      pname = "bun";
      version = "1.3.2";
    
      src = pkgs.fetchurl {
        url = "https://github.com/oven-sh/bun/releases/download/bun-v${version}/bun-linux-x64-baseline.zip";
        hash = "sha256:7ff09a4a519e8206d60d7b763072cbf3642f8370690165586d303faf21692172";
      };
    
      nativeBuildInputs = [ pkgs.unzip pkgs.autoPatchelfHook ];
      
      buildInputs = with pkgs; [
        stdenv.cc.cc.lib
        zlib
        openssl
      ];
    
      unpackPhase = "unzip $src";
    
      installPhase = ''
        mkdir -p $out/bin
        cp bun-linux-x64-baseline/bun $out/bin/bun
        chmod +x $out/bin/bun
      '';
      
      dontStrip = true;
    };

    # Antigravity IDE
    # Antigravity IDE
    antigravity = pkgs.stdenv.mkDerivation rec {
      pname = "antigravity";
      version = "1.11.2";
    
      src = pkgs.fetchurl {
        url = "https://edgedl.me.gvt1.com/edgedl/release2/j0qc3/antigravity/stable/1.11.2-6251250307170304/linux-x64/Antigravity.tar.gz";
        sha256 = "sha256-0bERWudsJ1w3bqZg4eTS3CDrPnLWogawllBblEpfZLc=";
      };
    
      nativeBuildInputs = [ pkgs.autoPatchelfHook pkgs.makeWrapper ];
      
      buildInputs = with pkgs; [
        stdenv.cc.cc.lib
        glibc
        zlib
        libgcc
        xorg.libX11
        xorg.libXrandr
        xorg.libXcursor
        xorg.libXi
        xorg.libXext
        xorg.libXfixes
        xorg.libXrender
        xorg.libXtst
        xorg.libXdamage
        xorg.libXcomposite
        xorg.libxcb
        xorg.libxkbfile  # INI YANG DITAMBAHIN
        libGL
        alsa-lib
        gtk3
        nss
        nspr
        at-spi2-atk
        cups
        dbus
        expat
        libdrm
        mesa
        pango
        cairo
        gdk-pixbuf
        glib
        atk
      ];
    
      sourceRoot = "Antigravity";
    
      installPhase = ''
        mkdir -p $out/lib/antigravity $out/bin
        
        # Copy semua files
        cp -r * $out/lib/antigravity/
        
        # Make sure executables are executable
        chmod +x $out/lib/antigravity/antigravity
        chmod +x $out/lib/antigravity/chrome_crashpad_handler
        chmod +x $out/lib/antigravity/chrome-sandbox
        
        # Create wrapper
        makeWrapper $out/lib/antigravity/antigravity $out/bin/antigravity \
          --prefix LD_LIBRARY_PATH : "${pkgs.lib.makeLibraryPath buildInputs}" \
          --prefix LD_LIBRARY_PATH : "$out/lib/antigravity" \
          --set ELECTRON_OVERRIDE_DIST_PATH "$out/lib/antigravity"
      '';
      
      dontStrip = true;
      dontPatchELF = false;
    };

  in {
    nixosConfigurations.iydheko-nix = nixpkgs.lib.nixosSystem {
      inherit system;
      specialArgs = { inherit inputs; };
      modules = [
        ./configuration.nix
        minegrub-world-sel-theme.nixosModules.default
        spicetify-nix.nixosModules.default
                
        home-manager.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.users.iydheko = import ./home.nix;
        }
        
        {
          environment.systemPackages = [ 
            bun-baseline
            antigravity
            hyprlauncher.packages.${system}.default
          ];
        }
      ];
    };
  };
}
