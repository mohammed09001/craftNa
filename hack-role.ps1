. D:\CraftNative\worktrees\native-desktop-migration\scripts\native\windows-env.ps1
$f = 'D:\CraftNative\worktrees\native-desktop-migration\native\core\view\ViewportLook.cpp'
$orig = [IO.File]::ReadAllText($f)
try {
  $m = $orig.Replace('look.cavitySurface = {0x9b3934, 0.32, 0.08};', 'look.cavitySurface = {0x20e020, 0.32, 0.08};')
  if ($m -eq $orig) { throw 'hack did not apply' }
  [IO.File]::WriteAllText($f, $m)
  Set-Location D:\CraftNative\worktrees\native-desktop-migration\native
  cmake --build --preset windows-debug --target craft 2>&1 | Out-Null
  $env:PATH = "$env:CRAFT_QT_DIR\bin;$env:PATH"
  $env:CRAFT_AUTOSAVE_DIR = 'D:\CraftNative\shots\state\autosave'; $env:CRAFT_CACHE_DIR = 'D:\CraftNative\shots\state\cache'
  $stl = 'D:\CraftNative\worktrees\native-desktop-migration\native\tests\fixtures\models\bracket.stl'
  & D:\CraftNative\build\windows-debug\Craft.exe --smoke-test --import $stl --cut-face left --cut-face top --generate-mold --mold-opacity 0.3 --screenshot 'D:\CraftNative\shots\hack.png' --summary 'D:\CraftNative\shots\hack.json' | Out-Null
  & D:\CraftNative\build\windows-debug\Craft.exe --smoke-test --import $stl --cut-face left --cut-face top --generate-mold --glass --screenshot 'D:\CraftNative\shots\hack-glass.png' --summary 'D:\CraftNative\shots\hack-glass.json' | Out-Null
} finally { [IO.File]::WriteAllText($f, $orig) }
