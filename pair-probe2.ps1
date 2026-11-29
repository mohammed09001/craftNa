function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
$p = 'D:\CraftNative\worktrees\native-desktop-migration\native\tests\probe_selfx.cpp'
$raw = [IO.File]::ReadAllText($p); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
$t = Rep $t "    return 0;`n  }`n" @'
    {
      // The first pair the preflight flagged in gear_s.stl, exactly, then the same pair turned about the z axis.
      const double x1 = -29.87415, y1 = -2.74505, x2 = -29.83566, y2 = -3.13585;
      const IntersectTriangle A{{x1, y1, 7.5}, {x2, y2, 15}, {x1, y1, 15}};
      const IntersectTriangle B{{x1, y1, 0}, {x2, y2, 0}, {x2, y2, 7.5}};
      std::printf("as flagged: %s\n", trianglesIntersect(A, B) ? "INTERSECT" : "apart");
      for (int deg = 0; deg < 360; deg += 30) {
        const double c = std::cos(deg * 3.14159265358979 / 180), s = std::sin(deg * 3.14159265358979 / 180);
        const auto turn = [&](TriVec v) { return TriVec{v.x * c - v.y * s, v.x * s + v.y * c, v.z}; };
        const IntersectTriangle A2{turn(A.a), turn(A.b), turn(A.c)}, B2{turn(B.a), turn(B.b), turn(B.c)};
        std::printf("turned %3d deg: %s\n", deg, trianglesIntersect(A2, B2) ? "INTERSECT" : "apart");
      }
    }
    return 0;
  }

'@
$t = Rep $t '#include <cstdio>' "#include <cmath>`n#include <cstdio>"
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($p, $t)
