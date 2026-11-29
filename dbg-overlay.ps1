function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
$m = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\main.cpp'
$raw = [IO.File]::ReadAllText($m); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
$t = Rep $t "      if (best < 12 && !summary_.isEmpty()) { hovered.save(summary_ + QStringLiteral(`".hover.png`")); idle.save(summary_ + QStringLiteral(`".idle.png`")); }" @'
      if (best < 12 && !summary_.isEmpty()) {
        QImage overlay = hovered.convertToFormat(QImage::Format_ARGB32);
        const QPointF o = item->mapToScene(QPointF(0, 0));
        for (int y = 0; y < h; y += 5)
          for (int x = 0; x < w; x += 5) {
            if (!app_.cutPlaneHoverAt(x, y, w, h)) continue;
            const QString face = app_.cutPlanes().value("planeHoverFace").toString();
            const QColor mark = face == QLatin1String("top") ? QColor(255, 0, 255) : QColor(0, 255, 0);
            const int px = qRound((x + o.x()) * dpr), py = qRound((y + o.y()) * dpr);
            for (int d = 0; d < 2; ++d) if (px + d < overlay.width() && py < overlay.height()) overlay.setPixelColor(px + d, py, mark);
          }
        app_.cutPlaneLeave();
        overlay.save(summary_ + QStringLiteral(".overlay.png"));
      }
'@
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($m, $t)
