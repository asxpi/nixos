# A second boot entry, "dev-kernel", running the newest mainline release
# candidate (linuxPackages_testing) for kernel development: reproduce and
# test against what will become the next release. Only the kernel differs
# from the default entry. Pick the entry in the boot menu.
#
# The kernel comes from its own nixpkgs input so it can be bumped to a new
# RC without updating the rest of the system:
#   nix flake update nixpkgs-kernel
{ inputs, lib, pkgs, ... }:

let
  kernelPkgs = inputs.nixpkgs-kernel.legacyPackages.${pkgs.stdenv.hostPlatform.system};
in
{
  specialisation.dev-kernel.configuration = {
    system.nixos.tags = [ "dev-kernel" ];

    boot.kernelPackages = lib.mkForce kernelPkgs.linuxPackages_testing;
  };

  # Enter the kernel dev shell (~/Code/projects/linux/.nix) when cd'ing into
  # the linux tree from outside it. The shell sets KDEV, so it never nests,
  # and leaving it does not re-enter while still inside the tree.
  programs.zsh.interactiveShellInit = ''
    kdev_auto() {
      local root=~/Code/projects/linux
      [[ -z $KDEV && $PWD/ == $root/* && $OLDPWD/ != $root/* ]] &&
        nix develop path:$root/.nix
    }
    chpwd_functions+=(kdev_auto)
  '';
}
