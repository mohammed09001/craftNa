. D:\CraftNative\worktrees\native-desktop-migration\scripts\native\windows-env.ps1
Set-Location D:\CraftNative\worktrees\native-desktop-migration\native
ctest --preset windows-release -R "app_|workflow|orientation|project|threemf" 2>&1 | Out-File D:\CraftNative\logs\release-app-subset.log -Encoding utf8
"DONE exit=$LASTEXITCODE" | Out-File D:\CraftNative\logs\release-app-subset.log -Append -Encoding utf8
