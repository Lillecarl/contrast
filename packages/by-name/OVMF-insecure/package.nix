# Copyright 2026 Edgeless Systems GmbH
# SPDX-License-Identifier: BUSL-1.1

# Plain OVMF for the insecure (non-CC) platforms. The SNP firmware (AmdSevX64) only
# boots a kernel that is covered by the SEV hashes table, which doesn't exist without SEV.
{
  lib,
  edk2,
  nasm,
  acpica-tools,
  debug ? false,
}:

edk2.mkDerivation "OvmfPkg/OvmfPkgX64.dsc" {
  name = "OVMF-insecure";

  buildFlags = [
    "-D BUILD_SHELL=FALSE" # We don't want any shell functionality compiled into the firmware.
  ]
  ++ lib.optionals debug [ "-D DEBUG_ON_SERIAL_PORT=TRUE" ];

  buildConfig = if debug then "DEBUG" else "RELEASE";

  nativeBuildInputs = [
    nasm
    acpica-tools
  ];

  hardeningDisable = [
    "format"
    "stackprotector"
    "pic"
    "fortify"
  ];

  postInstall = ''
    mv "$out" tmp
    mkdir -p "$out/FV"
    cp tmp/FV/OVMF.fd "$out/FV"
  '';
}
