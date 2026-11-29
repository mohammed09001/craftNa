function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
function Edit($path, [scriptblock]$apply) {
  $raw = [IO.File]::ReadAllText($path); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
  $t = & $apply $t
  if ($crlf) { $t = $t.Replace("`n", "`r`n") }
  [IO.File]::WriteAllText($path, $t)
}
$root = 'D:\CraftNative\worktrees\native-desktop-migration\native'
Edit "$root\app\CMakeLists.txt" { param($t) Rep $t "  SceneModel.cpp SceneModel.h`n)" "  SceneModel.cpp SceneModel.h`n  VariantListModel.cpp VariantListModel.h`n)" }
Edit "$root\tests\CMakeLists.txt" { param($t)
  $a = "craft_add_test(tst_long_paths SOURCES tst_long_paths.cpp LIBS craft_export craft_project Qt6::Core)"
  Rep $t $a ($a + "`ncraft_add_test(tst_variant_list_model SOURCES tst_variant_list_model.cpp LIBS craft_app_lib Qt6::Core)")
}
"ok"
