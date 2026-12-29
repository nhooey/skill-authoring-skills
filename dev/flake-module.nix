{
  inputs,
  self,
  ...
}:
{
  imports = [
    inputs.devshell.flakeModule
    inputs.treefmt-nix.flakeModule
  ];

  perSystem =
    { pkgs, system, ... }:
    let
      allSkills = self.packages.${system}.agent-skills-nhooey-skill-authoring-all;

      markdownSentencePerLinePkg = inputs.document-skills.packages.${system}.markdown-sentence-per-line;

      plansPkg = inputs.declarative-plans.packages.${system}.plans;
    in
    {
      # Package builds, trigger-description evals, plan graph validation, and
      # mechanical skill / lockfile / manifest / public-leak checks.
      checks = removeAttrs self.packages.${system} [ "default" ] // {
        # Trigger-description regression eval fixtures for umbrella skills.
        trigger-evals-tests =
          let
            src = pkgs.lib.fileset.toSource {
              root = ../.;
              fileset = pkgs.lib.fileset.unions [
                ../skills
                ../tests/fixtures/trigger-evals
                ../tests/unit/test_trigger_evals.py
              ];
            };
          in
          pkgs.runCommand "trigger-evals-tests" { nativeBuildInputs = [ pkgs.python3Minimal ]; } ''
            python3 -I ${src}/tests/unit/test_trigger_evals.py
            touch $out
          '';

        plans =
          pkgs.runCommand "plans-check"
            {
              nativeBuildInputs = [
                plansPkg
                pkgs.jq
              ];
            }
            ''
              set -euo pipefail
              out_json=$(plans -C ${self} check --json)
              echo "$out_json"
              jq -e '.ok == true and (.errors | length == 0) and (.warnings | length == 0)' <<<"$out_json" >/dev/null
              touch "$out"
            '';

        skill-shipped-links = inputs.agent-skills-nix.lib.mkShippedLinksCheck {
          inherit pkgs;
          skills = allSkills;
        };

        skill-budget = inputs.agent-skills-nix.lib.mkBudgetCheck {
          inherit pkgs;
          name = "skill-budget";
          skills = allSkills;
        };

        skill-lock = inputs.agent-skills-nix.lib.mkSkillLockCheck {
          inherit pkgs;
          name = "skill-lock";
          lockFile = ../flake.lock;
        };

        dev-skill-lock = inputs.agent-skills-nix.lib.mkSkillLockCheck {
          inherit pkgs;
          name = "dev-skill-lock";
          lockFile = ./flake.lock;
        };

        skills-manifest = inputs.agent-skills-nix.lib.mkSkillsManifestCheck {
          inherit pkgs;
          manifestFile = ../.agents/skills.yaml;
        };

        public-leak = inputs.agent-skills-nix.lib.mkPublicLeakCheck {
          inherit pkgs;
          paths = [
            ../AGENTS.md
            ../README.md
            ../plans
            ../skills
            ../tests
          ];
        };
      };

      devshells.default = {
        devshell = {
          name = "skill-authoring-skills";
          motd = "skill-authoring-skills dev shell — run `menu` to list commands\n";
          startup.skills-hint.text = inputs.agent-skills-nix.lib.devShellSkillsHint;
        };

        commands = [
          # ci
          {
            category = "ci";
            name = "check";
            help = "run all flake checks";
            command = "nix flake check";
          }

          # dev
          {
            category = "dev";
            name = "fmt";
            help = "format Nix, Python, YAML, and Markdown files with treefmt";
            command = "nix fmt";
          }

          # maintenance
          {
            category = "maintenance";
            name = "update-flake";
            help = "update root and dev flake.lock inputs";
            command = "nix flake update && nix flake update --flake ./dev";
          }

          # tests
          {
            category = "tests";
            name = "trigger-evals-tests";
            help = "run trigger-description regression tests";
            command = "python3 -I tests/unit/test_trigger_evals.py";
          }
        ];

        packages = [
          markdownSentencePerLinePkg
          plansPkg
          pkgs.python3Minimal
        ];
      };

      treefmt = {
        projectRootFile = "flake.nix";
        programs = {
          nixfmt.enable = true;
          ruff-format.enable = true;
          yamlfmt.enable = true;
        };
        settings.formatter.markdown-sentence-per-line = {
          command = pkgs.lib.getExe markdownSentencePerLinePkg;
          includes = [ "*.md" ];
        };
      };
    };
}
