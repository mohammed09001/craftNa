. D:\CraftNative\worktrees\native-desktop-migration\scripts\native\windows-env.ps1 | Out-Null
Set-Location D:\CraftNative\worktrees\native-desktop-migration\native
$f = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\main.cpp'
$orig = [IO.File]::ReadAllText($f)
try {
  $mut = $orig.Replace('const double lx = x / dpr - origin.x(), ly = y / dpr - origin.y();', 'const double lx = x - origin.x(), ly = y - origin.y();   // MUTANT: device pixels used as logical')
  if ($mut -eq $orig) { throw 'mutant did not apply' }
  [IO.File]::WriteAllText($f, $mut)
  cmake --build --preset windows-release --target craft 2>&1 | Out-Null
  $env:QT_SCALE_FACTOR = '2'
  ctest --preset windows-release -R app_smoke_plane_drag -V 2>&1 | Select-String -Pattern 'SMOKE' | Out-File D:\CraftNative\logs\dpr-mut.log -Encoding utf8
} finally { [IO.File]::WriteAllText($f, $orig); Remove-Item Env:\QT_SCALE_FACTOR -ErrorAction SilentlyContinue }
