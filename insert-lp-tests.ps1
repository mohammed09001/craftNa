function Insert($path, $anchor, $file) {
  $raw = [IO.File]::ReadAllText($path); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
  $b = [IO.File]::ReadAllText($file).Replace("`r`n", "`n")
  if (-not $t.Contains($anchor)) { throw "anchor missing in $path" }
  $t = $t.Replace($anchor, $b + $anchor)
  if ($crlf) { $t = $t.Replace("`n", "`r`n") }
  [IO.File]::WriteAllText($path, $t)
}
$root = 'D:\CraftNative\worktrees\native-desktop-migration\native\tests'
Insert "$root\tst_app_workflow.cpp" '  // --- dragging a plane with the right button (reference: cuttingPlane3dRuntime.ts, split-face commitPlaneDrag)' 'D:\CraftNative\lp-app-test.txt'
Insert "$root\tst_long_paths.cpp" '  void anStlRoundTripsThroughAPathOverMaxPath() {' 'D:\CraftNative\lp-helper-test.txt'
$p = "$root\tst_long_paths.cpp"
$raw = [IO.File]::ReadAllText($p); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
$t = $t.Replace('#include "TestMeshes.h"', "#include `"TestMeshes.h`"`n#include `"path/ExtendedPath.h`"")
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($p, $t)
"inserted"
