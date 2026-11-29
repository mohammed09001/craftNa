function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
$m = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\main.cpp'
$raw = [IO.File]::ReadAllText($m); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
$t = Rep $t "    if (!cycled) return fail(QStringLiteral(`"Tab did not come back to its first stop within 400 presses: a focus trap (%1 stops)`").arg(visited.size()));" @'
    // Every control Tab stops on has a name a screen reader can say: its own, or that of the control it is part of (the editor inside a spin box).
    QAccessible::setActive(true);
    QJsonArray unnamed;
    for (QQuickItem* item : std::as_const(visited)) {
      QString name;
      for (QQuickItem* p = item; p && name.isEmpty(); p = p->parentItem())
        if (QAccessibleInterface* a = QAccessible::queryAccessibleInterface(p)) name = a->text(QAccessible::Name).trimmed();
      if (name.isEmpty()) unnamed.append(describe(item));
    }
    if (!unnamed.isEmpty()) return fail(QStringLiteral("%1 control(s) have no accessible name, for example %2").arg(unnamed.size()).arg(unnamed.first().toString()));
    if (!cycled) return fail(QStringLiteral("Tab did not come back to its first stop within 400 presses: a focus trap (%1 stops)").arg(visited.size()));
'@
if (-not $t.Contains('#include <QAccessible>')) { $t = Rep $t "#include <QCommandLineParser>" "#include <QAccessible>`n#include <QCommandLineParser>" }
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($m, $t)
"ok"
