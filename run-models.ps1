param([string]$Tag = 'models')
. D:\CraftNative\worktrees\native-desktop-migration\scripts\native\windows-env.ps1 | Out-Null
$env:PATH = "$env:CRAFT_QT_DIR\bin;$env:PATH"
$env:CRAFT_AUTOSAVE_DIR = 'D:\CraftNative\shots\state\autosave'; $env:CRAFT_CACHE_DIR = 'D:\CraftNative\shots\state\cache'
$env:CRAFT_BENCH_MASTER_TIMEOUT_MS = '175000'; $env:CRAFT_BENCH_PRINTER = '220,220,250'
$out = "D:\CraftNative\logs\parts-$Tag"; New-Item -ItemType Directory -Force $out | Out-Null
$models = @{ duck = 'D:\Downloads\Tubby Duck (No Supports) - 7380978\files\Tubby_Duck_in_Parts.stl'; boat = 'D:\Downloads\MBK-161 (late) armoured motor gun boat - 7380393\files\MBK-161.stl' }
foreach ($k in 'duck','boat') {
  & D:\CraftNative\build\windows-release\Craft.exe --project-bench "$out\$k.json" --bench-kind master --import $models[$k] --bench-label "$k-master" 2>&1 | Out-Null
  "$k exit=$LASTEXITCODE" | Out-File "$out\progress.txt" -Append -Encoding utf8
}
