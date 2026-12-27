{ inputs, ... }:
{
  imports = [ "${inputs.files}/flake-module.nix" ];

  perSystem.files.file = {
    "AGENTS/haskell.md".source = ../../coding-agent/rule/haskell.md;
    "fourmolu.yaml".source = ./fourmolu.yaml;
  };
}
