$m = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\main.cpp'
$raw = [IO.File]::ReadAllText($m); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
$body = [IO.File]::ReadAllText('D:\CraftNative\ext-focus-body.txt').Replace("`r`n", "`n")
$t = Rep $t "  void eraserEventsSequence() { whenViewportSettled" ($body + "  void eraserEventsSequence() { whenViewportSettled")
$t = Rep $t "    if (planeDragEvents_) return planeDragEventsSequence();" "    if (focusEvents_) return focusEventsSequence();`n    if (planeDragEvents_) return planeDragEventsSequence();"
$t = Rep $t "  void setFlipEvents(bool value) { flipEvents_ = value; }" "  void setFlipEvents(bool value) { flipEvents_ = value; }`n  void setFocusEvents(bool value) { focusEvents_ = value; }"
$t = Rep $t "flipEvents_ = false, extensionDragEvents_ = false" "flipEvents_ = false, focusEvents_ = false, extensionDragEvents_ = false"
$t = Rep $t '  parser.addOption({"flip-events",' "  parser.addOption({`"focus-events`", `"Keyboard use through real key events: Tab reaches every control, focus is kept when a list changes (smoke test).`"});`n  parser.addOption({`"flip-events`","
$t = Rep $t '    smoke->setFlipEvents(parser.isSet("flip-events"));' "    smoke->setFlipEvents(parser.isSet(`"flip-events`"));`n    smoke->setFocusEvents(parser.isSet(`"focus-events`"));"
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($m, $t)

$q = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\ui\Inspector.qml'
$raw = [IO.File]::ReadAllText($q); $crlf = $raw.Contains("`r`n"); $u = $raw.Replace("`r`n", "`n")
$u = Rep $u "                        CraftCheckBox {`n                            Layout.preferredWidth: 96   // the same width in every row, so the sliders start at the same place" "                        CraftCheckBox {`n                            objectName: `"cutFaceCheck:`" + modelData.face`n                            Layout.preferredWidth: 96   // the same width in every row, so the sliders start at the same place"
$u = Rep $u "                        Slider {`n                            Layout.fillWidth: true`n                            enabled: modelData.enabled`n                            from: 0.001; to: 0.999" "                        Slider {`n                            objectName: `"cutFaceSlider:`" + modelData.face`n                            Layout.fillWidth: true`n                            enabled: modelData.enabled`n                            from: 0.001; to: 0.999"
if ($crlf) { $u = $u.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($q, $u)
"wired"
