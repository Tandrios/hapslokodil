## Turns a silhouette into a soft shape, as if made of clay. Decals follow its surface.
extends RefCounted

var poly: PackedVector2Array
var h: float
var r: float
var open_y: Array
var base: float
static var grain: ImageTexture
static func make_grain() -> void:
	var n := FastNoiseLite.new(); n.frequency = 0.035; n.fractal_octaves = 4
	var rng := RandomNumberGenerator.new(); rng.seed = 4
	var im := Image.create(512, 512, true, Image.FORMAT_RGB8)
	for y in 512:
		for x in 512:
			var fx := minf(x, 512 - x); var fy := minf(y, 512 - y)
			var v := 0.955 + 0.075 * n.get_noise_2d(fx, fy * 2.0) + rng.randf_range(-0.022, 0.022)
			im.set_pixel(x, y, Color(v, v, v))
	im.generate_mipmaps(); grain = ImageTexture.create_from_image(im)
static func mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.albedo_color = c; m.albedo_texture = grain; m.roughness = 1.0
	return m
# points: [x, y] smooth or [x, y, 1] corner
static func curve(points: Array, steps: int = 8) -> PackedVector2Array:
	var out := PackedVector2Array(); var n := points.size()
	for i in n:
		var a: Array = points[i]; var b: Array = points[(i + 1) % n]; var p: Array = points[(i - 1 + n) % n]; var q: Array = points[(i + 2) % n]
		var A := Vector2(a[0], a[1]); var Bb := Vector2(b[0], b[1])
		var ta := (Bb - Vector2(p[0], p[1])) * 0.5; var tb := (Vector2(q[0], q[1]) - A) * 0.5
		if a.size() > 2 and b.size() > 2: out.append(A); continue
		if a.size() > 2: ta = Bb - A
		if b.size() > 2: tb = Bb - A
		for s in steps:
			var t := float(s) / steps; var t2 := t * t; var t3 := t2 * t
			out.append(A * (2 * t3 - 3 * t2 + 1) + ta * (t3 - 2 * t2 + t) + Bb * (-2 * t3 + 3 * t2) + tb * (t3 - t2))
	return out
static func oval(c: Vector2, rx: float, ry: float, rot: float = 0.0, n: int = 28) -> PackedVector2Array:
	var o := PackedVector2Array()
	for i in n: o.append(c + Vector2(cos(TAU * i / n) * rx, sin(TAU * i / n) * ry).rotated(rot))
	return o
static func rrect(c: Vector2, size: Vector2, rad: float) -> PackedVector2Array:
	var o := PackedVector2Array(); var hs := size / 2 - Vector2(rad, rad)
	for k in 4:
		var cc := c + Vector2(hs.x if k in [0, 3] else -hs.x, hs.y if k < 2 else -hs.y)
		for i in 7: o.append(cc + Vector2.from_angle(PI / 2 * (k + i / 6.0)) * rad)
	return o
static func dash(c: Vector2, length: float, width: float, rot: float) -> PackedVector2Array:
	return oval(c, length / 2, width / 2, rot, 12)
# thick line along points, tapering from w0 to w1
static func stroke(pts: Array, w0: float, w1: float) -> PackedVector2Array:
	var c := Curve2D.new()
	for i in pts.size():
		var p := Vector2(pts[i][0], pts[i][1])
		var a := Vector2(pts[maxi(i - 1, 0)][0], pts[maxi(i - 1, 0)][1]); var b := Vector2(pts[mini(i + 1, pts.size() - 1)][0], pts[mini(i + 1, pts.size() - 1)][1])
		c.add_point(p, (a - b) / 6, (b - a) / 6)
	var L := c.get_baked_length(); var l := PackedVector2Array(); var rr := PackedVector2Array(); var n := 18
	for i in n + 1:
		var t := float(i) / n; var p := c.sample_baked(L * t); var d := (c.sample_baked(minf(L, L * t + 0.01)) - c.sample_baked(maxf(0, L * t - 0.01))).normalized().orthogonal()
		var w := lerpf(w0, w1, t) / 2; l.append(p + d * w); rr.append(p - d * w)
	var e := c.sample_baked(L); var s := c.sample_baked(0.0)
	var de := (l[n] - e); for i in range(1, 6): l.append(e + de.rotated(PI * i / 6))
	rr.reverse(); l.append_array(rr)
	var ds := (rr[n] - s); for i in range(1, 6): l.append(s + ds.rotated(PI * i / 6))
	return l
func _init(p: PackedVector2Array, height: float, radius: float, base_z: float = 0.0, open: Array = []) -> void:
	poly = p; h = height; r = radius; base = base_z; open_y = open
	if Geometry2D.is_polygon_clockwise(poly): poly.reverse()
