$root = 'D:\CraftNative\worktrees\native-desktop-migration\native'
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
function Edit($path, [scriptblock]$apply) {
  $raw = [IO.File]::ReadAllText($path); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
  $t = & $apply $t
  if ($crlf) { $t = $t.Replace("`n", "`r`n") }
  [IO.File]::WriteAllText($path, $t)
}
Edit "$root\CMakeLists.txt" { param($t)
  Rep $t "  LANGUAGES CXX`n)" "  LANGUAGES CXX`n)`n`nif(WIN32)`n  enable_language(RC)   # the executable's version resource (app/craft.rc.in)`nendif()"
}
Edit "$root\app\CMakeLists.txt" { param($t)
  Rep $t "target_link_libraries(craft PRIVATE craft_app_lib Qt6::Quick Qt6::QuickControls2 Qt6::QuickDialogs2)" @'
target_link_libraries(craft PRIVATE craft_app_lib Qt6::Quick Qt6::QuickControls2 Qt6::QuickDialogs2)
# One source for the version: the project's. The application reports it, the executable carries it as its file and product version, and the
# package file name has it (docs/native-migration/UPDATE_STRATEGY.md).
target_compile_definitions(craft PRIVATE CRAFT_APP_VERSION="${PROJECT_VERSION}")
if(WIN32)
  configure_file(craft.rc.in "${CMAKE_CURRENT_BINARY_DIR}/craft.rc" @ONLY)
  target_sources(craft PRIVATE "${CMAKE_CURRENT_BINARY_DIR}/craft.rc")
endif()
'@
}
Edit "$root\app\main.cpp" { param($t)
  $t = Rep $t '  QCoreApplication::setApplicationVersion(QStringLiteral("0.1.0"));' '  QCoreApplication::setApplicationVersion(QStringLiteral(CRAFT_APP_VERSION));   // the CMake project version, also the executable''s file version'
  $t
}
Edit "$root\app\AppController.cpp" { param($t)
  Rep $t '  QVariantMap s{{"modelPhase", modelPhase_},' '  QVariantMap s{{"applicationVersion", applicationVersion()},`n                {"modelPhase", modelPhase_},'.Replace('`n', "`n")
}
"version ok"
