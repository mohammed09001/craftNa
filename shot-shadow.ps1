param([string]$Name, [string]$Extra = '', [string]$Stl = 'D:\CraftNative\worktrees\native-desktop-migration\native\tests\fixtures\models\bracket.stl')
. D:\CraftNative\worktrees\native-desktop-migration\scripts\native\windows-env.ps1 | Out-Null
$env:PATH = "$env:CRAFT_QT_DIR\bin;$env:PATH"
$env:CRAFT_AUTOSAVE_DIR = 'D:\CraftNative\shots\state\autosave'; $env:CRAFT_CACHE_DIR = 'D:\CraftNative\shots\state\cache'
$a = @('--smoke-test', '--import', $Stl, '--screenshot', "D:\CraftNative\shots\$Name.png", '--summary', "D:\CraftNative\shots\$Name.json")
if ($Extra) { $a += $Extra -split ' ' }
& D:\CraftNative\build\windows-release\Craft.exe @a 2>&1 | Out-String -Width 300 | Select-String 'CRAFT_SMOKE' | ForEach-Object { $_.Line }
