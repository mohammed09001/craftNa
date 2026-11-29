function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
$m = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\main.cpp'
$raw = [IO.File]::ReadAllText($m); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
# drop the debug block
$s = $t.IndexOf("      {`n        QAccessibleInterface* own")
$e = $t.IndexOf("      if (name.isEmpty()) unnamed.append(describe(item));")
if ($s -lt 0 -or $e -lt $s) { throw 'debug markers' }
$t = $t.Remove($s, $e - $s)
# name resolution: the accessibility name, or the text of a button-like control (Qt Quick Controls say that text as the name)
$t = Rep $t "      for (QQuickItem* p = item; p && name.isEmpty(); p = p->parentItem())`n        if (QAccessibleInterface* a = QAccessible::queryAccessibleInterface(p)) name = a->text(QAccessible::Name).trimmed();" "      for (QQuickItem* p = item; p && name.isEmpty(); p = p->parentItem()) {`n        if (QAccessibleInterface* a = QAccessible::queryAccessibleInterface(p)) name = a->text(QAccessible::Name).trimmed();`n        const QByteArray type = p->metaObject()->className();`n        if (name.isEmpty() && (type.contains(`"Button`") || type.contains(`"CheckBox`"))) name = p->property(`"text`").toString().remove(QLatin1Char('&')).trimmed();   // a button is named by its text`n      }"
$t = Rep $t "    // Every control Tab stops on has a name a screen reader can say: its own, or that of the control it is part of (the editor inside a spin box)." "    // Every control Tab stops on has a name a screen reader can say: an Accessible.name, the text of a button or check box, or the name of the control`n    // it is part of (the editor inside a spin box). Sliders and spin boxes have no text, so they need an Accessible.name of their own."
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($m, $t)
"ok"
