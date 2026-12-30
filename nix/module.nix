# The same module for NixOS and Home Manager; they only differ in where packages go.
packagesPath:
{ config, lib, pkgs, ... }:

let
  cfg = config.programs.five-nights-at-freddys-4-demo;
in
{
  options.programs.five-nights-at-freddys-4-demo = {
    enable = lib.mkEnableOption "Five Nights at Freddy's 4 Demo (2015), with Wine. The game itself is added afterwards, with `five-nights-at-freddys-4-demo install`";

    gameFolder = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "$HOME/Games/FiveNightsAtFreddys4Demo";
      description = "The folder the game and your progress are kept in. null means ~/.local/share/five-nights-at-freddys-4-demo.";
    };

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.callPackage ../package.nix { inherit (cfg) gameFolder; };
      defaultText = lib.literalExpression "pkgs.callPackage ./package.nix { inherit (config.programs.five-nights-at-freddys-4-demo) gameFolder; }";
      description = "The package with the launcher, the app menu entry and the icon.";
    };
  };

  config = lib.mkIf cfg.enable (lib.setAttrByPath packagesPath [ cfg.package ]);
}
