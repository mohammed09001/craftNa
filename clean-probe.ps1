$p = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\main.cpp'
$t = [IO.File]::ReadAllText($p)
# 1. drop the hit-test helper
$s = $t.IndexOf('    const auto hitName = [this]')
$e = $t.IndexOf('    const auto identity = [this]')
if ($s -lt 0 -or $e -lt $s) { throw 'hitName anchors' }
$t = $t.Remove($s, $e - $s)
# 2. replace the probe block and its long failure message with a plain click
$s = $t.IndexOf('    QString probe;')
$e = $t.IndexOf("    key(Qt::Key_Left);`n    if (identity()) return fail(QStringLiteral(`"the Left arrow")
if ($s -lt 0 -or $e -lt $s) { throw 'probe anchors' }
$plain = "    clickItem(flipButton);`n    if (app_.tool() != QLatin1String(`"orientation`")) return fail(QStringLiteral(`"clicking Flip did not select the Flip tool (tool: %1)`").arg(app_.tool()));`n"
$t = $t.Remove($s, $e - $s).Insert($s, $plain)
[IO.File]::WriteAllText($p, $t)
