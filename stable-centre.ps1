function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
$m = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\main.cpp'
$raw = [IO.File]::ReadAllText($m); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
$helper = @'
  /// The centre of `item` in scene coordinates, once it can be clicked: the window is exposed and active, the item is visible and has a size,
  /// and its position has not changed for three polls in a row (a layout that is still settling after a start, a resize or a model that was
  /// just loaded moves a button between the moment its position is read and the moment the press arrives, and the press then misses it).
  /// Gives up after five seconds and returns what it has; `why` then names what was not so, for the test's message.
  QPointF stableCentre(QQuickItem* item, QString* why = nullptr) {
    QPointF last(-1e9, -1e9);
    int steady = 0;
    QElapsedTimer timer;
    timer.start();
    QString problem;
    while (timer.elapsed() < 5000) {
      problem.clear();
      if (!window_->isExposed()) problem = QStringLiteral("the window is not exposed");
      else if (!window_->isActive()) { window_->requestActivate(); problem = QStringLiteral("the window is not active"); }
      else if (!item->isVisible() || item->width() <= 0 || item->height() <= 0) problem = QStringLiteral("the item is not visible or has no size");
      const QPointF now = item->mapToScene(QPointF(item->width() / 2, item->height() / 2));
      steady = (problem.isEmpty() && now == last) ? steady + 1 : 0;
      last = now;
      if (steady >= 3) break;
      QEventLoop loop;
      QTimer::singleShot(30, &loop, &QEventLoop::quit);
      loop.exec();
    }
    if (why) *why = steady >= 3 ? QString() : (problem.isEmpty() ? QStringLiteral("its position kept changing") : problem);
    return last;
  }

'@
$t = Rep $t "  QString drawnAndPickedAgree(QQuickItem* item) {" ($helper + "  QString drawnAndPickedAgree(QQuickItem* item) {")
$old = "      const QPointF scene = item->mapToScene(QPointF(item->width() / 2, item->height() / 2));"
$new = "      const QPointF scene = stableCentre(item);"
$t = $t.Replace($old, $new)
$t = Rep $t "    const QPointF scene = button->mapToScene(QPointF(button->width() / 2, button->height() / 2));`n    injectMouse(scene, Qt::NoButton, Qt::NoButton, QEvent::MouseMove);" "    QString notReady;`n    const QPointF scene = stableCentre(button, &notReady);`n    if (!notReady.isEmpty()) return fail(QStringLiteral(`"the Master Mold button could not be clicked: `") + notReady);`n    injectMouse(scene, Qt::NoButton, Qt::NoButton, QEvent::MouseMove);"
$t = Rep $t 'return fail(QStringLiteral("a click on the Master Mold button did not start generating"));' 'return fail(QStringLiteral("a click on the Master Mold button did not start generating (button at %1,%2 size %3x%4, enabled %5, window active %6, status %7)").arg(scene.x()).arg(scene.y()).arg(button->width()).arg(button->height()).arg(button->property("enabled").toBool()).arg(window_->isActive()).arg(app_.masterMold().value("status").toString()));'
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($m, $t)
"count of stableCentre uses: " + ([regex]::Matches($t, 'stableCentre\(')).Count
