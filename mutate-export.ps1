$f = 'D:\CraftNative\worktrees\native-desktop-migration\native\io\tooling\MasterToolingExport.cpp'
$orig = [IO.File]::ReadAllText($f)
$mut = $orig.Replace('if (!o.closedTwoManifold && piece.watertight && piece.manifold) {', 'if (false && !o.closedTwoManifold && piece.watertight && piece.manifold) {')
if ($mut -eq $orig) { throw 'no mutation' }
try {
  [IO.File]::WriteAllText($f, $mut)
  . D:\CraftNative\worktrees\native-desktop-migration\scripts\native\windows-env.ps1
  Set-Location D:\CraftNative\worktrees\native-desktop-migration\native
  cmake --build --preset windows-debug --target tst_master_export 2>&1 | Out-Null
  & D:\CraftNative\build\windows-debug\tst_master_export.exe -o "D:\CraftNative\logs\mx-mut.txt,txt" | Out-Null
} finally { [IO.File]::WriteAllText($f, $orig) }
