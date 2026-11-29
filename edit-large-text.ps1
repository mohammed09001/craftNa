function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
function Edit($path, [scriptblock]$apply) {
  $raw = [IO.File]::ReadAllText($path); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
  $t = & $apply $t
  if ($crlf) { $t = $t.Replace("`n", "`r`n") }
  [IO.File]::WriteAllText($path, $t)
}
$root = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\ui'
Edit "$root\CraftCheckBox.qml" { param($t)
  $t = Rep $t "    id: control`n" "    id: control`n    Layout.minimumWidth: 80   // when in a layout: a long label wraps rather than widening the panel`n"
  $t = Rep $t "        verticalAlignment: Text.AlignVCenter`n        elide: Text.ElideRight`n" "        verticalAlignment: Text.AlignVCenter`n        wrapMode: Text.Wrap   // a long label (a mold or piece name, or a larger text size) wraps instead of being cut off`n"
  $t = Rep $t "import QtQuick.Controls`n" "import QtQuick.Controls`nimport QtQuick.Layouts`n"
  $t
}
Edit "$root\Main.qml" { param($t)
  $t = Rep $t "    minimumWidth: 880`n" "    minimumWidth: 880`n"
  $t
}
"edit-large-text step 1 ok"
