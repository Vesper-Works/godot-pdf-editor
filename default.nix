let
  unstable = import (fetchTarball "https://channels.nixos.org/nixos-unstable/nixexprs.tar.xz") { };
in
{ nixpkgs ? import <nixpkgs> {} }:
with nixpkgs;

stdenv.mkDerivation {
  name = "godot-pdf-editor";
  src = ./.;
  nativeBuildInputs = [ scons pkg-config];
  buildInputs = [ unstable.podofo unstable.podofo.dev  ];
  buildPhase = "scons";
  installPhase = ''
  mkdir -p $out/bin
  cp bin/libgdexample* $out/bin
  '';
  NIX_PODOFO_INCLUDE = "${unstable.podofo.dev}/include";
  NIX_PODOFO_LIB = "${unstable.podofo}/lib";
}