func near(p: Vector2) -> Array:
	var best := 1e9; var bp := p; var n := poly.size()
	for i in n:
		var a := poly[i]; var b := poly[(i + 1) % n]; var skip := false
		for oy in open_y:
			if absf(a.y - oy) < 1e-4 and absf(b.y - oy) < 1e-4: skip = true
		if skip: continue
		var c := Geometry2D.get_closest_point_to_segment(p, a, b); var d := c.distance_to(p)
		if d < best: best = d; bp = c
	return [best, bp]
func surf(p: Vector2) -> Array:
	var nb := near(p); var u := clampf(1.0 - nb[0] / r, 0.0, 0.985)
	var z := h * sqrt(1.0 - minf(1.0, pow(1.0 - minf(nb[0] / r, 1.0), 2)))
	var g := h * u / (r * sqrt(1.0 - u * u)); var dir: Vector2 = (p - nb[1]).normalized()
	return [base + z, Vector3(-dir.x * g, -dir.y * g, 1).normalized()]
func _mesh(outline: PackedVector2Array, step: float, lift: float) -> ArrayMesh:
	var pts := PackedVector2Array(); var n := outline.size()
	for i in n:
		var a := outline[i]; var b := outline[(i + 1) % n]; var k := maxi(1, ceili(a.distance_to(b) / minf(step, 0.09)))
		# Many points on one straight outer edge give a ragged edge.
		if lift == 0.0 and open_y.is_empty(): k = 1
		for s in k: pts.append(a.lerp(b, float(s) / k))
	for off: float in [-maxf(r * 0.06, 0.008 + step * 0.03), -maxf(r * 0.2, 0.02 + step * 0.06), -maxf(r * 0.45, 0.04 + step * 0.09)]:
		for q in Geometry2D.offset_polygon(outline, off):
			for i in q.size():
				var a: Vector2 = q[i]; var b: Vector2 = q[(i + 1) % q.size()]; var k := maxi(1, ceili(a.distance_to(b) / minf(step, 0.09)))
				for s in k: pts.append(a.lerp(b, float(s) / k))
	var bb := Rect2(outline[0], Vector2.ZERO)
	for p in outline: bb = bb.expand(p)
	var y := bb.position.y + step * 0.5; var row := 0
	while y < bb.end.y:
		var x := bb.position.x + step * (0.25 if row % 2 else 0.75)
		while x < bb.end.x:
			var p := Vector2(x + 0.0013 * (row % 3), y)
			if Geometry2D.is_point_in_polygon(p, outline): pts.append(p)
			x += step
		y += step * 0.87; row += 1
	var uniq := {}; var clean := PackedVector2Array()
	for p in pts:
		var key := Vector2i(roundi(p.x * 1000), roundi(p.y * 1000))
		if not uniq.has(key): uniq[key] = true; clean.append(p)
	var idx := Geometry2D.triangulate_delaunay(clean)
	var V := PackedVector3Array(); var N := PackedVector3Array(); var U := PackedVector2Array(); var I := PackedInt32Array()
	for p in clean:
		var s := surf(p); V.append(Vector3(p.x, p.y, s[0]) + (s[1] as Vector3) * lift); N.append(s[1]); U.append(p * 0.45 + Vector2(h, base))
	for i in range(0, idx.size(), 3):
		var c := (clean[idx[i]] + clean[idx[i + 1]] + clean[idx[i + 2]]) / 3
		if Geometry2D.is_point_in_polygon(c, outline):
			var cw := (clean[idx[i + 1]] - clean[idx[i]]).cross(clean[idx[i + 2]] - clean[idx[i]]) < 0.0
			I.append_array([idx[i], idx[i + 1], idx[i + 2]] if cw else [idx[i], idx[i + 2], idx[i + 1]])
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = V; arr[Mesh.ARRAY_NORMAL] = N; arr[Mesh.ARRAY_TEX_UV] = U; arr[Mesh.ARRAY_INDEX] = I
	var m := ArrayMesh.new()
	if I.size() > 0: m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m
func add(to: Node3D, c: String, step: float = 0.07) -> RefCounted:
	var mi := MeshInstance3D.new(); mi.mesh = _mesh(poly, step, 0.0); mi.material_override = mat(Color(c)); to.add_child(mi); return self
func decal(to: Node3D, p: PackedVector2Array, c: String, lift: float = 0.008, step: float = 0.07) -> void:
	for q in Geometry2D.intersect_polygons(p, poly):
		var mi := MeshInstance3D.new(); mi.mesh = _mesh(q, step, lift); mi.material_override = mat(Color(c)); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; to.add_child(mi)
