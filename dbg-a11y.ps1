function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
$m = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\main.cpp'
$raw = [IO.File]::ReadAllText($m); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
$old = "      if (name.isEmpty()) unnamed.append(describe(item));"
$t = Rep $t $old "      {`n        QAccessibleInterface* own = QAccessible::queryAccessibleInterface(item);`n        qInfo().noquote() << `"A11YDBG`" << describe(item) << `"iface:`" << (own ? `"yes name='`" + own->text(QAccessible::Name) + `"' role=`" + QString::number(static_cast<int>(own->role())) : QStringLiteral(`"none`")) << `"resolved='`" + name + `"'`";`n      }`n$old"
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($m, $t)
