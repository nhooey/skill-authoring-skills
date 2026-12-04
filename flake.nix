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
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Provides `packages.<system>.plans` for `checks.<system>.plans`.
    software-design-skills = {
      url = "github:nhooey/software-design-skills";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        systems.follows = "systems";
        flake-parts.follows = "flake-parts";
        treefmt-nix.follows = "treefmt-nix";
        agent-skills-nix.follows = "agent-skills-nix";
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
      # Every skill under ./skills, built into per-skill packages plus the
      # base install/preview apps. The aggregate is named by owner + topic,
      # since the owner-wide `agent-skills-nhooey-all` collides across every
      # nhooey repo.
      base = agent-skills-nix.lib.mkAllSkillsFlake {
        inherit nixpkgs;
        source = import ./source.nix;
        skillsDir = ./skills;
        name = "agent-skills-nhooey-skill-authoring-all";
      };

      citationsFor = pkgs: import ./nix/citations.nix { inherit pkgs; };
    in
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = import inputs.systems;
      imports = [
        inputs.agent-skills-nix.flakeModules.devshellSkills
        inputs.treefmt-nix.flakeModule
      ];

      agent-skills-nix.devshellSkills.name = "skill-authoring-skills";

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

          citationsTests = pkgs.writeShellApplication {
            name = "skill-citations-tests";
            runtimeInputs = [
              pkgs.babashka
              pkgs.git
            ];
            text = builtins.readFile ./scripts/skill-citations-tests.sh;
          };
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

          # This repo's own skills, and a fixture citing pitch-io/uix, whose
          # GitHub releases are named by commit hash.
          checks =
            citations.checks { root = ./.; }
            // citations.checks {
              root = ./.;
              skillsDir = "tests/skills";
            }
            // {
              # Unit and offline end-to-end tests of skill-citations.
              skill-citations-tests =
                let
                  src = pkgs.lib.fileset.toSource {
                    root = ./.;
                    fileset = pkgs.lib.fileset.unions [
                      ./scripts
                      ./tests/unit
                    ];
                  };
                in
                pkgs.runCommand "skill-citations-tests" { nativeBuildInputs = [ pkgs.babashka ]; } ''
                  bb ${src}/tests/unit/skill_citations_test.clj
                  touch $out
                '';

              # Validate the declarative plan tree under agents/plans/.
              plans =
                pkgs.runCommand "skill-authoring-skills-plans-check"
                  {
                    src = pkgs.lib.fileset.toSource {
                      root = ./.;
                      fileset = ./agents/plans;
                    };
                    nativeBuildInputs = [
                      inputs.software-design-skills.packages.${system}.plans
                    ];
                  }
                  ''
                    plans check --plans "$src/agents/plans"
                    touch "$out"
                  '';
            };

          devshells.default.commands = [
            {
              category = "skills";
              name = "skill-citations";
              help = "lock, verify or drift-check a skill's upstream citations";
              package = citations.tool;
            }
            {
              category = "tests";
              name = "skill-citations-tests";
              help = "run skill-citations' unit and offline end-to-end tests";
              package = citationsTests;
            }
          ];

          devshells.default.packages = [ pkgs.babashka ];

          treefmt = {
            projectRootFile = "flake.nix";
            programs = {
              nixfmt.enable = true;
              yamlfmt.enable = true;
            };
          };
        };
    };
}
