import fs from "node:fs";
const buf = fs.readFileSync(process.argv[2]);
const n = buf.readUInt32LE(80);
const T = [];
for (let t = 0; t < n; t++) { const o = 84 + t * 50 + 12; const v = []; for (let k = 0; k < 9; k++) v.push(buf.readFloatLE(o + k * 4)); T.push(v); }
const key = (v, i) => v[i * 3] + "," + v[i * 3 + 1] + "," + v[i * 3 + 2];
const keys = T.map((v) => [key(v, 0), key(v, 1), key(v, 2)]);
const sub = (a, b) => [a[0] - b[0], a[1] - b[1], a[2] - b[2]];
const cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
const dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
const P = (v, i) => [v[i * 3], v[i * 3 + 1], v[i * 3 + 2]];
// Separating axis test for two triangles (touching counts as separated only when the gap is >= 0; interpenetration is an intersection).
function intersect(a, b) {
  const A = [P(a, 0), P(a, 1), P(a, 2)], B = [P(b, 0), P(b, 1), P(b, 2)];
  const eA = [sub(A[1], A[0]), sub(A[2], A[1]), sub(A[0], A[2])], eB = [sub(B[1], B[0]), sub(B[2], B[1]), sub(B[0], B[2])];
  const axes = [cross(eA[0], eA[1]), cross(eB[0], eB[1])];
  for (const x of eA) for (const y of eB) axes.push(cross(x, y));
  const eps = 1e-7;
  for (const ax of axes) {
    const l = Math.hypot(...ax); if (l < 1e-12) continue;
    const u = ax.map((c) => c / l);
    const pa = A.map((p) => dot(p, u)), pb = B.map((p) => dot(p, u));
    if (Math.max(...pa) <= Math.min(...pb) + eps || Math.max(...pb) <= Math.min(...pa) + eps) return false;
  }
  return true;
}
const lo = T.map((v) => [Math.min(v[0], v[3], v[6]), Math.min(v[1], v[4], v[7]), Math.min(v[2], v[5], v[8])]);
const hi = T.map((v) => [Math.max(v[0], v[3], v[6]), Math.max(v[1], v[4], v[7]), Math.max(v[2], v[5], v[8])]);
const order = [...T.keys()].sort((a, b) => lo[a][0] - lo[b][0]);
let bad = 0; const examples = [];
for (let i = 0; i < order.length; i++) {
  const a = order[i];
  for (let j = i + 1; j < order.length && lo[order[j]][0] <= hi[a][0]; j++) {
    const b = order[j];
    if (lo[b][1] > hi[a][1] || lo[a][1] > hi[b][1] || lo[b][2] > hi[a][2] || lo[a][2] > hi[b][2]) continue;
    if (keys[a].some((k) => keys[b].includes(k))) continue;
    if (intersect(T[a], T[b])) { bad++; if (examples.length < 3) examples.push([a, b]); }
  }
}
console.log(process.argv[2].split(/[\/]/).pop(), n, "triangles; non-vertex-sharing intersecting pairs:", bad);
for (const [a, b] of examples) console.log(" ", a, JSON.stringify(T[a].map((x) => +x.toFixed(4))), "x", b, JSON.stringify(T[b].map((x) => +x.toFixed(4))));
