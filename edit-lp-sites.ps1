$root = 'D:\CraftNative\worktrees\native-desktop-migration\native'
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
function Edit($path, [scriptblock]$apply) {
  $raw = [IO.File]::ReadAllText($path); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
  $t = & $apply $t
  if ($crlf) { $t = $t.Replace("`n", "`r`n") }
  [IO.File]::WriteAllText($path, $t)
}

# ---- library: the new files
Edit "$root\CMakeLists.txt" { param($t)
  Rep $t "add_library(craft_io STATIC`n  io/stl/Stl.cpp" "add_library(craft_io STATIC`n  io/path/ExtendedPath.cpp`n  io/path/ExtendedPath.h`n  io/stl/Stl.cpp"
}

# ---- STL
Edit "$root\io\stl\Stl.cpp" { param($t)
  $t = Rep $t '#include "contracts/Operation.h"' "#include `"contracts/Operation.h`"`n#include `"path/ExtendedPath.h`""
  $t = Rep $t "  std::error_code error;`n  const std::uintmax_t size = std::filesystem::file_size(path, error);" "  const std::filesystem::path ioPath = io::extendedLength(path);   // a path of MAX_PATH or more needs the extended form (io/path/ExtendedPath.h)`n  std::error_code error;`n  const std::uintmax_t size = std::filesystem::file_size(ioPath, error);"
  $t = Rep $t "  std::ifstream stream(path, std::ios::binary);`n  std::vector<std::uint8_t> bytes(" "  std::ifstream stream(ioPath, std::ios::binary);`n  std::vector<std::uint8_t> bytes("
  $t = Rep $t "  std::filesystem::path temporary = path;`n  temporary += `".craft-tmp`";" "  const std::filesystem::path target = io::extendedLength(path, 12);   // 12: the temporary suffix below`n  std::filesystem::path temporary = target;`n  temporary += `".craft-tmp`";"
  $t = Rep $t "  std::filesystem::rename(temporary, path, error);" "  std::filesystem::rename(temporary, target, error);"
  $t
}

# ---- 3MF
Edit "$root\io\threemf\ThreeMf.cpp" { param($t)
  $t = Rep $t '#include "contracts/Operation.h"' "#include `"contracts/Operation.h`"`n#include `"path/ExtendedPath.h`""
  $t = Rep $t "  std::filesystem::path partial = path;`n  partial += `".part`";" "  const std::filesystem::path target = io::extendedLength(path, 8);   // 8: the temporary suffix below (path over MAX_PATH: io/path/ExtendedPath.h)`n  std::filesystem::path partial = target;`n  partial += `".part`";"
  $t = Rep $t "  std::filesystem::rename(partial, path, ec);`n  if (ec) {`n    std::filesystem::remove(path, ec);" "  std::filesystem::rename(partial, target, ec);`n  if (ec) {`n    std::filesystem::remove(target, ec);"
  $t = Rep $t "    std::filesystem::rename(partial, path, ec2);" "    std::filesystem::rename(partial, target, ec2);"
  $t = Rep $t "Report validateFile(const std::filesystem::path& path) {`n  std::ifstream file(path, std::ios::binary);" "Report validateFile(const std::filesystem::path& path) {`n  std::ifstream file(io::extendedLength(path), std::ios::binary);"
  $t
}

# ---- Master tooling export: build every path from the extended parent, hand back the ordinary form
Edit "$root\io\tooling\MasterToolingExport.cpp" { param($t)
  $t = Rep $t '#include "stl/Stl.h"' "#include `"path/ExtendedPath.h`"`n#include `"stl/Stl.h`""
  $t = Rep $t "MasterExportResult writeMasterToolingExport(const MasterExportPlan& plan, const fs::path& parentFolder, const MasterExportOptions& options," "MasterExportResult writeMasterToolingExport(const MasterExportPlan& plan, const fs::path& requestedParent, const MasterExportOptions& options,"
  $t = Rep $t "  std::error_code ec;`n  fs::create_directories(parentFolder, ec);" "  // Everything below is built from `parentFolder`, in the extended-length form when the folder, the export folder and the file names it adds can`n  // pass MAX_PATH (a deep OneDrive folder): 230 covers the folder name and the longest file name. The result and the messages use the ordinary`n  // form (`requestedParent`, `displayPath`).`n  const fs::path parentFolder = io::extendedLength(requestedParent, 230);`n  std::error_code ec;`n  fs::create_directories(parentFolder, ec);"
  $t = Rep $t "writeFailed(`"The export folder '`" + parentFolder.string() + `"' could not be created.`");" "writeFailed(`"The export folder '`" + requestedParent.string() + `"' could not be created.`");"
  $t = Rep $t "writeFailed(`"Too many earlier exports exist in '`" + parentFolder.string() + `"'.`");" "writeFailed(`"Too many earlier exports exist in '`" + requestedParent.string() + `"'.`");"
  $t = Rep $t "writeFailed(`"The export folder could not be created in '`" + parentFolder.string() + `"'.`");" "writeFailed(`"The export folder could not be created in '`" + requestedParent.string() + `"'.`");"
  $t = Rep $t "writeFailed(`"The finished export could not be moved into place as '`" + finalFolder.string() + `"' (`"" "writeFailed(`"The finished export could not be moved into place as '`" + io::displayPath(finalFolder).string() + `"' (`""
  $t = Rep $t "  result.folder = finalFolder;`n  result.manifest = finalFolder / `"manifest.json`";`n  for (const WrittenFile& w : written) result.files.push_back(finalFolder / pathFromUtf8(w.planned->fileName));`n  if (threeMf) result.threeMf = finalFolder / pathFromUtf8(threeMf->fileName);" "  const fs::path shownFolder = io::displayPath(finalFolder);   // what the user recognises: no \\?\ prefix in the panel, the log or the manifest`n  result.folder = shownFolder;`n  result.manifest = shownFolder / `"manifest.json`";`n  for (const WrittenFile& w : written) result.files.push_back(shownFolder / pathFromUtf8(w.planned->fileName));`n  if (threeMf) result.threeMf = shownFolder / pathFromUtf8(threeMf->fileName);"
  $t
}

# ---- the app's own cleanup of a 3MF it could not verify
Edit "$root\app\AppController.cpp" { param($t)
  $t = Rep $t "      std::filesystem::remove(path, ec);  // never leave a file we could not verify" "      std::filesystem::remove(io::extendedLength(path), ec);  // never leave a file we could not verify"
  $t = Rep $t '#include "threemf/ThreeMf.h"' "#include `"path/ExtendedPath.h`"`n#include `"threemf/ThreeMf.h`""
  $t
}
"sites ok"
