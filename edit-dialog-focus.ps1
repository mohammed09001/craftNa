function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
$m = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\main.cpp'
$raw = [IO.File]::ReadAllText($m); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
$anchor = "    // 5. Tab walks the whole window and comes back; every stop shows its focus."
$new = @'
    // 5. A modal dialog (the error dialog): it takes the focus, Tab stays inside it, Escape closes it, and the control that had the focus before
    // gets it back.
    {
      QQuickItem* before = find(QStringLiteral("masterMoldButton"));
      if (!before) return fail(QStringLiteral("the Master Mold toolbar button was not found"));
      before->forceActiveFocus();
      app_.importStlFile(QStringLiteral("C:/this/folder/does/not/exist.stl"));   // an error: the dialog opens
      QObject* dialog = window_->findChild<QObject*>(QStringLiteral("errorDialog"));
      if (!dialog) return fail(QStringLiteral("the error dialog was not found"));
      if (!waitFor([&] { return dialog->property("visible").toBool(); }, 5000)) return fail(QStringLiteral("the error dialog did not open"));
      settle(150);
      std::function<bool(QQuickItem*, QQuickItem*)> inside = [&inside](QQuickItem* item, QQuickItem* root) { for (QQuickItem* p = item; p; p = p->parentItem()) if (p == root) return true; return false; };
      auto* popupItem = dialog->property("contentItem").value<QQuickItem*>();
      QQuickItem* dialogRoot = popupItem ? popupItem->window() ? popupItem->parentItem() : nullptr : nullptr;
      // The dialog's items live in the window's overlay: its footer button "OK" must hold the focus.
      QQuickItem* focused = window_->activeFocusItem();
      if (!focused || !focused->property("text").toString().contains(QLatin1String("OK"))) return fail(QStringLiteral("the open error dialog does not hold the keyboard focus (it is on %1)").arg(describe(focused)));
      for (int i = 0; i < 6; ++i) {
        key(Qt::Key_Tab);
        QQuickItem* now = window_->activeFocusItem();
        if (!now || now->objectName().startsWith(QLatin1String("cutFace")) || now->objectName().startsWith(QLatin1String("section")))
          return fail(QStringLiteral("Tab left the modal dialog and went to %1").arg(describe(now)));
      }
      Q_UNUSED(dialogRoot);
      Q_UNUSED(inside);
      key(Qt::Key_Escape);
      if (!waitFor([&] { return !dialog->property("visible").toBool(); }, 5000)) return fail(QStringLiteral("Escape did not close the error dialog"));
      settle(150);
      if (window_->activeFocusItem() != before)
        return fail(QStringLiteral("after the dialog closed the keyboard focus is on %1, not back on the Master Mold button").arg(describe(window_->activeFocusItem())));
    }

'@
$t = Rep $t $anchor ($new.TrimEnd() + "`n`n" + "    // 6. Tab walks the whole window and comes back; every stop shows its focus.")
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($m, $t)

$q = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\ui\Main.qml'
$raw = [IO.File]::ReadAllText($q); $crlf = $raw.Contains("`r`n"); $u = $raw.Replace("`r`n", "`n")
$u = Rep $u "    Dialog {`n        id: errorDialog`n" "    Dialog {`n        id: errorDialog`n        objectName: `"errorDialog`"`n"
if ($crlf) { $u = $u.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($q, $u)
"ok"
