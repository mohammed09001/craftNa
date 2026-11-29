function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
function Edit($path, [scriptblock]$apply) {
  $raw = [IO.File]::ReadAllText($path); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
  $t = & $apply $t
  if ($crlf) { $t = $t.Replace("`n", "`r`n") }
  [IO.File]::WriteAllText($path, $t)
}
$root = 'D:\CraftNative\worktrees\native-desktop-migration\native\app'
Edit "$root\ProjectBench.h" { param($t)
  $t = Rep $t "  QString label;`n};" "  QString label;`n  /// `"project`" (the default): import, saves, autosave, opens. `"mold`": import, then the mold at High and at Standard quality (one split at the`n  /// default clearance). `"master`": import, then the Master Mold. Each is meant to be run in a process of its own, so the peak memory is its own.`n  QString kind = QStringLiteral(`"project`");`n};"
  $t
}
Edit "$root\ProjectBench.cpp" { param($t)
  $t = Rep $t "  void run() {`n    app.setAutosaveIntervalMs" @'
  /// Times a mold at one quality (what the Generate mold button does) or the Master Mold, until it ends; records time, outcome and memory.
  void timeJob(const QString& name, const std::function<void()>& start, const std::function<bool()>& running, const std::function<QString()>& outcome) {
    QElapsedTimer t;
    t.start();
    start();
    waitFor([&] { return !running(); }, 30 * 60 * 1000);
    QJsonObject r;
    r["ms"] = static_cast<double>(t.nsecsElapsed()) / 1e6;
    r["finished"] = !running();
    r["outcome"] = outcome();
    r["memory"] = processMemory();
    result[name] = r;
  }

  void runPart() {
    app.setAutosaveIntervalMs(24 * 60 * 60 * 1000);
    app.importStlFile(options.importPath);
    if (!waitFor([&] { return app.modelPhase() == QLatin1String("ready") || app.modelPhase() == QLatin1String("error"); }, 10 * 60 * 1000) || app.modelPhase() != QLatin1String("ready"))
      return finish(false, QStringLiteral("the import failed or timed out: %1").arg(app.modelMessage()));
    result["triangles"] = static_cast<double>(app.model()->sourceSoup->triangleCount());
    result["sizeMm"] = QJsonArray{app.model()->boundsSize.x, app.model()->boundsSize.y, app.model()->boundsSize.z};
    result["memoryAfterImport"] = processMemory();
    if (options.kind == QLatin1String("master")) {
      timeJob(QStringLiteral("master"), [&] { app.generateMasterMold(); }, [&] { return app.masterMold().value("generating").toBool(); },
              [&] { return app.masterMold().value("uiKind").toString() + QLatin1Char(' ') + app.masterMold().value("banner").toString(); });
    } else {
      for (const QString quality : {QStringLiteral("high"), QStringLiteral("standard")}) {
        app.setCavityQuality(quality);
        timeJob(quality, [&] { app.generateMold(); }, [&] { return app.moldPhase() == QLatin1String("generating"); },
                [&] { return app.moldPhase() + QLatin1Char(' ') + app.moldError() + QLatin1Char(' ') + QString::number(app.moldSummary().value("bodyCount").toInt()) + QStringLiteral(" bodies"); });
        if (app.moldPhase() == QLatin1String("generating")) break;   // never finished: the second run would overlap it
      }
    }
    finish(true, QStringLiteral("done"));
  }

  void run() {
    if (options.kind != QLatin1String("project")) return runPart();
    app.setAutosaveIntervalMs
'@
  $t = Rep $t "#include <QJsonObject>" "#include <QJsonArray>`n#include <QJsonObject>"
  $t
}
Edit "$root\main.cpp" { param($t)
  $t = Rep $t '  parser.addOption({"viewport-bench",' "  parser.addOption({`"bench-kind`", `"With --project-bench: project (the default), mold or master.`", `"kind`"});`n  parser.addOption({`"viewport-bench`","
  Rep $t '    options.label = parser.value("bench-label");
    projectBench' "    options.label = parser.value(`"bench-label`");`n    if (parser.isSet(`"bench-kind`")) options.kind = parser.value(`"bench-kind`");`n    projectBench"
}
'ok'
