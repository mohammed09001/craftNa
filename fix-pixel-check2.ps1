$m = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\main.cpp'
$raw = [IO.File]::ReadAllText($m); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
$s = $t.IndexOf("    // The pixel the controller says is on the plane must be the plane in the rendered frame")
$e = $t.IndexOf("    // Hover (no timer: the planes are few)")
if ($s -lt 0 -or $e -lt $s) { throw 'markers' }
$new = @'
    // What is drawn as a plane must be what the controller picks as a plane, whatever the display scale. The ray of a pixel and the frame are made
    // by different code, and at a scale other than 100 % a mix-up of device-independent and device pixels would put the drawn slab far from
    // where the pick finds it. The test: a plane under the pointer is drawn brighter than an idle one, so the pixels that differ between the
    // frame with the pointer on the plane and the frame without are drawn plane; each of them (in device pixels) must be picked as a plane.
    // (The pick ignores what is in front of a slab, as the reference's raycast does, so the picked area may be larger than the drawn one,
    // never smaller.)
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
      if (hovered.isNull() || idle.isNull() || hovered.size() != idle.size()) return fail(QStringLiteral("no frames could be grabbed to check the planes' pixels"));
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
      if (drawn < 200) return fail(QStringLiteral("the hovered plane changed only %1 sampled pixels of the frame (scale %2): too few to compare with the pick").arg(drawn).arg(dpr));
      if (picked < drawn * 95 / 100)
        return fail(QStringLiteral("only %1 of %2 sampled pixels that are drawn as a plane are picked as one (scale %3): the drawing and the picking disagree").arg(picked).arg(drawn).arg(dpr));
    }

'@
$t = $t.Remove($s, $e - $s).Insert($s, $new)
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($m, $t)
"ok"
