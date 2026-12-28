{
  lib,
  fetchurl,
  appimageTools,
  makeWrapper,
}:

let
  pname = "figcraft";
  version = "0.21.0";

  src = fetchurl {
    url = "https://github.com/storytold/figcraft/releases/download/v${version}/figcraft-${version}-linux-x86_64.AppImage";
    hash = "sha256-y7pC5vkXPGjnbbv7weoI4L6XNhkbh2NTrjnpbg5EHic=";
  };

  appimageContents = appimageTools.extract {
    inherit pname version src;
  };
in
appimageTools.wrapType2 {
  inherit pname version src;

  nativeBuildInputs = [ makeWrapper ];

  extraInstallCommands = ''
    mkdir -p $out/share

    # Desktop entry
    install -Dm444 ${appimageContents}/usr/share/applications/ai.storyteller.figcraft.desktop \
      $out/share/applications/ai.storyteller.figcraft.desktop

    # Icons, MIME types and AppStream metadata
    cp -r --no-preserve=mode ${appimageContents}/usr/share/icons $out/share/
    cp -r --no-preserve=mode ${appimageContents}/usr/share/mime $out/share/
    cp -r --no-preserve=mode ${appimageContents}/usr/share/metainfo $out/share/

    # CLI docs, man pages and shell completions
    cp -r --no-preserve=mode ${appimageContents}/usr/share/doc $out/share/
    cp -r --no-preserve=mode ${appimageContents}/usr/share/man $out/share/
    cp -r --no-preserve=mode ${appimageContents}/usr/share/bash-completion $out/share/
    cp -r --no-preserve=mode ${appimageContents}/usr/share/fish $out/share/
    cp -r --no-preserve=mode ${appimageContents}/usr/share/zsh $out/share/

    # CLI wrapper (inherits the AppRun `cli` entry point)
    cat > $out/bin/figcraft-cli <<EOF
    #!/bin/sh
    exec $out/bin/figcraft cli "\$@"
    EOF
    chmod +x $out/bin/figcraft-cli

    # Do not let the AppImage install its own per-user desktop entry; Nix provides it.
    # HOME and XDG_CONFIG_HOME are intentionally left untouched so FigCraft keeps using
    # its existing ~/.config/FigCraft data directory.
    wrapProgram $out/bin/figcraft \
      --set FIGCRAFT_NO_DESKTOP_INTEGRATION 1
  '';

  meta = {
    description = "Open-source interface design and prototyping tool built in Rust";
    homepage = "https://github.com/storytold/figcraft";
    license = with lib.licenses; [
      mit
      asl20
    ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "figcraft";
  };
}
