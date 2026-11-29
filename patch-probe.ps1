$p = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\main.cpp'
$t = [IO.File]::ReadAllText($p)
$old = "    clickItem(flipButton);`n    if (app_.tool() != QLatin1String(`"orientation`")) return fail("
$new = @'
    QString probe;
    {
      const QPointF scene = flipButton->mapToScene(QPointF(flipButton->width() / 2, flipButton->height() / 2));
      QWindowSystemInterface::handleMouseEvent(window_, scene, window_->mapToGlobal(scene), Qt::NoButton, Qt::NoButton, QEvent::MouseMove);
      probe += QStringLiteral("after move hovered=%1; ").arg(flipButton->property("hovered").toBool());
      QWindowSystemInterface::handleMouseEvent(window_, scene, window_->mapToGlobal(scene), Qt::LeftButton, Qt::LeftButton, QEvent::MouseButtonPress);
      probe += QStringLiteral("after press down=%1 grabber=%2; ").arg(flipButton->property("down").toBool()).arg(window_->mouseGrabberItem() ? window_->mouseGrabberItem()->objectName() + "/" + QString::fromLatin1(window_->mouseGrabberItem()->metaObject()->className()) : QStringLiteral("none"));
      QWindowSystemInterface::handleMouseEvent(window_, scene, window_->mapToGlobal(scene), Qt::NoButton, Qt::LeftButton, QEvent::MouseButtonRelease);
      probe += QStringLiteral("scene=%1,%2 window visible=%3 active=%4").arg(scene.x()).arg(scene.y()).arg(window_->isVisible()).arg(window_->isActive());
    }
    if (app_.tool() != QLatin1String("orientation")) return fail(probe + " | " + 
'@
$new = $new.TrimEnd("`r","`n") 
if (-not $t.Contains($old)) { throw 'anchor missing' }
$t = $t.Replace($old, $new + "QStringLiteral(")
[IO.File]::WriteAllText($p, $t)
