$files = 'io\tooling\MasterToolingExport.cpp','io\stl\Stl.cpp','io\threemf\ThreeMf.cpp','app\AppController.cpp','CMakeLists.txt'
foreach ($f in $files) {
  $p = "D:\CraftNative\worktrees\native-desktop-migration\native\$f"
  $raw = [IO.File]::ReadAllText($p)
  $bad = [regex]::Matches($raw, "`r(?!`n)").Count
  "$f stray CRs: $bad"
  if ($bad -gt 0) {
    $fixed = [regex]::Replace($raw, "`r(?!`n)", '')
    [IO.File]::WriteAllText($p, $fixed)
  }
}
