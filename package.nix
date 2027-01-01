{ lib
, stdenv
, makeWrapper
, makeDesktopItem
, copyDesktopItems
, winePackages
  # Not called "wine", or callPackage would fill in the stable 11.0.
, winePackage ? (if lib.versionAtLeast winePackages.stable.version "11.21" then winePackages.stable else winePackages.unstable)
, coreutils
, findutils
, gnugrep
, gnused
, libx11
, libxrandr
, libnotify
, p7zip
, util-linux
, xdotool
, xwayland
, pkgsCross
  # Where the game is kept, e.g. "$HOME/Games/FiveNightsAtFreddys4Demo".
  # null: ~/.local/share/five-nights-at-freddys-4-demo
, gameFolder ? null
}:

let
  # Two small Windows programs that are loaded with the game, see the folder mouse
  helper = (pkgsCross.mingw-msvcrt-i686 or pkgsCross.mingw32).stdenv.mkDerivation {
    name = "five-nights-at-freddys-4-demo-helper";
    src = ./mouse;
    buildPhase = ''
      $CC -O2 -Wall -Wextra -static -o start.exe start.c
      $CC -O2 -Wall -Wextra -static -shared -o mouse.dll mouse.c
    '';
    installPhase = "install -Dm644 -t $out start.exe mouse.dll";
  };

  wrapperArgs = [
    "--set" "FIVENIGHTSATFREDDYS4DEMO_PACKAGED" "1"
    "--prefix" "PATH" ":" (lib.makeBinPath [
      winePackage coreutils findutils gnugrep gnused libnotify p7zip util-linux xdotool xwayland
    ])
  ] ++ lib.optionals (gameFolder != null) [
    # Double quotes, so that $HOME in it works.
    "--run" ''export FIVENIGHTSATFREDDYS4DEMO_DIR="''${FIVENIGHTSATFREDDYS4DEMO_DIR:-${gameFolder}}"''
  ];
in
stdenv.mkDerivation {
  pname = "five-nights-at-freddys-4-demo";
  version = "1.0.0";

  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [ ./five-nights-at-freddys-4-demo ./icon.png ./cover.c ./mouse ];
  };

  nativeBuildInputs = [ makeWrapper copyDesktopItems ];
  buildInputs = [ libx11 libxrandr ];
  dontConfigure = true;
  buildPhase = ''
    runHook preBuild
    $CC -O2 -Wall -Wextra -o cover cover.c -lX11 -lXrandr
    runHook postBuild
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "five-nights-at-freddys-4-demo";
      desktopName = "Five Nights at Freddy's 4 Demo";
      comment = "The demo of the fourth part";
      exec = "five-nights-at-freddys-4-demo";
      icon = "five-nights-at-freddys-4-demo";
      categories = [ "Game" ];
      startupWMClass = "five nights at freddy's 4 demo.exe";
    })
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 five-nights-at-freddys-4-demo $out/bin/five-nights-at-freddys-4-demo
    install -Dm644 icon.png $out/share/icons/hicolor/256x256/apps/five-nights-at-freddys-4-demo.png
    install -Dm755 cover $out/libexec/five-nights-at-freddys-4-demo/cover
    runHook postInstall
  '';

  postFixup = ''
    wrapProgram $out/bin/five-nights-at-freddys-4-demo ${lib.escapeShellArgs wrapperArgs} --set FIVENIGHTSATFREDDYS4DEMO_COVER $out/libexec/five-nights-at-freddys-4-demo/cover --set FIVENIGHTSATFREDDYS4DEMO_HELPER ${helper}
  '';

  meta = {
    description = "Setup and launcher for Five Nights at Freddy's 4 Demo (2015) with Wine; the game itself is not included";
    homepage = "https://github.com/KaleniG/five-nights-at-freddys-4-demo";
    license = lib.licenses.mit;
    mainProgram = "five-nights-at-freddys-4-demo";
    platforms = [ "x86_64-linux" ];
  };
}
