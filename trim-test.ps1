$p = 'D:\CraftNative\worktrees\native-desktop-migration\native\tests\tst_master_export.cpp'
$t = [IO.File]::ReadAllText($p)
$s = $t.IndexOf('  void aCancelledExportWithA3mfLeavesNothingBehind()')
$e = $t.IndexOf('  void neverOverwritesAnEarlierExport()')
if ($s -lt 0 -or $e -lt $s) { throw 'anchors' }
$t = $t.Remove($s, $e - $s)
$t = $t.Replace('#include "stl/Stl.h"', "#include `"stl/Stl.h`"`n#include `"threemf/ThreeMf.h`"")
[IO.File]::WriteAllText($p, $t)
