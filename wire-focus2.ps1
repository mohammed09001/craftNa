function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
$m = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\main.cpp'
$raw = [IO.File]::ReadAllText($m); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
$t = Rep $t "#include <QJsonDocument>" "#include <QJsonArray>`n#include <QJsonDocument>"
if (-not $t.Contains('#include <QSet>')) { $t = Rep $t "#include <QRegularExpression>" "#include <QRegularExpression>`n#include <QSet>" }
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($m, $t)

$c = 'D:\CraftNative\worktrees\native-desktop-migration\native\tests\CMakeLists.txt'
$raw = [IO.File]::ReadAllText($c); $crlf = $raw.Contains("`r`n"); $u = $raw.Replace("`r`n", "`n")
$u = Rep $u "  # The Eraser through REAL mouse events delivered to the window.`n  add_test(NAME app_smoke_eraser" @'
  # Keyboard use through REAL key events: Tab reaches every control, and focus survives a control that changes the controller's lists.
  add_test(NAME app_smoke_focus
    COMMAND craft --smoke-test
            --import "${CRAFT_REPO_ROOT}/native/tests/fixtures/models/bracket.stl"
            --focus-events
            --summary "${CMAKE_CURRENT_BINARY_DIR}/app_smoke_focus_summary.json")
  set_tests_properties(app_smoke_focus PROPERTIES
    ENVIRONMENT_MODIFICATION "PATH=path_list_prepend:${CRAFT_QT_BIN_DIR}"
    TIMEOUT 120
    PASS_REGULAR_EXPRESSION "CRAFT_SMOKE_OK")
  # The Eraser through REAL mouse events delivered to the window.
  add_test(NAME app_smoke_eraser
'@
$u = Rep $u "app_smoke_flip app_smoke_extension_drag app_smoke_eraser" "app_smoke_flip app_smoke_extension_drag app_smoke_focus app_smoke_eraser"
if ($crlf) { $u = $u.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($c, $u)
"ok"
