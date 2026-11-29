$p = 'D:\CraftNative\worktrees\native-desktop-migration\native\tests\tst_long_paths.cpp'
$t = [IO.File]::ReadAllText($p)
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
# a CodedError from the code under test becomes a failure of that slot only (an uncaught one ends the whole QtTest run)
$t = Rep $t "namespace {`n`nnamespace fs = std::filesystem;" "namespace {`n`n// A CodedError from the code under test fails that slot only; an uncaught one would end the whole QtTest run.`n#define NO_CODED_ERROR(...) \`n  try { __VA_ARGS__ } catch (const CodedError& e) { QFAIL(qPrintable(QStringLiteral(`"%1: %2`").arg(QString::fromStdString(e.code()), QString::fromUtf8(e.what())))); }`n`nnamespace fs = std::filesystem;"
$t = Rep $t "    stl::writeBinary(file, cube, `"long path`");`n    const stl::ReadResult back = stl::readFile(file);`n    QCOMPARE(back.facetCount, std::size_t{12});" "    NO_CODED_ERROR(stl::writeBinary(file, cube, `"long path`"); const stl::ReadResult back = stl::readFile(file); QCOMPARE(back.facetCount, std::size_t{12});)"
$t = Rep $t "    threemf::write(file, {{`"Body`", &cube}}, `"long path`");`n    const threemf::Report report = threemf::validateFile(file);" "    NO_CODED_ERROR(threemf::write(file, {{`"Body`", &cube}}, `"long path`");)`n    const threemf::Report report = threemf::validateFile(file);"
$t = Rep $t "    const MasterExportResult result = writeMasterToolingExport(plan, asPath(deep), options);`n    QVERIFY(result.files.size() == 1);" "    std::optional<MasterExportResult> written;`n    NO_CODED_ERROR(written = writeMasterToolingExport(plan, asPath(deep), options);)`n    QVERIFY(written.has_value());`n    const MasterExportResult& result = *written;`n    QVERIFY(result.files.size() == 1);"
[IO.File]::WriteAllText($p, $t)
"ok"
