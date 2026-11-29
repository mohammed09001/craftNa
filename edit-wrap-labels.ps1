$q = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\ui\Inspector.qml'
$raw = [IO.File]::ReadAllText($q); $crlf = $raw.Contains("`r`n"); $text = $raw.Replace("`r`n", "`n")
$lines = $text -split "`n"
$start = ($lines | Select-String -Pattern 'Pull Direction card' | Select-Object -First 1).LineNumber
$end = ($lines | Select-String -Pattern 'registry \(engineeringReportManifest\)' | Select-Object -First 1).LineNumber + 6
if (-not $start -or -not $end) { throw 'region markers' }
$changed = 0
for ($i = $start - 1; $i -lt $end -and $i -lt $lines.Count; $i++) {
  $l = $lines[$i]
  # a one-line Label that does not wrap: let it wrap and take the column's width (a label that does not wrap forces its panel wider than the window)
  if ($l -match '^(\s*)Label \{ (.*) \}\s*$' -and $l -notmatch 'wrapMode') {
    $lines[$i] = $Matches[1] + 'Label { wrapMode: Text.Wrap; Layout.fillWidth: true; ' + $Matches[2] + ' }'
    $changed++
  }
}
$text = $lines -join "`n"
function Rep($t, $old, $new) { if (-not $t.Contains($old)) { throw "anchor missing: $old" }; $t.Replace($old, $new) }
# the multi-line labels that did not wrap
$text = Rep $text "                                text: qsTr(`"Result: `") + (reportsBox.view && reportsBox.view.pullDirection.card ? reportsBox.view.pullDirection.card.result : `"`")`n                                font.bold: true`n" "                                text: qsTr(`"Result: `") + (reportsBox.view && reportsBox.view.pullDirection.card ? reportsBox.view.pullDirection.card.result : `"`")`n                                font.bold: true; wrapMode: Text.Wrap; Layout.fillWidth: true`n"
$text = Rep $text "                                        + qsTr(`"  Core targets: `") + (reportsBox.view.cavity.coreTargetCount || 0) : `"`"`n                            }" "                                        + qsTr(`"  Core targets: `") + (reportsBox.view.cavity.coreTargetCount || 0) : `"`"`n                                wrapMode: Text.Wrap; Layout.fillWidth: true`n                            }"
if ($crlf) { $text = $text.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($q, $text)
"one-line labels changed: $changed"
