$q = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\ui\Inspector.qml'
$raw = [IO.File]::ReadAllText($q); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
$old = 'Label { wrapMode: Text.Wrap; Layout.fillWidth: true; text: modelData.displayName + " (" + modelData.supportLabel + ")"; Layout.fillWidth: true }'
if (-not $t.Contains($old)) { throw 'anchor' }
$t = $t.Replace($old, 'Label { wrapMode: Text.Wrap; Layout.fillWidth: true; text: modelData.displayName + " (" + modelData.supportLabel + ")" }')
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($q, $t)
# any other label that now sets Layout.fillWidth twice?
$dups = ($t -split "`n") | Where-Object { $_ -match 'Layout\.fillWidth: true.*Layout\.fillWidth: true' }
"remaining duplicates: " + @($dups).Count
