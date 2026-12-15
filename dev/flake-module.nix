{
  inputs,
  self,
  ...
}:
let
  citationsFor = pkgs: import ../nix/citations.nix { inherit pkgs; };
in
{
  imports = [
    inputs.devshell.flakeModule
    inputs.treefmt-nix.flakeModule
  ];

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
        text = builtins.readFile ../tests/skill-citations-tests.sh;
      };

      markdownSentencePerLinePkg = inputs.document-skills.packages.${system}.markdown-sentence-per-line;

      plansPkg = inputs.declarative-plans.packages.${system}.plans;
    in
    {
      # This repo's own skills, a fixture citing pitch-io/uix (whose GitHub
      # releases are named by commit hash), unit/e2e tests, and plan validation.
      checks =
        citations.checks { root = ../.; }
        // citations.checks {
          root = ../.;
          skillsDir = "tests/fixtures";
        }
        // {
          # Unit and offline end-to-end tests of skill-citations.
          skill-citations-tests =
            let
              src = pkgs.lib.fileset.toSource {
                root = ../.;
                fileset = pkgs.lib.fileset.unions [
                  ../scripts
                  ../tests/unit
                ];
              };
            in
            pkgs.runCommand "skill-citations-tests" { nativeBuildInputs = [ pkgs.babashka ]; } ''
              bb ${src}/tests/unit/skill_citations_test.clj
              touch $out
            '';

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
        };

      devshells.default = {
        name = "skill-authoring-skills";
        motd = "skill-authoring-skills dev shell — run `menu` to list commands\n";

        commands = [
          # skills
          {
            category = "skills";
            name = "skill-citations";
            help = "lock, verify or drift-check a skill's upstream citations";
            package = citations.tool;
          }

          # tests
          {
            category = "tests";
            name = "skill-citations-tests";
            help = "run skill-citations' unit and offline end-to-end tests";
            package = citationsTests;
          }
        ];

        packages = [
          markdownSentencePerLinePkg
          plansPkg
          pkgs.babashka
        ];
      };

      treefmt = {
        projectRootFile = "flake.nix";
        programs = {
          nixfmt.enable = true;
          yamlfmt.enable = true;
        };
        settings.formatter.markdown-sentence-per-line = {
          command = pkgs.lib.getExe markdownSentencePerLinePkg;
          includes = [ "*.md" ];
        };
      };
    };
}
