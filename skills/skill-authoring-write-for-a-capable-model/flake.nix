{
  description = "skill-authoring-write-for-a-capable-model: Claude Code skill for writing skills and subagent briefs for a capable model";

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
      skillName = "skill-authoring-write-for-a-capable-model";
      src = ./.;
    };
}
