{
  lib,
  fetchurl,
  appimageTools,
  makeWrapper,
  webkitgtk_4_1,
}:

let
  pname = "quiet-md";
  version = "0.2.16";

  src = fetchurl {
    url = "https://github.com/s1dashu/quiet-md/releases/download/v${version}/quiet-md-${version}-x86_64.AppImage";
    hash = "sha256-s/mfvydHa4mS1Ni9aRn8JA/k5WaIBaAdA9ly0hcrZvM=";
  };

  appimageContents = appimageTools.extract {
    inherit pname version src;
  };
in
appimageTools.wrapType2 {
  inherit pname version src;

  nativeBuildInputs = [ makeWrapper ];

  # Enables in-app printing and PDF export via system WebKitGTK 4.1.
  extraPkgs = _: [
    webkitgtk_4_1
  ];

  extraInstallCommands = ''
    # Desktop entry (point Exec at the wrapped binary and drop AppImage metadata)
    install -Dm444 ${appimageContents}/com.s1dashu.quietmd.desktop \
      $out/share/applications/com.s1dashu.quietmd.desktop
    substituteInPlace $out/share/applications/com.s1dashu.quietmd.desktop \
      --replace-fail 'Exec=quiet_md %U' 'Exec=quiet-md %U'
    sed -i '/^X-AppImage-Version=/d' $out/share/applications/com.s1dashu.quietmd.desktop

    # Application icon
    install -Dm444 \
      ${appimageContents}/usr/share/icons/hicolor/512x512/apps/com.s1dashu.quietmd.png \
      $out/share/icons/hicolor/512x512/apps/com.s1dashu.quietmd.png

    # Disable all telemetry and crash reporting declaratively
    wrapProgram $out/bin/quiet-md \
      --set DO_NOT_TRACK 1 \
      --set QUIET_NO_TELEMETRY 1 \
      --set QUIET_NO_CRASH_REPORTS 1

    # CLI wrapper (inherits telemetry opt-outs via quiet-md)
    cat > $out/bin/quiet <<EOF
    #!/bin/sh
    exec $out/bin/quiet-md --cli "\$@"
    EOF
    chmod +x $out/bin/quiet
  '';

  meta = {
    description = "Local-first Markdown and rich notes editor built with Rust + GPUI";
    homepage = "https://quiet.md";
    license = lib.licenses.mit;
    platforms = [ "x86_64-linux" ];
    mainProgram = "quiet-md";
  };
}
