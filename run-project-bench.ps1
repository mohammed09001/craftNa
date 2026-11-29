param([string]$Out, [string]$Label = 'bench', [string]$Stl = 'D:\CraftNative\build\large-stl\sphere_10_7m.stl')
. D:\CraftNative\worktrees\native-desktop-migration\scripts\native\windows-env.ps1 | Out-Null
$env:PATH = "$env:CRAFT_QT_DIR\bin;$env:PATH"
$env:CRAFT_AUTOSAVE_DIR = 'D:\CraftNative\shots\state\autosave'; $env:CRAFT_CACHE_DIR = 'D:\CraftNative\shots\state\cache'
$work = 'D:\CraftNative\build\project-bench'
Remove-Item $work -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item "$($env:CRAFT_CACHE_DIR)\*" -Recurse -Force -ErrorAction SilentlyContinue
& D:\CraftNative\build\windows-release\Craft.exe --project-bench $Out --import $Stl --bench-dir $work --bench-label $Label 2>&1 | Out-String -Width 400
