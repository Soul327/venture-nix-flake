{ lib, stdenv, fetchurl, autoPatchelfHook, makeWrapper, addDriverRunpath
, alsa-lib, dbus, fontconfig, libdrm, libgbm, libpulseaudio, libsecret, libva
, libxkbcommon, pipewire, systemdLibs, vulkan-loader, wayland, libx11, libxext
, xdg-utils, steam-run
}:

let
  version = "0.3.1";
  sources = {
    x86_64-linux = {
      arch = "x86_64";
      hash = "sha256-vw98Yr/WO47GeSDXb3sizkp5DeID+Q0Z21T99SyW11k=";
    };
    aarch64-linux = {
      arch = "aarch64";
      hash = "sha256-9KhL5Zt3G7bj5zK9hntq/jE5+RL+mcwr+VhA55fAUbM=";
    };
  };
  source = sources.${stdenv.hostPlatform.system}
    or (throw "venture: unsupported system ${stdenv.hostPlatform.system}");
in
stdenv.mkDerivation {
  pname = "venture";
  inherit version;

  src = fetchurl {
    url = "https://github.com/Villagers654/Venture/releases/download/v${version}/Venture-${version}-linux-${source.arch}.tar.gz";
    inherit (source) hash;
  };

  nativeBuildInputs = [ autoPatchelfHook makeWrapper ];
  buildInputs = [ stdenv.cc.cc.lib ];

  # Venture loads these with dlopen, so they are not in the ELF headers.
  appendRunpaths = [ "${addDriverRunpath.driverLink}/lib" ] ++ map (p: "${lib.getLib p}/lib") [
    alsa-lib dbus fontconfig libdrm libgbm libpulseaudio libsecret libva
    libxkbcommon pipewire stdenv.cc.cc systemdLibs vulkan-loader wayland libx11 libxext
  ];

  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/opt/venture $out/bin
    cp -a . $out/opt/venture/
    mv $out/opt/venture/share $out/share

    # Start inside steam-run: SteamVR's OpenXR client needs a standard Linux
    # library layout. The launcher still finds its files next to the real binary.
    makeWrapper ${lib.getExe steam-run} $out/bin/venture \
      --add-flags $out/opt/venture/venture \
      --suffix PATH : ${lib.makeBinPath [ xdg-utils ]}

    runHook postInstall
  '';

  meta = {
    description = "Play Meta Quest games on PC VR and non-Meta headsets";
    homepage = "https://venture-emu.org/";
    license = lib.licenses.gpl3Plus;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = builtins.attrNames sources;
    mainProgram = "venture";
  };
}