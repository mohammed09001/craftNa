. D:\CraftNative\worktrees\native-desktop-migration\scripts\native\windows-env.ps1
Set-Location D:\CraftNative\worktrees\native-desktop-migration\native
$f = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\ui\Inspector.qml'
$orig = [IO.File]::ReadAllText($f)
$env:PATH = "$env:CRAFT_QT_DIR\bin;$env:PATH"
$env:CRAFT_AUTOSAVE_DIR = 'D:\CraftNative\shots\state\autosave'; $env:CRAFT_CACHE_DIR = 'D:\CraftNative\shots\state\cache'
$stl = 'D:\CraftNative\worktrees\native-desktop-migration\native\tests\fixtures\models\bracket.stl'
$out = 'D:\CraftNative\logs\focus-mutants.log'
"" | Out-File $out -Encoding utf8
$mutants = @(
  @('sprues', 'model: app.sprueModel', 'model: app.sprues'),
  @('extensions', 'model: app.extensionModel', 'model: app.segmentation.extensions || []'),
  @('master', 'model: app.masterSetModel', 'model: app.masterMold.sets || []')
)
try {
  foreach ($m in $mutants) {
    $mut = $orig.Replace($m[1], $m[2])
    if ($mut -eq $orig) { throw "mutant $($m[0]) did not apply" }
    if ($m[0] -eq 'master') { $mut = $mut.Replace('required property var pieces   // this set''s pieces, a model of their own that is updated in place', 'property var pieces: modelData.pieces').Replace('model: pieces', 'model: modelData.pieces') }
    [IO.File]::WriteAllText($f, $mut)
    cmake --build --preset windows-debug --target craft 2>&1 | Out-Null
    $o = & D:\CraftNative\build\windows-debug\Craft.exe --smoke-test --import $stl --generate-mold --focus-events --summary 'D:\CraftNative\shots\focusm.json' 2>&1 | Out-String -Width 700
    $line = ($o -split "`r?`n" | Where-Object { $_ -match 'CRAFT_SMOKE' } | Select-Object -First 1)
    "$($m[0]): $line" | Out-File $out -Append -Encoding utf8
  }
} finally { [IO.File]::WriteAllText($f, $orig) }
