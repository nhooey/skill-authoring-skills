{
  description = "skill-authoring: agent skill conventions for router/umbrella layouts, startup description budgets, harness-specific and conditional splits, and frontier-first capability tiers";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    agent-skills-nix = {
      url = "github:nhooey/agent-skills-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, agent-skills-nix, ... }@inputs:
    agent-skills-nix.lib.mkSkillFlake {
      inherit nixpkgs;
      source = import ../../source.nix;
      skillName = "skill-authoring";
      description = "Agent skill authoring conventions: router/umbrella layout with references/, terse startup description budgets, harness-specific and conditional splits, and frontier-first capability tiers";
      extraDirs = [
        "harness"
        "model-tiers"
      ];
      src = ./.;
    };
}
