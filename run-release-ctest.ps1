. D:\CraftNative\worktrees\native-desktop-migration\scripts\native\windows-env.ps1
Set-Location D:\CraftNative\worktrees\native-desktop-migration\native
$log = 'D:\CraftNative\logs\release-full-ctest3.log'
ctest --preset windows-release 2>&1 | Out-File $log -Encoding utf8
"CTEST DONE exit=$LASTEXITCODE" | Out-File $log -Append -Encoding utf8
