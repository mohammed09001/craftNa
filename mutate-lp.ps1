. D:\CraftNative\worktrees\native-desktop-migration\scripts\native\windows-env.ps1
Set-Location D:\CraftNative\worktrees\native-desktop-migration\native
$f = 'D:\CraftNative\worktrees\native-desktop-migration\native\io\path\ExtendedPath.cpp'
$orig = [IO.File]::ReadAllText($f)
try {
  $m = $orig.Replace('  if (text.size() + reserve < kLimit) return path;', '  if (true) return path;   // MUTANT')
  if ($m -eq $orig) { throw 'mutant did not apply' }
  [IO.File]::WriteAllText($f, $m)
  cmake --build --preset windows-debug --target tst_long_paths tst_app_workflow 2>&1 | Out-Null
  & D:\CraftNative\build\windows-debug\tst_long_paths.exe -o 'D:\CraftNative\logs\lpmut1.txt,txt' | Out-Null
  & D:\CraftNative\build\windows-debug\tst_app_workflow.exe importExportSaveAndOpenWorkThroughAPathOverMaxPath -o 'D:\CraftNative\logs\lpmut2.txt,txt' | Out-Null
} finally { [IO.File]::WriteAllText($f, $orig) }
