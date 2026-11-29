param([string]$Target)
. D:\CraftNative\worktrees\native-desktop-migration\scripts\native\windows-env.ps1 | Out-Null
Set-Location D:\CraftNative\worktrees\native-desktop-migration\native
cmake --build --preset windows-release --target $Target 2>&1 | Select-String -Pattern 'error|FAILED|warning C'
