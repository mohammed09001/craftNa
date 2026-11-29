$p = 'D:\CraftNative\worktrees\native-desktop-migration\native\tests\CMakeLists.txt'
$raw = [IO.File]::ReadAllText($p); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
$anchor = "craft_add_test(tst_master_export SOURCES tst_master_export.cpp LIBS craft_export Qt6::Core)"
if (-not $t.Contains($anchor)) { throw 'anchor' }
$t = $t.Replace($anchor, $anchor + "`ncraft_add_test(tst_long_paths SOURCES tst_long_paths.cpp LIBS craft_export craft_project Qt6::Core)")
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($p, $t)
