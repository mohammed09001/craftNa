function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
$q = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\ui\Inspector.qml'
$raw = [IO.File]::ReadAllText($q); $crlf = $raw.Contains("`r`n"); $u = $raw.Replace("`r`n", "`n")
# printer volume
$u = Rep $u 'SpinBox { id: printerX; Layout.fillWidth: true;' 'SpinBox { id: printerX; Accessible.name: qsTr("Printer build volume X (mm)"); Layout.fillWidth: true;'
$u = Rep $u 'SpinBox { id: printerY; Layout.fillWidth: true;' 'SpinBox { id: printerY; Accessible.name: qsTr("Printer build volume Y (mm)"); Layout.fillWidth: true;'
$u = Rep $u 'SpinBox { id: printerZ; Layout.fillWidth: true;' 'SpinBox { id: printerZ; Accessible.name: qsTr("Printer build volume Z (mm)"); Layout.fillWidth: true;'
# extension coordinate
$u = Rep $u "                            objectName: `"extensionField:`" + modelData.axis`n" "                            objectName: `"extensionField:`" + modelData.axis`n                            Accessible.name: qsTr(`"Extra cut position on the %1 axis (mm)`").arg(modelData.axis.toUpperCase())`n"
# mold clearance spin box
$u = Rep $u "                    SpinBox {`n                        from: app.minMoldClearanceMm; to: app.maxMoldClearanceMm" "                    SpinBox {`n                        Accessible.name: qsTr(`"Mold clearance (mm)`")`n                        from: app.minMoldClearanceMm; to: app.maxMoldClearanceMm"
# mold opacity
$u = Rep $u 'Slider { Layout.fillWidth: true; from: 0.1; to: 1; value: app.moldOpacity;' 'Slider { Accessible.name: qsTr("Mold opacity"); Layout.fillWidth: true; from: 0.1; to: 1; value: app.moldOpacity;'
# cavity clearance
$u = Rep $u "                    Slider {`n                        Layout.fillWidth: true`n                        from: 0; to: app.maxCavityClearanceMm; stepSize: 0.1" "                    Slider {`n                        Accessible.name: qsTr(`"Cavity clearance (mm)`")`n                        Layout.fillWidth: true`n                        from: 0; to: app.maxCavityClearanceMm; stepSize: 0.1"
# cut-face slider
$u = Rep $u "                            objectName: `"cutFaceSlider:`" + modelData.face`n" "                            objectName: `"cutFaceSlider:`" + modelData.face`n                            Accessible.name: qsTr(`"Position of the %1 cutting plane`").arg(modelData.face)`n"
# sprue sliders
$u = Rep $u "                                objectName: `"sprueMainSlider:`" + modelData.operationId`n" "                                objectName: `"sprueMainSlider:`" + modelData.operationId`n                                Accessible.name: qsTr(`"Main diameter of %1 (mm)`").arg(modelData.operationId)`n"
$u = Rep $u "                                objectName: `"sprueNeckSlider:`" + modelData.operationId`n" "                                objectName: `"sprueNeckSlider:`" + modelData.operationId`n                                Accessible.name: qsTr(`"Entry neck diameter of %1 (mm)`").arg(modelData.operationId)`n"
if ($crlf) { $u = $u.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($q, $u)
"a11y ok"
