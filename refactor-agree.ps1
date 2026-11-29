$m = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\main.cpp'
$raw = [IO.File]::ReadAllText($m); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }

# 1. cut the block out of planeDragEventsBody
$s = $t.IndexOf("    // What is drawn as a plane must be what the controller picks as a plane, whatever the display scale.")
$e = $t.IndexOf("    // Hover (no timer: the planes are few)")
if ($s -lt 0 -or $e -lt $s) { throw 'markers' }
$t = $t.Remove($s, $e - $s)
$call = @'
    // What is drawn as a plane must be what the controller picks as a plane, at this display scale and after the window is resized (below).
    if (const QString problem = drawnAndPickedAgree(item); !problem.isEmpty()) return fail(problem);

'@
$t = $t.Insert($s, $call)

# 2. the member function, before dropEventsSequence
$member = @'
  // What is drawn as a plane must be what the controller picks as a plane, whatever the display scale and the window size. The ray of a pixel and
  // the frame are made by different code, and a mix-up of device-independent and device pixels, or a stale viewport size after a resize, would put
  // the drawn slab far from where the pick finds it. The test: a plane under the pointer is drawn brighter than an idle one, so the pixels that
  // differ between the frame with the pointer on the plane and the frame without are drawn plane; each of them (in device pixels) must be picked
  // as a plane. (The pick ignores what is in front of a slab, as the reference's raycast does, so the picked area may be larger than the drawn
  // one, never smaller.) Needs the 'top' and 'left' planes chosen. Returns the problem, or nothing.
  QString drawnAndPickedAgree(QQuickItem* item) {
    const int w = static_cast<int>(item->width()), h = static_cast<int>(item->height());
    app_.camera()->setViewportSize(w, h);
    QPoint onPlane(-1, -1);
    for (int y = h / 6; y < h * 5 / 6 && onPlane.x() < 0; y += 3)
      for (int x = w / 8; x < w * 7 / 8 && onPlane.x() < 0; x += 3)
        if (app_.cutPlaneHoverAt(x, y, w, h) && app_.cutPlanes().value("planeHoverFace").toString() == QLatin1String("top")) onPlane = QPoint(x, y);
    app_.cutPlaneLeave();
    if (onPlane.x() < 0) return QStringLiteral("no pixel on the top cutting plane (viewport %1 x %2)").arg(w).arg(h);
    const qreal dpr = window_->devicePixelRatio();
    const auto frameNow = [this, dpr] {
      QImage frame;
      for (int attempt = 0; attempt < 20 && (frame.isNull() || frame.width() != qRound(window_->width() * dpr)); ++attempt) {
        QEventLoop loop;
        QTimer::singleShot(120, &loop, &QEventLoop::quit);
        loop.exec();
        frame = window_->grabWindow();
      }
      return frame;
    };
    app_.cutPlaneHoverAt(onPlane.x(), onPlane.y(), w, h);
    const QImage hovered = frameNow();
    app_.cutPlaneLeave();
    const QImage idle = frameNow();
    if (hovered.isNull() || idle.isNull() || hovered.size() != idle.size()) return QStringLiteral("no frames could be grabbed to check the planes' pixels");
    const QPointF origin = item->mapToScene(QPointF(0, 0));
    int drawn = 0, picked = 0;
    for (int y = 0; y < hovered.height(); y += 4)
      for (int x = 0; x < hovered.width(); x += 4) {
        const QColor a = hovered.pixelColor(x, y), b = idle.pixelColor(x, y);
        if (std::abs(a.red() - b.red()) + std::abs(a.green() - b.green()) + std::abs(a.blue() - b.blue()) <= 20) continue;
        const double lx = x / dpr - origin.x(), ly = y / dpr - origin.y();
        if (lx < 0 || ly < 0 || lx >= w || ly >= h) continue;
        ++drawn;
        if (app_.cutPlaneHoverAt(lx, ly, w, h)) ++picked;
      }
    app_.cutPlaneLeave();
    if (drawn < 200) return QStringLiteral("the hovered plane changed only %1 sampled pixels of the frame (scale %2, viewport %3 x %4): too few to compare with the pick").arg(drawn).arg(dpr).arg(w).arg(h);
    if (picked < drawn * 95 / 100)
      return QStringLiteral("only %1 of %2 sampled pixels that are drawn as a plane are picked as one (scale %3, viewport %4 x %5): the drawing and the picking disagree").arg(picked).arg(drawn).arg(dpr).arg(w).arg(h);
    return {};
  }
'@
$t = Rep $t "  void dropEventsSequence() { whenViewportSettled" ($member.TrimEnd() + "`n" + "  void dropEventsSequence() { whenViewportSettled")

# 3. after the drag test, the same agreement after resizing the window (the real handlers update the camera's viewport size)
$old = "    renderNow();`n#endif`n  }`n  void eraserEventsSequence()"
if (-not $t.Contains($old)) { throw 'tail anchor' }
$resize = @'
    // The window is resized (down to its minimum, then up): the viewport follows through the application's own handlers, and the drawing and the
    // picking still agree.
    const QSize startSize = window_->size();
    for (const QSize& size : {QSize(std::max(window_->minimumWidth(), 940), std::max(window_->minimumHeight(), 560)), QSize(1500, 900)}) {
      window_->resize(size);
      QEventLoop loop;
      QTimer::singleShot(400, &loop, &QEventLoop::quit);
      loop.exec();
      if (window_->width() < size.width() - 60) continue;   // the screen cannot hold this size: not a failure of the application
      if (const QString problem = drawnAndPickedAgree(item); !problem.isEmpty()) return fail(QStringLiteral("after resizing the window to %1 x %2: %3").arg(window_->width()).arg(window_->height()).arg(problem));
    }
    window_->resize(startSize);
    renderNow();
#endif
  }
  void eraserEventsSequence()
'@
$t = $t.Replace($old, $resize.TrimEnd())
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($m, $t)
"ok"
