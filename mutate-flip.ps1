$q = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\ui\Main.qml'
$orig = [IO.File]::ReadAllText($q)
$mut = $orig.Replace('Shortcut { sequence: "Left"; autoRepeat: false;', 'Shortcut { sequence: "Left"; autoRepeat: true;')
if ($mut -eq $orig) { throw 'mutation did not apply' }
try {
  [IO.File]::WriteAllText($q, $mut)
  . D:\CraftNative\worktrees\native-desktop-migration\scripts\native\windows-env.ps1
  Set-Location D:\CraftNative\worktrees\native-desktop-migration\native
  cmake --build --preset windows-release 2>&1 | Out-Null
  ctest --preset windows-release -R app_smoke_flip 2>&1 | Out-File D:\CraftNative\logs\flip-mutant.log -Encoding utf8
} finally { [IO.File]::WriteAllText($q, $orig) }
