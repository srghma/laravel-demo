{
  description = "php environment";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
  };

  outputs =
    {
      self,
      nixpkgs,
    }:

    let
      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];

      forEachSupportedSystem =
        f:
        nixpkgs.lib.genAttrs supportedSystems (
          system:
          f {

            pkgs = import nixpkgs { inherit system; };

          }
        );
    in
    {
      devShells = forEachSupportedSystem (
        { pkgs }:
        let
          php = (
            pkgs.php85.withExtensions (
              { all, enabled }:
              enabled
              ++ (with all; [
                redis
                xdebug
                pdo_pgsql
                pgsql
              ])
            )
          );
          frankenphp = pkgs.frankenphp.override {
            php = php; # Override the php dependency for frankenphp
          };
        in
        {
          default = pkgs.mkShell {
            packages = [
              frankenphp
              php.packages.composer
              php.packages.phpinsights
              php.packages.phpmd
              php
              pkgs.phpactor
            ];

            shellHook = ''
              export SHELL=/run/current-system/sw/bin/bash

              export PATH="./vendor/bin/:$HOME/.config/composer/vendor/bin:$PATH"
            '';
          };

        }
      );
    };
}
