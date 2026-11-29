. D:\CraftNative\worktrees\native-desktop-migration\scripts\native\windows-env.ps1
Set-Location D:\CraftNative\worktrees\native-desktop-migration\native
$log = 'D:\CraftNative\logs\lp2.log'
cmake --build --preset windows-debug 2>&1 | Select-String -Pattern 'error|FAILED' | Out-File $log -Encoding utf8
"BUILD exit=$LASTEXITCODE" | Out-File $log -Append -Encoding utf8
& D:\CraftNative\build\windows-debug\tst_long_paths.exe -o 'D:\CraftNative\logs\lp2-test.txt,txt' | Out-Null
"LP exit=$LASTEXITCODE" | Out-File $log -Append -Encoding utf8
& D:\CraftNative\build\windows-debug\tst_app_workflow.exe importExportSaveAndOpenWorkThroughAPathOverMaxPath -o 'D:\CraftNative\logs\lp2-app.txt,txt' | Out-Null
"APP exit=$LASTEXITCODE" | Out-File $log -Append -Encoding utf8
