. D:\CraftNative\worktrees\native-desktop-migration\scripts\native\windows-env.ps1
Set-Location D:\CraftNative\worktrees\native-desktop-migration\native
$log = 'D:\CraftNative\logs\shots2.log'
cmake --build --preset windows-debug --target craft 2>&1 | Select-String -Pattern 'error|FAILED' | Out-File $log -Encoding utf8
"BUILD exit=$LASTEXITCODE" | Out-File $log -Append -Encoding utf8
$env:PATH = "$env:CRAFT_QT_DIR\bin;$env:PATH"
$env:CRAFT_AUTOSAVE_DIR = 'D:\CraftNative\shots\state\autosave'; $env:CRAFT_CACHE_DIR = 'D:\CraftNative\shots\state\cache'
$stl = 'D:\CraftNative\worktrees\native-desktop-migration\native\tests\fixtures\models\bracket.stl'
$exe = 'D:\CraftNative\build\windows-debug\Craft.exe'
foreach ($v in @(@('split-thin','--mold-opacity','0.3'), @('split-glass','--glass'))) {
  $name = $v[0]; $extra = $v[1..($v.Count-1)]
  & $exe --smoke-test --import $stl --cut-face left --cut-face top --generate-mold --screenshot "D:\CraftNative\shots\$name.png" --summary "D:\CraftNative\shots\$name.json" @extra 2>&1 | Select-String 'CRAFT_SMOKE' | Out-File $log -Append -Encoding utf8
}
"DONE" | Out-File $log -Append -Encoding utf8
