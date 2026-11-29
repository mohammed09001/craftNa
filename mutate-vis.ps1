. D:\CraftNative\worktrees\native-desktop-migration\scripts\native\windows-env.ps1
Set-Location D:\CraftNative\worktrees\native-desktop-migration\native
$f = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\AppController.cpp'
$orig = [IO.File]::ReadAllText($f)
$tests = 'undoRedoFollowsTheReferenceStoreStepByStep','hidingAMoldBodyIsAnUndoableStepAndAPlaneChangeShowsEveryBodyAgain'
try {
  # 1: a visibility toggle is not recorded
  $m1 = $orig.Replace('  if (!scene_.isPartId(id) && scene_.isHidden(id) == visible) pushHistory();', '  // MUTANT no history')
  if ($m1 -eq $orig) { throw 'mutant 1 did not apply' }
  [IO.File]::WriteAllText($f, $m1)
  cmake --build --preset windows-debug --target tst_app_workflow 2>&1 | Out-Null
  & D:\CraftNative\build\windows-debug\tst_app_workflow.exe @tests -o 'D:\CraftNative\logs\vmut1.txt,txt' | Out-Null
  # 2: a plane change does not show the bodies again
  $m2 = $orig.Replace('void AppController::resetBodyVisibility() { scene_.setHiddenBodyIds({}); }', 'void AppController::resetBodyVisibility() {}')
  if ($m2 -eq $orig) { throw 'mutant 2 did not apply' }
  [IO.File]::WriteAllText($f, $m2)
  cmake --build --preset windows-debug --target tst_app_workflow 2>&1 | Out-Null
  & D:\CraftNative\build\windows-debug\tst_app_workflow.exe @tests -o 'D:\CraftNative\logs\vmut2.txt,txt' | Out-Null
} finally { [IO.File]::WriteAllText($f, $orig) }
