function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
$m = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\main.cpp'
$raw = [IO.File]::ReadAllText($m); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
$s = $t.IndexOf("      std::function<bool(QQuickItem*, QQuickItem*)> inside")
$e = $t.IndexOf("      for (int i = 0; i < 6; ++i) {")
if ($s -lt 0 -or $e -lt $s) { throw 'markers' }
$new = @'
      // The dialog's items live in the window's overlay: the focus must be on the dialog's own popup item or one of its controls.
      const auto inPopup = [](QQuickItem* item) {
        for (QQuickItem* p = item; p; p = p->parentItem())
          if (QByteArray(p->metaObject()->className()).contains("QQuickPopupItem")) return true;
        return false;
      };
      QQuickItem* focused = window_->activeFocusItem();
      if (!inPopup(focused)) return fail(QStringLiteral("the open error dialog does not hold the keyboard focus (it is on %1)").arg(describe(focused)));
'@
$t = $t.Remove($s, $e - $s).Insert($s, $new + "`n")
$t = Rep $t "        if (!now || now->objectName().startsWith(QLatin1String(`"cutFace`")) || now->objectName().startsWith(QLatin1String(`"section`")))`n          return fail(QStringLiteral(`"Tab left the modal dialog and went to %1`").arg(describe(now)));" "        if (!inPopup(now)) return fail(QStringLiteral(`"Tab left the modal dialog and went to %1`").arg(describe(now)));"
$t = Rep $t "      Q_UNUSED(dialogRoot);`n      Q_UNUSED(inside);`n" ""
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($m, $t)
"ok"
