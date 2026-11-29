. D:\CraftNative\worktrees\native-desktop-migration\scripts\native\windows-env.ps1
Set-Location D:\CraftNative\worktrees\native-desktop-migration\native
$log = 'D:\CraftNative\logs\ext.log'
cmake --build --preset windows-debug 2>&1 | Select-String -Pattern 'error|FAILED' | Out-File $log -Encoding utf8
"BUILD exit=$LASTEXITCODE" | Out-File $log -Append -Encoding utf8
& D:\CraftNative\build\windows-debug\tst_app_workflow.exe anExtensionBoundaryIsASlabInTheFrameOfTheDisplacedPart anExtensionPlaneFollowsARightButtonDragAndMovesTheBoundaryInOneUndoStep theEraserRemovesAnExtensionFromThePlanAndUndoBringsItBack addingEditingAndRemovingAnExtensionAreUndoableSteps -o "D:\CraftNative\logs\ext-test.txt,txt" | Out-Null
"RUN exit=$LASTEXITCODE" | Out-File $log -Append -Encoding utf8
