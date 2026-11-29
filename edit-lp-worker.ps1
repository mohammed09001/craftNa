$root = 'D:\CraftNative\worktrees\native-desktop-migration\native\app'
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
function Edit($path, [scriptblock]$apply) {
  $raw = [IO.File]::ReadAllText($path); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
  $t = & $apply $t
  if ($crlf) { $t = $t.Replace("`n", "`r`n") }
  [IO.File]::WriteAllText($path, $t)
}
Edit "$root\AppPaths.h" { param($t)
  Rep $t "  static QString logFilePath();" "  static QString logFilePath();`n  /// A file path as the Python worker must be given it: the extended-length form (`"\\?\C:\...`") when the path is MAX_PATH or more, which the worker's`n  /// open() needs while Windows' long-path setting is off (io/path/ExtendedPath.h); otherwise the path unchanged.`n  static QString pathForWorker(const QString& path);"
}
Edit "$root\AppPaths.cpp" { param($t)
  $t = Rep $t "QString AppPaths::logFilePath() {" "QString AppPaths::pathForWorker(const QString& path) {`n  const std::filesystem::path extended = craft::io::extendedLength(std::filesystem::path(path.toStdWString()));`n  return extended.native() == path.toStdWString() ? path : QString::fromStdWString(extended.native());`n}`n`nQString AppPaths::logFilePath() {"
  $t = Rep $t "#include <QStandardPaths>" "#include <QStandardPaths>`n`n#include <filesystem>`n`n#include `"path/ExtendedPath.h`""
  $t
}
Edit "$root\AppController.cpp" { param($t)
  Rep $t '      {{"sourcePath", model_->sourcePath},' '      {{"sourcePath", AppPaths::pathForWorker(model_->sourcePath)},'
}
Edit "$root\AppControllerReports.cpp" { param($t)
  Rep $t '{{"sourcePath", model_->sourcePath},' '{{"sourcePath", AppPaths::pathForWorker(model_->sourcePath)},'
}
"worker ok"
