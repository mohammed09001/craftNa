$root = 'D:\CraftNative\worktrees\native-desktop-migration\native\app'
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
$p = "$root\VariantListModel.cpp"
$t = [IO.File]::ReadAllText($p)
$old = @'
  std::vector<QString> keys;
  QSet<QString> unique;
  bool uniqueKeys = true;
  for (std::size_t i = 0; i < maps.size(); ++i) {
    keys.push_back(keyOf(maps[i], static_cast<int>(i)));
    uniqueKeys = unique.insert(keys.back()).isEmpty() ? false : uniqueKeys;
  }
  if (unique.size() != static_cast<int>(keys.size())) uniqueKeys = false;
  bool oldUnique = true;
  {
    QSet<QString> seen;
    for (const Row& row : rows_) oldUnique = oldUnique && !seen.contains(row.key) && (seen.insert(row.key), true);
  }

  if (!uniqueKeys || !oldUnique) {
'@
$new = @'
  std::vector<QString> keys;
  QSet<QString> unique;
  bool uniqueKeys = true;
  for (std::size_t i = 0; i < maps.size(); ++i) {
    keys.push_back(keyOf(maps[i], static_cast<int>(i)));
    if (unique.contains(keys.back())) uniqueKeys = false;
    unique.insert(keys.back());
  }

  if (!uniqueKeys || !rowsUnique_) {
'@
$t = Rep $t $old $new
$t = Rep $t "  rows_.clear();`n  for (std::size_t i = 0; i < maps.size(); ++i) rows_.push_back(makeRow(maps[i], static_cast<int>(i)));`n  endResetModel();" "  rows_.clear();`n  QSet<QString> seen;`n  rowsUnique_ = true;`n  for (std::size_t i = 0; i < maps.size(); ++i) {`n    rows_.push_back(makeRow(maps[i], static_cast<int>(i)));`n    if (seen.contains(rows_.back().key)) rowsUnique_ = false;`n    seen.insert(rows_.back().key);`n  }`n  endResetModel();"
[IO.File]::WriteAllText($p, $t)
$h = "$root\VariantListModel.h"
$u = [IO.File]::ReadAllText($h)
$u = Rep $u "  std::vector<Row> rows_;`n};" "  std::vector<Row> rows_;`n  bool rowsUnique_ = true;   // false after a rebuild from a list whose keys were not unique: the next change rebuilds too`n};"
[IO.File]::WriteAllText($h, $u)
"fixed"
