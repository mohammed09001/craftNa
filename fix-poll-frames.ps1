$m = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\main.cpp'
$raw = [IO.File]::ReadAllText($m); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
$old = @'
    app_.cutPlaneHoverAt(onPlane.x(), onPlane.y(), w, h);
    const QImage hovered = frameNow();
    app_.cutPlaneLeave();
    const QImage idle = frameNow();
    if (hovered.isNull() || idle.isNull() || hovered.size() != idle.size()) return QStringLiteral("no frames could be grabbed to check the planes' pixels");
'@
$new = @'
    // The idle frame first; then the hover, and frames are taken until one differs from the idle one (a change of the scene reaches the
    // screen on the next rendered frame, and after a resize that can be a moment later), for at most three seconds.
    app_.cutPlaneLeave();
    const QImage idle = frameNow();
    app_.cutPlaneHoverAt(onPlane.x(), onPlane.y(), w, h);
    QImage hovered = frameNow();
    for (int attempt = 0; attempt < 30 && !hovered.isNull() && hovered == idle; ++attempt) hovered = frameNow();
    if (hovered.isNull() || idle.isNull() || hovered.size() != idle.size()) return QStringLiteral("no frames could be grabbed to check the planes' pixels");
'@
$t = Rep $t $old $new
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($m, $t)
"ok"
