. D:\CraftNative\worktrees\native-desktop-migration\scripts\native\windows-env.ps1
$env:PATH = "$env:CRAFT_QT_DIR\bin;$env:PATH"
$env:CRAFT_AUTOSAVE_DIR = 'D:\CraftNative\shots\state\autosave'; $env:CRAFT_CACHE_DIR = 'D:\CraftNative\shots\state\cache'
$stl = 'D:\CraftNative\worktrees\native-desktop-migration\native\tests\fixtures\models\bracket.stl'
$exe = 'D:\CraftNative\build\windows-debug\Craft.exe'
$log = 'D:\CraftNative\logs\shots3.log'
& $exe --smoke-test --import $stl --generate-mold --sprue-preview --sprue-gizmo --screenshot 'D:\CraftNative\shots\sprue.png' --summary 'D:\CraftNative\shots\sprue.json' 2>&1 | Select-String 'CRAFT_SMOKE' | Out-File $log -Encoding utf8
