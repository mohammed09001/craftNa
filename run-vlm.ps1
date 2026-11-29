. D:\CraftNative\worktrees\native-desktop-migration\scripts\native\windows-env.ps1
Set-Location D:\CraftNative\worktrees\native-desktop-migration\native
$log = 'D:\CraftNative\logs\vlm.log'
cmake --preset windows-debug 2>&1 | Out-Null
cmake --build --preset windows-debug --target tst_variant_list_model 2>&1 | Select-String -Pattern 'error|FAILED' | Out-File $log -Encoding utf8
"BUILD exit=$LASTEXITCODE" | Out-File $log -Append -Encoding utf8
& D:\CraftNative\build\windows-debug\tst_variant_list_model.exe -o 'D:\CraftNative\logs\vlm-test.txt,txt' | Out-Null
"RUN exit=$LASTEXITCODE" | Out-File $log -Append -Encoding utf8
