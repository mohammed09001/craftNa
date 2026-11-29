. D:\CraftNative\worktrees\native-desktop-migration\scripts\native\windows-env.ps1
Set-Location D:\CraftNative\worktrees\native-desktop-migration\native
cmake --preset windows-release 2>&1 | Out-File D:\CraftNative\logs\release-rebuild.log -Encoding utf8
cmake --build --preset windows-release 2>&1 | Out-File D:\CraftNative\logs\release-rebuild.log -Append -Encoding utf8
"BUILD DONE exit=$LASTEXITCODE" | Out-File D:\CraftNative\logs\release-rebuild.log -Append -Encoding utf8
