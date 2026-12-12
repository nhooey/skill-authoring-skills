{
  description = "skill-authoring-skills: skills and tools for writing agent skills, as a Nix flake";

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
      inputs.nixpkgs.follows = "nixpkgs";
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
      # Every skill under ./skills, built into per-skill packages plus the
      # base install/preview apps. The aggregate is named by owner + topic,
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

      citationsFor = pkgs: import ./nix/citations.nix { inherit pkgs; };
    in
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = import inputs.systems;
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
            inputs.agent-skills-nix.flakeModules.devshellSkills
          ];
        };
      };

      flake.reconcileScript = base.reconcileScript;

      # For another flake's checks, so its `nix flake check` verifies its
      # skills' citations without depending on the repo the skills cite:
      #
      #   checks = skill-authoring-skills.lib.citationChecks { inherit pkgs; root = ./.; };
      #
      # `citationChecks` gives one `citations-<skill>` check per directory
      # under `root`/`skillsDir` (default "skills") with a
      # citations.lock.json; `citationCheck` builds one, for a skill at
      # `root`/`skill`.
      flake.lib = {
        citationChecks =
          {
            pkgs,
            root,
            skillsDir ? "skills",
          }:
          (citationsFor pkgs).checks { inherit root skillsDir; };
        citationCheck =
          {
            pkgs,
            root,
            skill,
          }:
          (citationsFor pkgs).check { inherit root skill; };
      };

      perSystem =
        { pkgs, system, ... }:
        let
          citations = citationsFor pkgs;
        in
        {
          packages = base.packages.${system} // {
            skill-citations = citations.tool;
          };

          apps = base.apps.${system} // {
            skill-citations = {
              type = "app";
              program = pkgs.lib.getExe citations.tool;
              meta.description = "Lock, verify or drift-check a skill's upstream citations";
            };
          };
        };
    };
}
