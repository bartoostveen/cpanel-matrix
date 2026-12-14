{
  buildGoModule,
  lib,
}:

buildGoModule (finalAttrs: {
  pname = "cpanel-matrix";
  version = "1.0.6";

  src = ./.;

  vendorHash = "sha256-Zfs3r5gezPXy4Bw6In+g6s62pU6moXEiTHs5G8bgIvc=";

  meta = {
    description = "Simple Matrix webhook handler for cPanel notifications";
    homepage = "https://git.bartoostveen.nl/bart/cpanel-matrix";
    changelog = "https://git.bartoostveen.nl/bart/cpanel-matrix/src/tag/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ bartoostveen ];
    mainProgram = "cpanel-matrix";
    platforms = lib.platforms.all;
  };
})
