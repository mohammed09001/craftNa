function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
$m = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\main.cpp'
$raw = [IO.File]::ReadAllText($m); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
$old = '    if (onPlane.x() < 0) return fail(QStringLiteral("no pixel on the top cutting plane"));' + "`n"
$new = @'
    if (onPlane.x() < 0) return fail(QStringLiteral("no pixel on the top cutting plane"));

    // The pixel the controller says is on the plane must be the plane in the rendered frame, whatever the display scale: the ray of a pixel and
    // the frame are made by different code, and at a scale other than 100 % a mix-up of device-independent and device pixels would show here.
    // (The amber slab, 0.22 over the dark background, is red-heavy; the part is blue-heavy.) The frame is in device pixels.
    {
      const qreal dpr = window_->devicePixelRatio();
      QImage frame;
      for (int attempt = 0; attempt < 20 && (frame.isNull() || frame.width() != qRound(window_->width() * dpr)); ++attempt) {
        QEventLoop loop;
        QTimer::singleShot(100, &loop, &QEventLoop::quit);
        loop.exec();
        frame = window_->grabWindow();
      }
      if (frame.isNull()) return fail(QStringLiteral("no frame could be grabbed to check the plane's pixel"));
      const QPoint device(qRound((onPlane.x() + item->mapToScene(QPointF(0, 0)).x()) * dpr), qRound((onPlane.y() + item->mapToScene(QPointF(0, 0)).y()) * dpr));
      bool amber = false;
      for (int dy = -3; dy <= 3 && !amber; ++dy)
        for (int dx = -3; dx <= 3 && !amber; ++dx) {   // a few pixels around it: the slab is thin where it is seen edge-on
          const QColor c = frame.pixelColor(qBound(0, device.x() + dx, frame.width() - 1), qBound(0, device.y() + dy, frame.height() - 1));
          amber = c.red() > c.blue() + 15 && c.red() > 40;
        }
      if (!amber) return fail(QStringLiteral("the pixel (%1, %2) that the controller picks as the plane is not amber in the frame (device pixel %3, %4, scale %5)")
                                  .arg(onPlane.x()).arg(onPlane.y()).arg(device.x()).arg(device.y()).arg(dpr));
    }

'@
$t = Rep $t $old $new
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($m, $t)
"ok"
