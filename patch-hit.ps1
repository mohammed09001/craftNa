$p = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\main.cpp'
$t = [IO.File]::ReadAllText($p)
$old = 'checked %9, hovered %10, status: %11)")'
$new = 'checked %9, hovered %10, status: %11, item under the click: %12)")'
$t = $t.Replace($old, $new)
$old2 = '.arg(app_.property("status").toString()));'
$new2 = '.arg(app_.property("status").toString()).arg(hitName(flipButton)));'
$t = $t.Replace($old2, $new2)
$helper = @'
    const auto hitName = [this](QQuickItem* item) {   // the item the mouse really lands on: what a covering item would show here
      QQuickItem* at = window_->contentItem();
      QPointF p = item->mapToScene(QPointF(item->width() / 2, item->height() / 2));
      for (bool deeper = true; deeper;) {
        deeper = false;
        const auto kids = at->childItems();
        for (auto it = kids.crbegin(); it != kids.crend(); ++it) {
          QQuickItem* k = *it;
          if (!k->isVisible() || !k->isEnabled()) continue;
          if (k->contains(k->mapFromScene(p))) { at = k; deeper = true; break; }
        }
      }
      return QStringLiteral("%1 '%2'").arg(QString::fromLatin1(at->metaObject()->className()), at->objectName());
    };

'@
$anchor = '    const auto identity = [this] { return app_.orientationState()'
$t = $t.Replace($anchor, $helper + $anchor)
[IO.File]::WriteAllText($p, $t)
