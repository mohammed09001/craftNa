. D:\CraftNative\worktrees\native-desktop-migration\scripts\native\windows-env.ps1
Set-Location D:\CraftNative\worktrees\native-desktop-migration\native
$core = 'D:\CraftNative\worktrees\native-desktop-migration\native\core\mold\Segmentation.cpp'
$app = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\AppController.cpp'
$coreOrig = [IO.File]::ReadAllText($core); $appOrig = [IO.File]::ReadAllText($app)
try {
  # 1: the merged identity keeps the automatic signature (the plan ids would not change with the regions)
  $m = $coreOrig.Replace('    merged.identity.protectedRegionSignature =', '    (void)0; const std::string ignored =')
  if ($m -eq $coreOrig) { throw 'core mutation did not apply' }
  [IO.File]::WriteAllText($core, $m)
  cmake --build --preset windows-debug --target tst_segmentation_source_equivalence 2>&1 | Out-Null
  & D:\CraftNative\build\windows-debug\tst_segmentation_source_equivalence.exe -o 'D:\CraftNative\logs\mut1.txt,txt' | Out-Null
  [IO.File]::WriteAllText($core, $coreOrig)
  # 2: the app forgets the committed mold
  $m2 = $appOrig.Replace('readSegmentationSource(preliminary, committed);', 'readSegmentationSource(preliminary, std::nullopt);')
  if ($m2 -eq $appOrig) { throw 'app mutation did not apply' }
  [IO.File]::WriteAllText($app, $m2)
  cmake --build --preset windows-debug 2>&1 | Out-Null
  & D:\CraftNative\build\windows-debug\tst_app_workflow.exe aCommittedMoldBecomesProtectedRegionsOfTheSegmentationPlan -o 'D:\CraftNative\logs\mut2.txt,txt' | Out-Null
} finally {
  [IO.File]::WriteAllText($core, $coreOrig); [IO.File]::WriteAllText($app, $appOrig)
}
