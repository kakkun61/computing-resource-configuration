args@{ lib, ... }:
let
  haskell = lib.setDefaultModuleLocation ./haskell/flake-module.nix (
    import ./haskell/flake-module.nix args
  );
in
{
  flake.flakeModules = {
    inherit haskell;
    default = haskell;
  };
}
