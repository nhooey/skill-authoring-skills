{
  description = "skill-authoring-skills dev-shell skill set — an isolated sub-flake invoked at RUNTIME by the root devShell, never a root input. The skill source (agent-skills-nixpkgs' skill-collections combination) lives only in THIS flake's lock, so the root skill-authoring-skills stays a leaf with zero skill inputs and transitive consumers never drag the skill mesh in.";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    systems.url = "github:nix-systems/default";

    # `agent-skills-nix` is the builder library, not a skill — it provides
    # `mkDevshellSkillsFlake`.
    agent-skills-nix = {
      url = "github:nhooey/agent-skills-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # agent-skills-nixpkgs' combinations, one per repository family. This repository
    # is a skill collection, so the dev shell takes the `skill-collections`
    # combination as its one skill source.
    agent-skills-nixpkgs-combinations = {
      url = "github:nhooey/agent-skills-nixpkgs?dir=sources/combinations";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        agent-skill-flake.follows = "agent-skills-nix";
      };
    };
  };

  outputs =
    {
      nixpkgs,
      agent-skills-nix,
      agent-skills-nixpkgs-combinations,
      ...
    }@inputs:
    agent-skills-nix.lib.mkDevshellSkillsFlake {
      inherit nixpkgs;
      systems = import inputs.systems;
      name = "skill-authoring-skills-devshell";
      envName = "agent-skills-skill-authoring-skills-devshell";
      sources = [
        { source = agent-skills-nixpkgs-combinations.combinations.skill-collections; }
      ];
    };
}
