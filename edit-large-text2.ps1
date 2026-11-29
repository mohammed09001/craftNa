function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
function Edit($path, [scriptblock]$apply) {
  $raw = [IO.File]::ReadAllText($path); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
  $t = & $apply $t
  if ($crlf) { $t = $t.Replace("`n", "`r`n") }
  [IO.File]::WriteAllText($path, $t)
}
$root = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\ui'
Edit "$root\Main.qml" { param($t)
  $t = Rep $t "    minimumWidth: 910`n" "    // The inspector's width follows the text size (Windows' Text size setting makes every row wider): at the normal size it is 340 px and may be`n    // dragged down to 260; with larger text both grow, and so does the window's minimum, so the viewport always keeps its 300 px.`n    FontMetrics { id: uiMetrics }`n    readonly property int inspectorPreferredWidth: Math.max(340, Math.round(uiMetrics.averageCharacterWidth * 48))`n    readonly property int inspectorMinimumWidth: Math.max(260, Math.round(uiMetrics.averageCharacterWidth * 37))`n    minimumWidth: Math.max(910, 300 + inspectorMinimumWidth + 20)`n"
  $t = Rep $t "            SplitView.preferredWidth: 340`n            SplitView.minimumWidth: 260" "            SplitView.preferredWidth: window.inspectorPreferredWidth`n            SplitView.minimumWidth: window.inspectorMinimumWidth"
  $t
}
Edit "$root\Inspector.qml" { param($t)
  $t = Rep $t "                                Layout.fillWidth: true; from: 2; to: 50`n" "                                Layout.fillWidth: true; Layout.minimumWidth: 40; from: 2; to: 50`n"
  $t = Rep $t "                                Layout.fillWidth: true; from: 2; to: Math.max(2.1, modelData.mainDiameterMm)`n" "                                Layout.fillWidth: true; Layout.minimumWidth: 40; from: 2; to: Math.max(2.1, modelData.mainDiameterMm)`n"
  $t
}
"step 2 ok"
