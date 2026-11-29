. D:\CraftNative\worktrees\native-desktop-migration\scripts\native\windows-env.ps1
Set-Location D:\CraftNative\worktrees\native-desktop-migration\native
$log = 'D:\CraftNative\logs\focus.log'
cmake --preset windows-debug 2>&1 | Out-Null
cmake --build --preset windows-debug --target craft 2>&1 | Select-String -Pattern 'error|FAILED' | Out-File $log -Encoding utf8
"BUILD exit=$LASTEXITCODE" | Out-File $log -Append -Encoding utf8
$env:PATH = "$env:CRAFT_QT_DIR\bin;$env:PATH"
$env:CRAFT_AUTOSAVE_DIR = 'D:\CraftNative\shots\state\autosave'; $env:CRAFT_CACHE_DIR = 'D:\CraftNative\shots\state\cache'
$stl = 'D:\CraftNative\worktrees\native-desktop-migration\native\tests\fixtures\models\bracket.stl'
& D:\CraftNative\build\windows-debug\Craft.exe --smoke-test --import $stl --generate-mold --focus-events --summary 'D:\CraftNative\shots\focus.json' 2>&1 | Out-File $log -Append -Encoding utf8
"EXIT $LASTEXITCODE" | Out-File $log -Append -Encoding utf8
