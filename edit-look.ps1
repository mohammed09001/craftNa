$root = 'D:\CraftNative\worktrees\native-desktop-migration\native'
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
function Edit($path, [scriptblock]$apply) {
  $raw = [IO.File]::ReadAllText($path); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
  $t = & $apply $t
  if ($crlf) { $t = $t.Replace("`n", "`r`n") }
  [IO.File]::WriteAllText($path, $t)
}

# ---- generator: every role's material and the glass material, from the real createCadMaterial
Edit "$root\tests\reference\craftLookReference.test.ts" { param($t)
  $t = Rep $t "it(`"records the viewport look of the reference`", () => {" @'
type Probe = { color: { getHex(): number }; roughness: number; metalness: number; side: number; opacity: number; transparent: boolean; depthWrite: boolean; transmission?: number; thickness?: number; ior?: number };
const probe = (role: Parameters<typeof createCadMaterial>[0], mode: Parameters<typeof createCadMaterial>[1]) => {
  const m = createCadMaterial(role, mode, CAD_DARK_THEME) as unknown as Probe;
  return {
    colorHex: m.color.getHex(), roughness: m.roughness, metalness: m.metalness, doubleSided: m.side === 2,
    opacity: m.opacity, transparent: m.transparent, depthWrite: m.depthWrite,
    transmission: m.transmission ?? null, thickness: m.thickness ?? null, ior: m.ior ?? null,
  };
};

it("records the viewport look of the reference", () => {
'@
  $t = Rep $t "      outerMoldDark: { colorHex: outerMold.color.getHex(), roughness: outerMold.roughness, metalness: outerMold.metalness, doubleSided: outerMold.side === 2 },`n    }," @'
      outerMoldDark: { colorHex: outerMold.color.getHex(), roughness: outerMold.roughness, metalness: outerMold.metalness, doubleSided: outerMold.side === 2 },
      // The material of every geometry role (a mold body is drawn with one material per face run: moldBodyMesh3d.ts), and the glass
      // appearance, which is the same material for every role (cadMaterialFactory.ts).
      roles: Object.fromEntries((["outer-mold", "cavity-surface", "registration-key", "sprue-funnel", "imported-part"] as const).map((role) => [role, probe(role, "solid")])),
      glass: probe("outer-mold", "glass"),
      glassIsTheSameForEveryRole: (["cavity-surface", "registration-key", "sprue-funnel"] as const).every((role) => JSON.stringify(probe(role, "glass")) === JSON.stringify(probe("outer-mold", "glass"))),
    },
'@
  $t
}

# ---- native look data
Edit "$root\core\view\ViewportLook.h" { param($t)
  $t = Rep $t "struct ViewportLook {`n  std::uint32_t backgroundRgb;" @'
/// One geometry role's surface (MeshStandardMaterial): the outer mold's is ViewportLook::moldRgb / roughness / metalness.
struct LookRole {
  std::uint32_t rgb;
  double roughness;
  double metalness;
};

/// The glass mold appearance (cadMaterialFactory.ts, mode "glass"): one MeshPhysicalMaterial for every role, in the outer mold's colour.
struct LookGlass {
  double opacity;
  double roughness;
  double metalness;
  double transmission;
  double thickness;
  double ior;
};

struct ViewportLook {
  std::uint32_t backgroundRgb;
'@
  $t = Rep $t "  std::uint32_t moldRgb;`n  double roughness;`n  double metalness;`n" "  std::uint32_t moldRgb;`n  double roughness;`n  double metalness;`n`n  // The faces of a mold body are coloured by what they are (a face run's role, moldBodyMesh3d.ts): the cavity's inner surface, a`n  // registration key, a sprue funnel. Everything else is the outer mold.`n  LookRole cavitySurface, registrationKey, sprueFunnel;`n  LookGlass glass;`n"
  $t
}
Edit "$root\core\view\ViewportLook.cpp" { param($t)
  Rep $t "  // featureEdgeOverlay.ts`n" @'
  // CAD_DARK_THEME cavitySurface / registrationKey / sprueFunnel colours with their roughness and metalness (look-reference.json,
  // materials.roles), and the glass appearance (materials.glass).
  look.cavitySurface = {0x9b3934, 0.32, 0.08};
  look.registrationKey = {0xd4a338, 0.35, 0.06};
  look.sprueFunnel = {0xdfad3c, 0.32, 0.08};
  look.glass = {0.3, 0.18, 0.02, 0.68, 0.8, 1.45};

  // featureEdgeOverlay.ts
'@
}

# ---- test
Edit "$root\tests\tst_viewport_look.cpp" { param($t)
  Rep $t "  void gridAndEdgeStyle() {" @'
  void everyRoleAndTheGlassAppearanceMatchTheReferencesMaterials() {
    const QJsonObject materials = fixture().value("materials").toObject();
    const QJsonObject roles = materials.value("roles").toObject();
    const ViewportLook look = referenceLook(true);
    const auto check = [&](const char* role, std::uint32_t rgb, double roughness, double metalness) {
      const QJsonObject m = roles.value(QLatin1String(role)).toObject();
      QVERIFY2(!m.isEmpty(), role);
      QCOMPARE(static_cast<int>(rgb), m.value("colorHex").toInt());
      QCOMPARE(roughness, m.value("roughness").toDouble());
      QCOMPARE(metalness, m.value("metalness").toDouble());
      QVERIFY(m.value("doubleSided").toBool());
      QVERIFY(!m.value("transparent").toBool());
      QCOMPARE(m.value("opacity").toDouble(), 1.0);
    };
    check("outer-mold", look.moldRgb, look.roughness, look.metalness);
    check("cavity-surface", look.cavitySurface.rgb, look.cavitySurface.roughness, look.cavitySurface.metalness);
    check("registration-key", look.registrationKey.rgb, look.registrationKey.roughness, look.registrationKey.metalness);
    check("sprue-funnel", look.sprueFunnel.rgb, look.sprueFunnel.roughness, look.sprueFunnel.metalness);

    // Glass: the outer mold's colour, translucent, for every role.
    const QJsonObject glass = materials.value("glass").toObject();
    QCOMPARE(static_cast<int>(look.moldRgb), glass.value("colorHex").toInt());
    QCOMPARE(look.glass.opacity, glass.value("opacity").toDouble());
    QCOMPARE(look.glass.roughness, glass.value("roughness").toDouble());
    QCOMPARE(look.glass.metalness, glass.value("metalness").toDouble());
    QCOMPARE(look.glass.transmission, glass.value("transmission").toDouble());
    QCOMPARE(look.glass.thickness, glass.value("thickness").toDouble());
    QCOMPARE(look.glass.ior, glass.value("ior").toDouble());
    QVERIFY(glass.value("transparent").toBool());
    QVERIFY(!glass.value("depthWrite").toBool());
    QVERIFY(materials.value("glassIsTheSameForEveryRole").toBool());
  }

  void gridAndEdgeStyle() {
'@
}
"look ok"
