$p = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\main.cpp'
$t = [IO.File]::ReadAllText($p)
$old = 'window_->mouseGrabberItem() ? window_->mouseGrabberItem()->objectName() + "/" + QString::fromLatin1(window_->mouseGrabberItem()->metaObject()->className()) : QStringLiteral("none"));'
$new = @'
[this] {
        QString chain;
        for (QQuickItem* g = window_->mouseGrabberItem(); g; g = g->parentItem())
          chain += QStringLiteral("%1[%2 %3,%4 %5x%6 z=%7] < ").arg(QString::fromLatin1(g->metaObject()->className()), g->objectName()).arg(g->mapToScene(QPointF(0, 0)).x()).arg(g->mapToScene(QPointF(0, 0)).y()).arg(g->width()).arg(g->height()).arg(g->z());
        return chain.isEmpty() ? QStringLiteral("none") : chain;
      }());
'@
if (-not $t.Contains($old)) { throw 'anchor missing' }
$t = $t.Replace($old, $new.TrimEnd("`r","`n"))
[IO.File]::WriteAllText($p, $t)
