function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
function Edit($path, [scriptblock]$apply) {
  $raw = [IO.File]::ReadAllText($path); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
  $t = & $apply $t
  if ($crlf) { $t = $t.Replace("`n", "`r`n") }
  [IO.File]::WriteAllText($path, $t)
}
$root = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\ui'
Edit "$root\Main.qml" { param($t)
  $t = Rep $t "    header: ToolBar {`n        RowLayout {`n            anchors.fill: parent`n            spacing: 2   // the buttons carry their own padding; the whole toolbar must fit the minimum window width" "    header: ToolBar {`n        // A Flow, not a row: at the normal text size every button is on one line, and with a larger text size (Windows' Text size setting) or a`n        // narrow window the buttons that do not fit go on a second line instead of leaving the window (P2-2).`n        contentHeight: toolbarFlow.implicitHeight`n        Flow {`n            id: toolbarFlow`n            width: parent.width`n            spacing: 2   // the buttons carry their own padding"
  $t = Rep $t "            ToolButton { objectName: `"redoButton`"; action: redoAction }`n            Item { Layout.fillWidth: true }`n        }`n    }" "            ToolButton { objectName: `"redoButton`"; action: redoAction }`n        }`n    }"
  $t
}
Edit "$root\Inspector.qml" { param($t)
  $t = Rep $t "                            Layout.preferredWidth: 96   // the same width in every row, so the sliders start at the same place" "                            Layout.preferredWidth: Math.max(96, implicitWidth)   // the same width in every row at the normal text size, so the sliders start at the same place; wider when the text is larger"
  $t = Rep $t "                            objectName: `"cutFaceSlider:`" + modelData.face`n                            Accessible.name: qsTr(`"Position of the %1 cutting plane`").arg(modelData.face)`n                            Layout.fillWidth: true" "                            objectName: `"cutFaceSlider:`" + modelData.face`n                            Accessible.name: qsTr(`"Position of the %1 cutting plane`").arg(modelData.face)`n                            Layout.fillWidth: true; Layout.minimumWidth: 40"
  $t
}
"ok"
