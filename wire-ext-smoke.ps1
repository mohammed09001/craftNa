$m = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\main.cpp'
$t = [IO.File]::ReadAllText($m)
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
$body = [IO.File]::ReadAllText('D:\CraftNative\ext-smoke-body.txt')
$t = Rep $t "  void eraserEventsSequence() { whenViewportSettled" ($body + "  void eraserEventsSequence() { whenViewportSettled")
$t = Rep $t "    if (planeDragEvents_) return planeDragEventsSequence();" "    if (planeDragEvents_) return planeDragEventsSequence();`n    if (extensionDragEvents_) return extensionDragEventsSequence();"
$t = Rep $t "  void setFlipEvents(bool value) { flipEvents_ = value; }" "  void setFlipEvents(bool value) { flipEvents_ = value; }`n  void setExtensionDragEvents(bool value) { extensionDragEvents_ = value; }"
$t = Rep $t "flipEvents_ = false, hintEvents_ = false" "flipEvents_ = false, extensionDragEvents_ = false, hintEvents_ = false"
$t = Rep $t "  parser.addOption({`"flip-events`"," "  parser.addOption({`"extension-drag-events`", `"A segmentation extension plane dragged with the right mouse button, then undone with Ctrl+Z, through real input (smoke test).`"});`n  parser.addOption({`"flip-events`","
$t = Rep $t "    smoke->setFlipEvents(parser.isSet(`"flip-events`"));" "    smoke->setFlipEvents(parser.isSet(`"flip-events`"));`n    smoke->setExtensionDragEvents(parser.isSet(`"extension-drag-events`"));"
[IO.File]::WriteAllText($m, $t)

$c = 'D:\CraftNative\worktrees\native-desktop-migration\native\tests\CMakeLists.txt'
$u = [IO.File]::ReadAllText($c)
$u = Rep $u "  # The Eraser through REAL mouse events delivered to the window.`n  add_test(NAME app_smoke_eraser" @'
  # A segmentation extension plane dragged with the right button through REAL mouse events, then undone with a real Ctrl+Z.
  add_test(NAME app_smoke_extension_drag
    COMMAND craft --smoke-test
            --import "${CRAFT_REPO_ROOT}/native/tests/fixtures/models/bracket.stl"
            --extension-drag-events
            --summary "${CMAKE_CURRENT_BINARY_DIR}/app_smoke_extension_drag_summary.json")
  set_tests_properties(app_smoke_extension_drag PROPERTIES
    ENVIRONMENT_MODIFICATION "PATH=path_list_prepend:${CRAFT_QT_BIN_DIR}"
    TIMEOUT 120
    PASS_REGULAR_EXPRESSION "CRAFT_SMOKE_OK")
  # The Eraser through REAL mouse events delivered to the window.
  add_test(NAME app_smoke_eraser
'@
$u = Rep $u "app_smoke_undo app_smoke_flip app_smoke_eraser" "app_smoke_undo app_smoke_flip app_smoke_extension_drag app_smoke_eraser"
[IO.File]::WriteAllText($c, $u)
