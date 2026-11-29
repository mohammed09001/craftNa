$root = 'D:\CraftNative\worktrees\native-desktop-migration\native'
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
function Edit($path, [scriptblock]$apply) {
  $raw = [IO.File]::ReadAllText($path); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
  $t = & $apply $t
  if ($crlf) { $t = $t.Replace("`n", "`r`n") }
  [IO.File]::WriteAllText($path, $t)
}

# ---- core: the tint of a role relative to the outer mold's colour
Edit "$root\core\view\ViewportLook.h" { param($t)
  $t = Rep $t "/// The reference look for a theme. Only the background and the grid depend on it.`nViewportLook referenceLook(bool dark);" @'
/// The reference look for a theme. Only the background and the grid depend on it.
ViewportLook referenceLook(bool dark);

/// The linear-light factor that turns the outer mold's colour into `roleRgb` when it multiplies the material's base colour (Qt converts a
/// colour property from sRGB to linear, then multiplies a vertex colour into it): linear(role) / linear(outer) per channel. It can
/// exceed 1 (a yellow key on a red body), which a float vertex colour carries.
std::array<float, 3> roleTint(std::uint32_t roleRgb, std::uint32_t outerRgb);
'@
  $t = Rep $t "#include <cstdint>" "#include <array>`n#include <cstdint>"
  $t
}
Edit "$root\core\view\ViewportLook.cpp" { param($t)
  $t = Rep $t "ViewportLook referenceLook(bool dark) {" @'
namespace {
double srgbToLinear(double c) { return c <= 0.04045 ? c / 12.92 : std::pow((c + 0.055) / 1.055, 2.4); }
}  // namespace

std::array<float, 3> roleTint(std::uint32_t roleRgb, std::uint32_t outerRgb) {
  std::array<float, 3> tint{};
  for (int channel = 0; channel < 3; ++channel) {
    const int shift = 16 - 8 * channel;
    const double role = srgbToLinear(((roleRgb >> shift) & 0xffu) / 255.0);
    const double outer = srgbToLinear(((outerRgb >> shift) & 0xffu) / 255.0);
    tint[static_cast<std::size_t>(channel)] = outer > 0 ? static_cast<float>(role / outer) : 1.0f;
  }
  return tint;
}

ViewportLook referenceLook(bool dark) {
'@
  $t = Rep $t '#include "view/ViewportLook.h"' "#include `"view/ViewportLook.h`"`n`n#include <cmath>"
  $t
}

# ---- adapter
Edit "$root\viewport\MeshGeometryAdapter.h" { param($t)
  $t = Rep $t "  static constexpr int kStride = 24;`n  static constexpr int kPositionOffset = 0;`n  static constexpr int kNormalOffset = 12;`n};" @'
  static constexpr int kStride = 24;
  static constexpr int kPositionOffset = 0;
  static constexpr int kNormalOffset = 12;

  /// With role colours the vertex is 40 bytes: position, normal, then an RGBA float colour (the face's role tint).
  bool hasColor = false;
  static constexpr int kColoredStride = 40;
  static constexpr int kColorOffset = 24;
  int stride() const { return hasColor ? kColoredStride : kStride; }
};
'@
  $t = Rep $t "TriangleBuffers buildTriangleBuffers(const MeshPayload& mesh);" @'
TriangleBuffers buildTriangleBuffers(const MeshPayload& mesh);

/// Linear-light tint per face role, indexed by FaceRole (outer mold, cavity surface, registration key, sprue funnel).
using RoleTints = std::array<std::array<float, 3>, 4>;

/// True when some triangle of the mesh belongs to a face run that is not the outer mold: only such a body needs role colours.
bool hasRoleRuns(const MeshPayload& mesh);

