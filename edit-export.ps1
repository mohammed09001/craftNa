$root = 'D:\CraftNative\worktrees\native-desktop-migration\native\io\tooling'
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }

$h = [IO.File]::ReadAllText("$root\MasterToolingExport.h")
$h = Rep $h "//       manifest.json                      what each file is," "//       <model>_master_tooling.3mf         optional (MasterExportOptions::write3mf): every piece as one named object of one 3MF package, the same`n//                                          millimetre Z-up world frame as the STLs (see io/threemf)`n//       manifest.json                      what each file is,"
$h = Rep $h "  bool unportedPathsReached = false;  // the engine" "  bool write3mf = false;       // also write one 3MF holding every exported piece as a named object (verified by reading it back)`n  bool unportedPathsReached = false;  // the engine"
$h = Rep $h "  std::filesystem::path manifest;`n" "  std::filesystem::path manifest;`n  std::filesystem::path threeMf;             // the 3MF package in the final folder; empty unless MasterExportOptions::write3mf`n"
[IO.File]::WriteAllText("$root\MasterToolingExport.h", $h)

$c = [IO.File]::ReadAllText("$root\MasterToolingExport.cpp")
$c = Rep $c '#include "stl/Stl.h"' "#include `"stl/Stl.h`"`n#include `"threemf/ThreeMf.h`""
# manifest: a 3MF section
$c = Rep $c "QByteArray buildManifest(const MasterExportPlan& plan, const std::vector<WrittenFile>& written, const MasterExportOptions& options,`n                         const std::vector<std::string>& warnings) {" "struct WrittenThreeMf {`n  std::string fileName, sha256;`n  std::uintmax_t bytes = 0;`n  std::vector<std::string> objectNames;`n};`n`nQByteArray buildManifest(const MasterExportPlan& plan, const std::vector<WrittenFile>& written, const MasterExportOptions& options,`n                         const std::vector<std::string>& warnings, const WrittenThreeMf* threeMf) {"
$c = Rep $c "                         {`"excluded`", excluded},`n                         {`"warnings`", stringArray(warnings)}};`n  return QJsonDocument(root).toJson(QJsonDocument::Indented);" "                         {`"excluded`", excluded},`n                         {`"warnings`", stringArray(warnings)}};`n  QJsonObject withThreeMf = root;`n  if (threeMf) {`n    // Additive (formatVersion stays 1): readers that do not know the member ignore it.`n    withThreeMf.insert(`"threeMf`", QJsonObject{{`"file`", q(threeMf->fileName)},`n                                              {`"bytes`", static_cast<double>(threeMf->bytes)},`n                                              {`"sha256`", q(threeMf->sha256)},`n                                              {`"unit`", QStringLiteral(`"millimeter`")},`n                                              {`"objects`", stringArray(threeMf->objectNames)}});`n  }`n  return QJsonDocument(withThreeMf).toJson(QJsonDocument::Indented);"
# writer
$old = "  if (cancel.isCancelled()) throw CodedError(`"cancelled`", `"The export was cancelled.`");`n  const QByteArray manifest = buildManifest(plan, written, options, plan.warnings);"
$new = @'
  std::vector<std::string> warnings = plan.warnings;
  std::optional<WrittenThreeMf> threeMf;
  if (options.write3mf) {
    if (cancel.isCancelled()) throw CodedError("cancelled", "The export was cancelled.");
    std::vector<threemf::Object> objects;
    std::vector<std::string> names;
    for (const WrittenFile& w : written) names.push_back(w.planned->moldPartName + " / " + w.planned->pieceName);
    for (std::size_t i = 0; i < written.size(); ++i) objects.push_back({names[i], &written[i].planned->piece->mesh});
    const std::vector<std::uint8_t> bytes = threemf::encode(objects, plan.stem + " master tooling");
    const std::string fileName = plan.stem + "_master_tooling.3mf";
    const fs::path target = tempFolder / pathFromUtf8(fileName);
    writeBytes(target, reinterpret_cast<const char*>(bytes.data()), bytes.size());

    // Read it back and check it independently of the writer: the same bytes, a sound package, and one object per piece with the
    // piece's triangle count. A piece the engine itself flagged (not watertight / not manifold) is allowed to fail the closed-mesh
    // check; a piece it called clean that the independent check finds open is reported as a warning, never hidden.
    const std::vector<std::uint8_t> back = readBytes(target);
    if (back != bytes) writeFailed("Verification failed for '" + fileName + "': the file on disk differs from what was written.");
    const threemf::Report report = threemf::validate(back);
    if (report.objects.size() != written.size() || report.buildItems != written.size() || report.unit != "millimeter") {
      writeFailed("Verification failed for '" + fileName + "': " + (report.problem.empty() ? std::string("the package does not hold one object per piece in millimetres.") : report.problem));
    }
    for (std::size_t i = 0; i < written.size(); ++i) {
      const threemf::ObjectReport& o = report.objects[i];
      const MasterToolingPiece& piece = *written[i].planned->piece;
      if (o.name != names[i] || o.triangles != piece.mesh.triangleCount() || !o.indicesInRange || !o.noDegenerateTriangles) {
        writeFailed("Verification failed for '" + fileName + "': object '" + names[i] + "' does not match its piece (" + std::to_string(o.triangles) + " triangles, expected " +
                    std::to_string(piece.mesh.triangleCount()) + ").");
      }
      if (!o.closedTwoManifold && piece.watertight && piece.manifold) {
        warnings.push_back(names[i] + ": the 3MF check found the mesh not closed although the engine reported it clean.");
      }
    }
    totalBytes += bytes.size();
    threeMf = WrittenThreeMf{fileName, sha256Of(bytes.data(), bytes.size()), bytes.size(), names};
  }

  if (cancel.isCancelled()) throw CodedError("cancelled", "The export was cancelled.");
  const QByteArray manifest = buildManifest(plan, written, options, warnings, threeMf ? &*threeMf : nullptr);
'@
$c = Rep $c $old $new
$c = Rep $c "  result.warnings = plan.warnings;" "  if (threeMf) result.threeMf = finalFolder / pathFromUtf8(threeMf->fileName);`n  result.warnings = warnings;"
$c = Rep $c "#include <fstream>" "#include <fstream>`n#include <optional>"
[IO.File]::WriteAllText("$root\MasterToolingExport.cpp", $c)
