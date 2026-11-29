$f = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\AppControllerHistory.cpp'
$orig = [IO.File]::ReadAllText($f)
$mut = $orig.Replace('  restoreSegmentationExtensions(entry.segmentationExtensions);   // before', '  // MUTANT restoreSegmentationExtensions(entry.segmentationExtensions);   // before')
if ($mut -eq $orig) { throw 'no mutation' }
try {
  [IO.File]::WriteAllText($f, $mut)
  . D:\CraftNative\worktrees\native-desktop-migration\scripts\native\windows-env.ps1
  Set-Location D:\CraftNative\worktrees\native-desktop-migration\native
  cmake --build --preset windows-debug 2>&1 | Out-Null
  & D:\CraftNative\build\windows-debug\tst_app_workflow.exe anExtensionPlaneFollowsARightButtonDragAndMovesTheBoundaryInOneUndoStep theEraserRemovesAnExtensionFromThePlanAndUndoBringsItBack addingEditingAndRemovingAnExtensionAreUndoableSteps -o "D:\CraftNative\logs\ext-mut.txt,txt" | Out-Null
} finally { [IO.File]::WriteAllText($f, $orig) }
