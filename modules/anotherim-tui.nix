# another-im-tui: terminal XMPP client, prebuilt release binary
# (glibc only, rest static). Patched to the Nix glibc, so it does not
# rely on nix-ld. https://dev.another.im/another-im/anotherim-tui/releases
{ pkgs, ... }:

let
  version = "0.2.0";
  anotherim-tui = pkgs.stdenv.mkDerivation {
    pname = "another-im-tui";
    inherit version;
    src = pkgs.fetchurl {
      url = "https://dev.another.im/another-im/anotherim-tui/releases/download/v${version}/another-im-tui-${version}-linux-x86_64";
      hash = "sha256-P74b9Gu5JCxbgLE0qxtU9OSKL7dvm/TSB7QhhUVtgFw=";
    };
    dontUnpack = true;
    nativeBuildInputs = [ pkgs.autoPatchelfHook ];
    installPhase = "install -Dm755 $src $out/bin/another-im-tui";
  };
in
{
  environment.systemPackages = [ anotherim-tui ];
}
