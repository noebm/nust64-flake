{

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
    crane.url = "github:ipetkov/crane";

    nust64-src = {
      url = "github:rust-n64/nust64";
      flake = false;
    };
  };

  outputs =
    {
      flake-utils,
      nixpkgs,
      crane,
      nust64-src,
      ...
    }:
    flake-utils.lib.eachDefaultSystem (
      system:

      let
        pkgs = import nixpkgs { inherit system; };

        inherit (pkgs) lib;

        craneLib = crane.mkLib pkgs;

        nust64 =
          let
            src = lib.cleanSourceWith {
              src = lib.cleanSource nust64-src;
              filter =
                path: type:
                let
                  # Note: There are binary *.z64 files included in the src/ directory.
                  isZ64 = builtins.match ".*\\.z64$" path != null;
                in
                craneLib.filterCargoSources path type || isZ64;
            };

          in
          craneLib.buildPackage {
            inherit src;

            pname = "nust64";
            version = "git";

            strictDeps = true;

            # Note: We use a regenerated / updated lock file because otherwise
            # crane tries to update the lockfile during `cargo check` and fails.
            cargoLock = ./Cargo.lock;
          };

      in
      {
        packages.default = nust64;
      }
    );
}
