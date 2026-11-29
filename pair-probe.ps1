function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
$p = 'D:\CraftNative\worktrees\native-desktop-migration\native\tests\probe_selfx.cpp'
$raw = [IO.File]::ReadAllText($p); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
$i = $t.IndexOf("`n// ``probe_selfx --pair``"); $t = $t.Substring(0, $i + 1)
$t = Rep $t "  if (argc < 2) return 2;`n" @'
  if (argc < 2) return 2;
  if (std::string(argv[1]) == "--pair") {
    // The two coplanar wall triangles of a split quad: upper-left half and lower-right half, in the plane y = 0, `h` apart in height.
    for (double w : {0.001, 0.01, 0.05, 0.1, 0.39, 1.0, 4.0, 20.0}) {
      for (double h : {7.5, 1.0}) {
        const IntersectTriangle A{{0, 0, h}, {w, 0, 2 * h}, {0, 0, 2 * h}};
        const IntersectTriangle B{{0, 0, 0}, {w, 0, 0}, {w, 0, h}};
        std::printf("width %-6g height %-4g -> %s\n", w, h, trianglesIntersect(A, B) ? "INTERSECT" : "apart");
      }
    }
    return 0;
  }

'@
$t = Rep $t '#include <numeric>' "#include <numeric>`n#include <string>"
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($p, $t)
