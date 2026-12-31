{
  description = "Wittionary's nixOS configuration";

  inputs = {
    # "inputs" defines all the dependencies of this flake
    # NixOS official package source
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    # Home manager
    home-manager = {
      url = "github:nix-community/home-manager";
      # The `follows` keyword in inputs is used for inheritance.
      # Here, `inputs.nixpkgs` of home-manager is kept consistent with
      # the `inputs.nixpkgs` of the current flake,
      # to avoid problems caused by different versions of nixpkgs.
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # hardware
    nixos-hardware = {
      url = "github:NixOS/nixos-hardware/master";
    };

    # remote deploy!
    deploy-rs.url = "github:serokell/deploy-rs";



    # hosts file provider - https://github.com/StevenBlack/hosts#nix-flake
    # stevenblack-hosts.url = "github:StevenBlack/hosts/master";
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      # stevenblack-hosts,
      nixos-hardware,
      deploy-rs,
      ...
    }@inputs:
    let
      inherit (self) outputs;
    in
    {
      # NixOS configuration entrypoint ---------------------------------------------------------------
      # Available through 'nixos-rebuild --flake .#your-hostname'
      nixosConfigurations = {
        # Yoga laptop - mainly for nixOS development
        snowmachine = nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs outputs; };
          # > Our main nixos configuration file <
          modules = [
            ./hosts/snowmachine
            # stevenblack-hosts.nixosModule
          ];
        };

        # hacktop - ThinkPad
        hacktop = nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs outputs; };
          # > Our main nixos configuration file <
          modules = [
            ./hosts/hacktop
            nixos-hardware.nixosModules.lenovo-thinkpad-x250
          ];
        };

        # PC desktop
        starmachine = nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs outputs; };
          modules = [
            ./hosts/starmachine
            # add your model from this list: https://github.com/NixOS/nixos-hardware/blob/master/flake.nix
            nixos-hardware.nixosModules.common-cpu-amd
            nixos-hardware.nixosModules.common-pc
          ];
        };

        # monolith
        monolith = nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs outputs; };
          modules = [
            ./hosts/monolith
            # add your model from this list: https://github.com/NixOS/nixos-hardware/blob/master/flake.nix
          ];
        };

        # bladerunner
        bladerunner = nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs outputs; };
          modules = [
            ./hosts/bladerunner
          ];
        };
      };

      # Standalone home-manager configuration entrypoint ---------------------------------------------------------------
      # Available through 'home-manager --flake .#your-username@your-hostname'
      homeConfigurations = {
        # Yoga laptop - mainly for nixOS development
        "witt@snowmachine" = home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.x86_64-linux; # Home-manager requires 'pkgs' instance
          extraSpecialArgs = { inherit inputs outputs; };
          modules = [
            ./home/global
            ./home/snowmachine.nix
          ];
        };

        # hacktop
        "witt@hacktop" = home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.x86_64-linux; # Home-manager requires 'pkgs' insta>
          extraSpecialArgs = { inherit inputs outputs; };
          modules = [
            ./home/global
            ./home/hacktop.nix
          ];
        };

        # PC Desktop
        "witt@starmachine" = home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.x86_64-linux; # Home-manager requires 'pk>
          extraSpecialArgs = { inherit inputs outputs; };
          modules = [
            ./home/global
            ./home/starmachine.nix
          ];
        };

        # monolith
        "witt@monolith" = home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.x86_64-linux;
          extraSpecialArgs = { inherit inputs outputs; };
          modules = [
            ./home/global
            ./home/monolith.nix
          ];
        };

        # bladerunner
        "witt@bladerunner" = home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.x86_64-linux;
          extraSpecialArgs = { inherit inputs outputs; };
          modules = [
            ./home/global
            ./home/bladerunner.nix
          ];
        };
      };

      # Remote deployments ---------------------------------------------------------------
      deploy.nodes.monolith = {
        hostname = "monolith"; # does this need to be IP for local deploy? Or tshoot mullvad local DNS issue
        profilesOrder = [ "system" "home-manager" ];
        profiles = {
          system = {
            path = deploy-rs.lib.x86_64-linux.activate.nixos self.nixosConfigurations.monolith;
            user = "root";
            sshUser = "witt";
            fastConnection = true;
          };
          home-manager = {
            path = deploy-rs.lib.x86_64-linux.activate.home-manager self.homeConfigurations."witt@monolith";
            user = "witt";
            sshUser = "witt";
            fastConnection = true;
          };
        };
      };
      deploy.nodes.bladerunner = {
        hostname = "bladerunner";
        profilesOrder = [ "system" "home-manager" ];
        profiles = {
          system = {
            path = deploy-rs.lib.x86_64-linux.activate.nixos self.nixosConfigurations.bladerunner;
            user = "root";
            sshUser = "witt";
            fastConnection = true;
          };
          home-manager = {
            path = deploy-rs.lib.x86_64-linux.activate.home-manager self.homeConfigurations."witt@bladerunner";
            user = "witt";
            sshUser = "witt";
            fastConnection = true;
          };
        };
      };

      # This is highly advised and will prevent many possible deploy-rs mistakes
      checks = builtins.mapAttrs (system: deployLib: deployLib.deployChecks self.deploy) deploy-rs.lib;
    };
}