/// The same triangles with a colour per vertex: the tint of the role of the face run the triangle is in (the outer mold's where no run
/// covers it). The reference draws each face run with its own material (moldBodyMesh3d.ts); a vertex colour multiplying one material is
/// how it is done here.
TriangleBuffers buildRoleTriangleBuffers(const MeshPayload& mesh, const RoleTints& tints);
'@
  $t
}
Edit "$root\viewport\MeshGeometryAdapter.cpp" { param($t)
  Rep $t "LineBuffers buildFeatureEdgeBuffers(const TriangleSoup& soup, double angleDegrees) {" @'
bool hasRoleRuns(const MeshPayload& mesh) {
  for (const MeshFaceRun& run : mesh.faceRuns)
    if (run.triangleCount > 0 && run.role != FaceRole::OuterMold) return true;
  return false;
}

TriangleBuffers buildRoleTriangleBuffers(const MeshPayload& mesh, const RoleTints& tints) {
  const TriangleBuffers base = buildTriangleBuffers(mesh);
  const std::size_t triangles = mesh.triangleCount();
  std::vector<std::uint8_t> role(triangles, static_cast<std::uint8_t>(FaceRole::OuterMold));
  for (const MeshFaceRun& run : mesh.faceRuns) {
    const std::size_t end = std::min<std::size_t>(triangles, static_cast<std::size_t>(run.startTriangle) + run.triangleCount);
    for (std::size_t t = run.startTriangle; t < end; ++t) role[t] = static_cast<std::uint8_t>(run.role);
  }
  TriangleBuffers out;
  out.hasColor = true;
  out.vertexCount = base.vertexCount;
  out.boundsMin = base.boundsMin;
  out.boundsMax = base.boundsMax;
  out.vertexData.resize(static_cast<qsizetype>(base.vertexCount) * TriangleBuffers::kColoredStride);
  const char* from = base.vertexData.constData();
  char* to = out.vertexData.data();
  for (int v = 0; v < base.vertexCount; ++v) {
    std::memcpy(to + static_cast<std::size_t>(v) * TriangleBuffers::kColoredStride, from + static_cast<std::size_t>(v) * TriangleBuffers::kStride, TriangleBuffers::kStride);
    const std::array<float, 3>& tint = tints[role[static_cast<std::size_t>(v) / 3]];
    const float colour[4] = {tint[0], tint[1], tint[2], 1.0f};
    std::memcpy(to + static_cast<std::size_t>(v) * TriangleBuffers::kColoredStride + TriangleBuffers::kColorOffset, colour, sizeof colour);
  }
  return out;
}

LineBuffers buildFeatureEdgeBuffers(const TriangleSoup& soup, double angleDegrees) {
'@
}

# ---- geometry node
Edit "$root\viewport\SceneGeometry.cpp" { param($t)
  $t = Rep $t "    setStride(TriangleBuffers::kStride);" "    setStride(buffers.stride());"
  $t = Rep $t "                 QQuick3DGeometry::Attribute::F32Type);`n    setBounds(buffers.boundsMin, buffers.boundsMax);`n  }`n  update();`n}`n`nvoid MeshGeometry::clearBuffers() {" "                 QQuick3DGeometry::Attribute::F32Type);`n    if (buffers.hasColor)`n      addAttribute(QQuick3DGeometry::Attribute::ColorSemantic, TriangleBuffers::kColorOffset, QQuick3DGeometry::Attribute::F32Type);`n    setBounds(buffers.boundsMin, buffers.boundsMax);`n  }`n  update();`n}`n`nvoid MeshGeometry::clearBuffers() {"
  $t
}

# ---- scene model: a body with role runs gets role colours
Edit "$root\app\SceneModel.h" { param($t)
  $t = Rep $t "  bool gizmoHidden = false;  // hidden while a sprue ring is hovered, so the ring behind the body shows" "  bool gizmoHidden = false;  // hidden while a sprue ring is hovered, so the ring behind the body shows`n  bool roleColors = false;   // the mesh has face runs of other roles than the outer mold: its vertices carry the role's colour (D-112)"
  $t = Rep $t "    GhostRole,`n  };" "    GhostRole,`n    RoleColorsRole,`n  };"
  $t
}
Edit "$root\app\SceneModel.cpp" { param($t)
  $t = Rep $t "    case GhostRole: return item.ghost;" "    case GhostRole: return item.ghost;`n    case RoleColorsRole: return item.roleColors;"
  $t = Rep $t "          {GhostRole, `"itemGhost`"}" "          {GhostRole, `"itemGhost`"},`n          {RoleColorsRole, `"itemRoleColors`"}"
  $t = Rep $t "    item.geometry->setBuffers(viewport::buildTriangleBuffers(*body.mesh));`n    item.edges = new viewport::LineGeometry;" @'
    if (viewport::hasRoleRuns(*body.mesh)) {
      // The faces of a cavity, a registration key or a sprue funnel are drawn in their own colours (moldBodyMesh3d.ts).
      const ViewportLook look = referenceLook(true);
      const viewport::RoleTints tints{{{1.0f, 1.0f, 1.0f},
                                       roleTint(look.cavitySurface.rgb, look.moldRgb),
                                       roleTint(look.registrationKey.rgb, look.moldRgb),
                                       roleTint(look.sprueFunnel.rgb, look.moldRgb)}};
      item.geometry->setBuffers(viewport::buildRoleTriangleBuffers(*body.mesh, tints));
      item.roleColors = true;
    } else {
      item.geometry->setBuffers(viewport::buildTriangleBuffers(*body.mesh));
    }
    item.edges = new viewport::LineGeometry;
'@
  $t
}
"roles ok"
