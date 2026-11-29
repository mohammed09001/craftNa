. D:\CraftNative\worktrees\native-desktop-migration\scripts\native\windows-env.ps1
Set-Location D:\CraftNative\worktrees\native-desktop-migration\native
$log = 'D:\CraftNative\logs\ver.log'
foreach ($cfg in 'windows-debug','windows-release') {
  cmake --build --preset $cfg 2>&1 | Select-String -Pattern 'error|FAILED|warning RC' | Out-File $log -Append -Encoding utf8
  "BUILD $cfg exit=$LASTEXITCODE" | Out-File $log -Append -Encoding utf8
  ctest --preset $cfg -R "tst_project|tst_app_workflow|app_smoke" 2>&1 | Select-String -Pattern 'tests passed|tests failed|Failed|\*\*\*' | Out-File $log -Append -Encoding utf8
  "CTEST $cfg exit=$LASTEXITCODE" | Out-File $log -Append -Encoding utf8
}
$exe = 'D:\CraftNative\build\windows-release\Craft.exe'
"RELEASE EXE VERSION: $((Get-Item $exe).VersionInfo.ProductVersion) / $((Get-Item 'D:\CraftNative\build\windows-debug\Craft.exe').VersionInfo.ProductVersion)" | Out-File $log -Append -Encoding utf8
"DONE" | Out-File $log -Append -Encoding utf8
