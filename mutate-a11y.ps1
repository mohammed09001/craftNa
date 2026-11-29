. D:\CraftNative\worktrees\native-desktop-migration\scripts\native\windows-env.ps1
Set-Location D:\CraftNative\worktrees\native-desktop-migration\native
$f = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\ui\Inspector.qml'
$orig = [IO.File]::ReadAllText($f)
$env:PATH = "$env:CRAFT_QT_DIR\bin;$env:PATH"
$env:CRAFT_AUTOSAVE_DIR = 'D:\CraftNative\shots\state\autosave'; $env:CRAFT_CACHE_DIR = 'D:\CraftNative\shots\state\cache'
$stl = 'D:\CraftNative\worktrees\native-desktop-migration\native\tests\fixtures\models\bracket.stl'
try {
  $mut = $orig.Replace('Accessible.name: qsTr("Cavity clearance (mm)")', '')
  if ($mut -eq $orig) { throw 'mutant did not apply' }
  [IO.File]::WriteAllText($f, $mut)
  cmake --build --preset windows-debug --target craft 2>&1 | Out-Null
  & D:\CraftNative\build\windows-debug\Craft.exe --smoke-test --import $stl --generate-mold --focus-events --summary 'D:\CraftNative\shots\focusm.json' 2>&1 | Out-String -Width 700 | Out-File D:\CraftNative\logs\a11y-mut.log -Encoding utf8
} finally { [IO.File]::WriteAllText($f, $orig) }
