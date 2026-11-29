. D:\CraftNative\worktrees\native-desktop-migration\scripts\native\windows-env.ps1
Set-Location D:\CraftNative\worktrees\native-desktop-migration\native
$log = 'D:\CraftNative\logs\vis.log'
cmake --build --preset windows-debug 2>&1 | Select-String -Pattern 'error|FAILED' | Out-File $log -Encoding utf8
"BUILD exit=$LASTEXITCODE" | Out-File $log -Append -Encoding utf8
& D:\CraftNative\build\windows-debug\tst_app_workflow.exe undoRedoFollowsTheReferenceStoreStepByStep hidingAMoldBodyIsAnUndoableStepAndAPlaneChangeShowsEveryBodyAgain undoBringsBackTheGeneratedMoldWithoutRecomputingIt undoRestoresSprueEditsAndTheirEvaluation -o 'D:\CraftNative\logs\vis-test.txt,txt' | Out-Null
"RUN exit=$LASTEXITCODE" | Out-File $log -Append -Encoding utf8
