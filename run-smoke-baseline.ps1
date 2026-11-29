. D:\CraftNative\worktrees\native-desktop-migration\scripts\native\windows-env.ps1 | Out-Null
Set-Location D:\CraftNative\worktrees\native-desktop-migration\native
$log = 'D:\CraftNative\logs\smoke-baseline.log'
Remove-Item Env:\QT_SCALE_FACTOR -ErrorAction SilentlyContinue
ctest --preset windows-release -R "app_smoke_undo|app_smoke_flip|app_smoke_plane_drag" -V 2>&1 | Select-String -Pattern 'SMOKE|Test +#|tests passed|tests failed' | Out-File $log -Encoding utf8
