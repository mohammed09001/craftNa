$p = 'D:\CraftNative\worktrees\native-desktop-migration\native\tests\CMakeLists.txt'
$raw = [IO.File]::ReadAllText($p); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
$anchor = "craft_add_test(tst_segmentation_equivalence`n"
if (-not $t.Contains($anchor)) { throw 'anchor' }
$new = "craft_add_test(tst_segmentation_source_equivalence SOURCES tst_segmentation_source_equivalence.cpp LIBS craft_mold Qt6::Core)`ntarget_compile_definitions(tst_segmentation_source_equivalence PRIVATE`n  CRAFT_REFERENCE_FIXTURE_DIR=`"`${CMAKE_CURRENT_SOURCE_DIR}/fixtures/reference`")`n"
$t = $t.Replace($anchor, $new + $anchor)
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($p, $t)
