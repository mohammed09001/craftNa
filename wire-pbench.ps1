function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
function Edit($path, [scriptblock]$apply) {
  $raw = [IO.File]::ReadAllText($path); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
  $t = & $apply $t
  if ($crlf) { $t = $t.Replace("`n", "`r`n") }
  [IO.File]::WriteAllText($path, $t)
}
$root = 'D:\CraftNative\worktrees\native-desktop-migration\native\app'
Edit "$root\CMakeLists.txt" { param($t) Rep $t "target_sources(craft PRIVATE ViewportBench.cpp ViewportBench.h UiTour.cpp UiTour.h CrashDrill.cpp CrashDrill.h)" "target_sources(craft PRIVATE ViewportBench.cpp ViewportBench.h ProjectBench.cpp ProjectBench.h UiTour.cpp UiTour.h CrashDrill.cpp CrashDrill.h)" }
Edit "$root\main.cpp" { param($t)
  $t = Rep $t '#include "ViewportBench.h"' "#include `"ProjectBench.h`"`n#include `"ViewportBench.h`""
  $t = Rep $t '  parser.addOption({"viewport-bench",' "  parser.addOption({`"project-bench`", `"Time a large project's save, autosave and open and write the result here (development builds).`", `"path`"});`n  parser.addOption({`"viewport-bench`","
  $t = Rep $t "  std::unique_ptr<craft::app::ViewportBench> bench;" "  std::unique_ptr<craft::app::ViewportBench> bench;`n  std::unique_ptr<craft::app::ProjectBench> projectBench;"
  $t = Rep $t '  if (parser.isSet("viewport-bench")) {' @'
  if (parser.isSet("project-bench")) {
    craft::app::ProjectBenchOptions options;
    options.importPath = parser.value("import");
    options.outputJson = parser.value("project-bench");
    options.workDirectory = parser.value("bench-dir");
    options.label = parser.value("bench-label");
    projectBench = std::make_unique<craft::app::ProjectBench>(controller, window, options);
    QTimer::singleShot(0, projectBench.get(), [&projectBench] { projectBench->start(); });
  } else if (parser.isSet("viewport-bench")) {
'@
  $t
}
"wired"
