$m = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\main.cpp'
$raw = [IO.File]::ReadAllText($m); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
$s = $t.IndexOf('  // Keyboard use through REAL key events (P2-1)')
$e = $t.IndexOf('  void eraserEventsSequence() { whenViewportSettled')
if ($s -lt 0 -or $e -lt $s) { throw 'markers' }
$b = [IO.File]::ReadAllText('D:\CraftNative\ext-focus-body2.txt').Replace("`r`n", "`n")
$t = $t.Remove($s, $e - $s).Insert($s, $b)
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($m, $t)

function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
$q = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\ui\Inspector.qml'
$raw = [IO.File]::ReadAllText($q); $crlf = $raw.Contains("`r`n"); $u = $raw.Replace("`r`n", "`n")
$u = Rep $u "                        TextField {`n                            text: Number(modelData.coordinateMm).toFixed(2)" "                        TextField {`n                            objectName: `"extensionField:`" + modelData.axis`n                            text: Number(modelData.coordinateMm).toFixed(2)"
$u = Rep $u "                                delegate: CraftCheckBox {`n                                    required property var modelData`n                                    text: modelData.name" "                                delegate: CraftCheckBox {`n                                    required property var modelData`n                                    objectName: `"masterPiece:`" + modelData.key`n                                    text: modelData.name"
$u = Rep $u "                            Slider {`n                                Layout.fillWidth: true; from: 2; to: 50`n                                value: modelData.mainDiameterMm" "                            Slider {`n                                objectName: `"sprueMainSlider:`" + modelData.operationId`n                                Layout.fillWidth: true; from: 2; to: 50`n                                value: modelData.mainDiameterMm"
$u = Rep $u "                            Slider {`n                                Layout.fillWidth: true; from: 2; to: Math.max(2.1, modelData.mainDiameterMm)" "                            Slider {`n                                objectName: `"sprueNeckSlider:`" + modelData.operationId`n                                Layout.fillWidth: true; from: 2; to: Math.max(2.1, modelData.mainDiameterMm)"
if ($crlf) { $u = $u.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($q, $u)

$c = 'D:\CraftNative\worktrees\native-desktop-migration\native\tests\CMakeLists.txt'
$raw = [IO.File]::ReadAllText($c); $crlf = $raw.Contains("`r`n"); $v = $raw.Replace("`r`n", "`n")
$v = Rep $v "            --focus-events`n" "            --generate-mold --focus-events`n"
$v = Rep $v "set_tests_properties(app_smoke_focus PROPERTIES`n    ENVIRONMENT_MODIFICATION `"PATH=path_list_prepend:`${CRAFT_QT_BIN_DIR}`"`n    TIMEOUT 120" "set_tests_properties(app_smoke_focus PROPERTIES`n    ENVIRONMENT_MODIFICATION `"PATH=path_list_prepend:`${CRAFT_QT_BIN_DIR}`"`n    TIMEOUT 420"
if ($crlf) { $v = $v.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($c, $v)
"swapped"
