$m = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\main.cpp'
$raw = [IO.File]::ReadAllText($m); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
$s = $t.IndexOf("    // The pixel the controller says is on the plane must be the plane in the rendered frame")
$e = $t.IndexOf("    // Hover (no timer: the planes are few)")
if ($s -lt 0 -or $e -lt $s) { throw 'markers' }
$new = @'
    // The pixel the controller says is on the plane must be the plane in the rendered frame, whatever the display scale. The ray of a pixel and
    // the frame are made by different code, and at a scale other than 100 % a mix-up of device-independent and device pixels would put the
    // pick far from the slab. The test: a plane under the pointer is drawn brighter than an idle one, so the frame with the pointer on it and
    // the frame without must differ at that pixel (the frame is in device pixels).
    {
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
      if (hovered.isNull() || idle.isNull() || hovered.size() != idle.size()) return fail(QStringLiteral("no frames could be grabbed to check the plane's pixel"));
      const QPointF origin = item->mapToScene(QPointF(0, 0));
      const QPoint device(qRound((onPlane.x() + origin.x()) * dpr), qRound((onPlane.y() + origin.y()) * dpr));
      int best = 0;
      for (int dy = -3; dy <= 3; ++dy)
        for (int dx = -3; dx <= 3; ++dx) {   // a few pixels around it: the slab is thin where it is seen edge-on
          const int x = qBound(0, device.x() + dx, hovered.width() - 1), y = qBound(0, device.y() + dy, hovered.height() - 1);
          const QColor a = hovered.pixelColor(x, y), b = idle.pixelColor(x, y);
          best = std::max(best, std::abs(a.red() - b.red()) + std::abs(a.green() - b.green()) + std::abs(a.blue() - b.blue()));
        }
      if (best < 12) return fail(QStringLiteral("the pixel (%1, %2) that the controller picks as the plane does not change when the plane is hovered (device pixel %3, %4, scale %5, change %6)")
                                     .arg(onPlane.x()).arg(onPlane.y()).arg(device.x()).arg(device.y()).arg(dpr).arg(best));
    }

'@
$t = $t.Remove($s, $e - $s).Insert($s, $new)
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($m, $t)
"ok"
