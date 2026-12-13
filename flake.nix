{
description = "wamu_M's Nix Server Config";
inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";

    nix-flatpak.url = "github:gmodena/nix-flatpak?ref=latest";

    sops-nix = {
        url = "github:Mic92/sops-nix";
        inputs.nixpkgs.follows = "nixpkgs";
    };
};
outputs = { self, nixpkgs, home-manager, sops-nix, ... }@inputs:
let
    lib = nixpkgs.lib;

    hostEntries = builtins.readDir ./hosts;
    hosts = lib.filter 
        (name: 
            hostEntries.${name} == "directory"
         && builtins.pathExists ( ./hosts + "/${name}/configuration.nix"))
        (builtins.attrNames hostEntries);

    systemForHost = host: {
        # carolus = "x86_64-linux";
        # petrus  = "x86_64-linux";
    }.${host} or "x86_64-linux";
    
    mkHost = host: lib.nixosSystem {
        system = systemForHost host;
        specialArgs = { inherit inputs; };

        modules = [
            ./hosts/common
            ./hosts/${host}/configuration.nix
        ];
    };
in
{
    nixosConfigurations = lib.genAttrs hosts mkHost;
};
}
