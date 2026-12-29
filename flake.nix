{
  description = "skill-authoring-skills: agent skills for authoring agent skills, as a Nix flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    systems.url = "github:nix-systems/default";
    # `agent-skills-nix` is the builder library, not a skill — it turns skill
    # directories into installable flakes and aggregates them.
    agent-skills-nix = {
      url = "github:nhooey/agent-skills-nix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-parts.follows = "flake-parts";
        systems.follows = "systems";
      };
    };
  };

  outputs =
    {
      nixpkgs,
      flake-parts,
      agent-skills-nix,
      ...
    }@inputs:
    let
      # Every skill under ./skills, built into per-skill packages and the
      # aggregate env. The aggregate is named by owner + topic,
      # since the owner-wide `agent-skills-nhooey-all` collides across every
      # nhooey repo.
      base = agent-skills-nix.lib.mkAllSkillsFlake {
        inherit nixpkgs;
        source = import ./source.nix;
        skillsDir = ./skills;
        name = "agent-skills-nhooey-skill-authoring-all";
        extraDirs = [
          "harness"
          "model-tiers"
        ];
      };
    in
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = agent-skills-nix.lib.defaultSystems;
      # Partition development-only outputs (`checks`, `devShells`, `formatter`)
      # into `./dev`, keeping `treefmt-nix`, `document-skills`, and
      # `declarative-plans` out of the root `flake.lock` for downstream
      # consumers.
      imports = [
        inputs.flake-parts.flakeModules.partitions
      ];

      partitionedAttrs = {
        checks = "dev";
        devShells = "dev";
        formatter = "dev";
      };

      partitions.dev = {
        extraInputsFlake = ./dev;
        module = {
          imports = [
            ./dev/flake-module.nix
          ];
        };
      };

      perSystem =
        { system, ... }:
        {
          packages = base.packages.${system};
        };
    };
}
