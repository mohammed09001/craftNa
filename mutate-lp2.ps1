. D:\CraftNative\worktrees\native-desktop-migration\scripts\native\windows-env.ps1
Set-Location D:\CraftNative\worktrees\native-desktop-migration\native
$f = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\AppPaths.cpp'
$orig = [IO.File]::ReadAllText($f)
try {
  $m = $orig.Replace('QString AppPaths::pathForWorker(const QString& path) {', "QString AppPaths::pathForWorker(const QString& path) {`n  if (true) return path;   // MUTANT")
  if ($m -eq $orig) { throw 'mutant did not apply' }
  [IO.File]::WriteAllText($f, $m)
  cmake --build --preset windows-debug --target tst_app_workflow 2>&1 | Out-Null
  & D:\CraftNative\build\windows-debug\tst_app_workflow.exe importExportSaveAndOpenWorkThroughAPathOverMaxPath -o 'D:\CraftNative\logs\lpmut3.txt,txt' | Out-Null
} finally { [IO.File]::WriteAllText($f, $orig) }
