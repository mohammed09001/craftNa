$m = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\main.cpp'
$raw = [IO.File]::ReadAllText($m); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }

$before = [regex]::Matches($t, 'QWindowSystemInterface::handleMouseEvent\(').Count
$t = [regex]::Replace($t, 'QWindowSystemInterface::handleMouseEvent\(window_, scene, window_->mapToGlobal\(scene\), ([^;]+)\);', 'injectMouse(scene, $1);')
$after = [regex]::Matches($t, 'QWindowSystemInterface::handleMouseEvent\(').Count
$t = Rep $t 'QWindowSystemInterface::handleWheelEvent(window_, scene, window_->mapToGlobal(scene), QPoint(), QPoint(0, 120), Qt::NoModifier);' 'QWindowSystemInterface::handleWheelEvent(window_, scene * window_->devicePixelRatio(), window_->mapToGlobal(scene) * window_->devicePixelRatio(), QPoint(), QPoint(0, 120), Qt::NoModifier);'
$t = Rep $t 'const auto over = QWindowSystemInterface::handleDrag(window_, &mime, where, Qt::CopyAction, Qt::LeftButton, Qt::NoModifier);' 'const QPoint nativeWhere = (QPointF(where) * window_->devicePixelRatio()).toPoint();   // the platform interface takes native pixels`n      const auto over = QWindowSystemInterface::handleDrag(window_, &mime, nativeWhere, Qt::CopyAction, Qt::LeftButton, Qt::NoModifier);'
$t = Rep $t 'QWindowSystemInterface::handleDrop(window_, &mime, where, Qt::CopyAction, Qt::LeftButton, Qt::NoModifier);' 'QWindowSystemInterface::handleDrop(window_, &mime, nativeWhere, Qt::CopyAction, Qt::LeftButton, Qt::NoModifier);'
# the injector, next to whenViewportSettled's helpers: a member of the Smoke class
$anchor = '  void dropEventsSequence() { whenViewportSettled'
$helper = @'
  // The platform interface takes NATIVE pixels (QTest's own mouse helpers convert the same way); every position in these tests is in the
  // window's device-independent pixels, as the application sees them, so it is scaled by the window's device pixel ratio here. Without this
  // the real-input tests only held at a display scale of 100 %.
  void injectMouse(const QPointF& scene, Qt::MouseButtons buttons, Qt::MouseButton button, QEvent::Type type) {
    const qreal dpr = window_->devicePixelRatio();
    QWindowSystemInterface::handleMouseEvent(window_, scene * dpr, window_->mapToGlobal(scene) * dpr, buttons, button, type);
  }
'@
$t = Rep $t $anchor ($helper.TrimEnd() + "`n" + $anchor)
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($m, $t)
"mouse calls: $before -> direct calls left: $after"
