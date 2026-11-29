param([string]$Pattern)
. D:\CraftNative\worktrees\native-desktop-migration\scripts\native\windows-env.ps1 | Out-Null
Set-Location D:\CraftNative\worktrees\native-desktop-migration\native
ctest --preset windows-release -R $Pattern 2>&1 | Out-String
