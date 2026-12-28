## The drawings of all models: silhouettes in centimetres, x to the right and y up.
extends RefCounted
const ROBOT := 2
const C := preload("res://tools/art/clay.gd")
const G := "6aa442"; const GD := "4b8133"; const GL := "a9cc6b"; const BELLY := "e3dd9a"
static func v(x: float, y: float) -> Vector2: return Vector2(x, y)
static func eye(n: Node3D, x: float, y: float, z: float, s: float, look := Vector2(0.2, 0.1)) -> void:
	var e := C.new(C.oval(v(x, y), s, s), s * 0.55, s, z); e.add(n, "fffdf4", 0.05)
	e.decal(n, C.oval(v(x, y) + look * s, s * 0.55, s * 0.6), "2b2622", 0.008, 0.04)
	e.decal(n, C.oval(v(x, y) + look * s + v(-0.15, 0.22) * s, s * 0.17, s * 0.17), "ffffff", 0.016, 0.03)
static func scales(n: Node3D, s: C, pts: Array) -> void:
	for p in pts: s.decal(n, C.oval(v(p[0], p[1]), 0.055, 0.035, p[2]), GL)
static func croc_base(player: int) -> Node3D:
	var n := Node3D.new()
	var tail := C.new(C.curve([[-.15,.08],[-.45,.03],[-.66,.16],[-.7,.42],[-.6,.66,1],[-.54,.44],[-.44,.36],[-.2,.45]]), .16, .14); tail.add(n, G)
	for t in [[-.69,.2,2.7],[-.72,.36,3.0],[-.68,.52,2.9]]: C.new(C.curve([[t[0]+.04,t[1]-.07,1],[t[0]-.09,t[1]+.03,1],[t[0]+.04,t[1]+.07,1]]), .05, .05).add(n, GD, .04)
	for y in [.68,.98]: C.new(C.curve([[-.36,y-.13,1],[-.58,y+.03,1],[-.36,y+.13,1]]), .1, .1).add(n, GD, .05)
	var b := C.new(C.curve([[-.4,1.2,1],[-.45,.75],[-.42,.35],[-.24,.13],[.2,.13],[.43,.35],[.45,.75],[.4,1.2,1]]), .34, .4, 0, [1.2]); b.add(n, G)
	b.decal(n, C.curve([[.16,1.2,1],[.2,.75],[.14,.36],[.25,.1],[.6,.3],[.6,.8],[.5,1.2,1]]), BELLY)
	for y in [.5,.75,1.0]: b.decal(n, C.dash(v(.33,y), .26, .022, .12), "bdb469", .016)
	scales(n, b, [[-.2,1.05,.4],[-.02,.9,.2],[-.24,.78,.5]])
	var thigh := C.new(C.curve([[-.3,.4],[-.1,.62],[.14,.5],[.16,.24],[.0,.12],[-.24,.16]]), .16, .16, .27); thigh.add(n, G); scales(n, thigh, [[-.1,.45,.3],[.03,.34,.3]])
	for f in [[.36,.0],[.0,.34]]:
		var foot := C.new(C.curve([[f[0]-.2,.15],[f[0]-.02,.2],[f[0]+.2,.13],[f[0]+.24,.04],[f[0]+.1,-.01],[f[0]-.18,.0]]), .14, .1, f[1]); foot.add(n, G)
		for k in 3: C.new(C.oval(v(f[0]+.1+k*.06,.035), .032,.045), .05,.03,f[1]+.1).add(n, "fff6dc", .03)
	if player == 1:
		var ring := C.new(C.stroke([[-.5,.98],[.0,.86],[.5,.98]], .27,.27), .24,.13,.22); ring.add(n, "8b5cd6")
		for x in [-.42,-.14,.14,.42]: ring.decal(n, C.dash(v(x,.88+absf(x)*.14), .4,.11,1.57+x*.3), "f6efff")
	if player == ROBOT:
		var belt := C.new(C.stroke([[-.46,.96],[.0,.88],[.46,.96]], .27,.27), .2,.1,.24); belt.add(n, "9aa7b5")
		for x in [-.34,-.12]: belt.decal(n, C.oval(v(x,.92), .04,.04), "5d6b7a")
		for lamp in [[.08,"f0592b"],[.22,"ffd45c"],[.36,"5cb85c"]]: belt.decal(n, C.oval(v(lamp[0],.92), .055,.055), lamp[1])
	return n
static func croc_piece(L: float, i: int) -> Node3D:
	var n := Node3D.new()
	C.new(C.curve([[-.36,L*.5-.15,1],[-.6,L*.5+.04,1],[-.36,L*.5+.15,1]]), .1, .1).add(n, GD, .05)
	var b := C.new(PackedVector2Array([v(-.4,0),v(.4,0),v(.4,L),v(-.4,L)]), .34, .4, 0, [0.0, L]); b.add(n, G)
	b.decal(n, PackedVector2Array([v(.16,0),v(.4,0),v(.4,L),v(.16,L)]), BELLY)
	b.decal(n, C.dash(v(.33,L*.5), .26, .022, .12), "bdb469", .016)
	b.decal(n, PackedVector2Array([v(-.4,L-.085),v(.4,L-.085),v(.4,L),v(-.4,L)]), "3c6b2a", .02, .05)
	scales(n, b, [[-.22,L*.3,.4],[-.04,L*.62,.2]] if i % 2 else [[-.08,L*.3,.4],[-.25,L*.68,.3]])
	return n
static func croc_head(player: int) -> Node3D:
	var n := Node3D.new()
	var mouth := Node3D.new(); mouth.name = "Mouth"; mouth.position.x = -.14; n.add_child(mouth)
	C.new(C.curve([[-.12,.5],[-.16,1.0],[-.2,1.42],[.1,1.5],[.3,1.35],[.24,.9],[.18,.55]]), .06, .06, .0).add(mouth, "8e2f34")
	var tongue := C.new(C.curve([[.02,.6],[.0,1.0],[.08,1.24],[.2,1.2],[.2,.7]]), .1, .1, .06); tongue.add(mouth, "e98a86")
	for shape in mouth.get_children(): (shape as Node3D).position.x = .14
	var jaw := Node3D.new(); jaw.name = "Jaw"; jaw.position = Vector3(.2,.5,0); n.add_child(jaw)
	for y in [.32,.5,.68,.84]: C.new(C.curve([[-.11+y*.12,y-.06,1],[-.25+y*.12,y+.02,1],[-.09+y*.12,y+.07,1]]), .06,.05,.1).add(jaw, "fffbea", .04)
	var low := C.new(C.curve([[-.3,-.3],[-.14,.1],[-.12,.45],[-.02,.86],[.1,.96],[.2,.86],[.22,.4],[.22,-.05],[.2,-.4]]), .26, .2); low.add(jaw, G)
	low.decal(jaw, C.curve([[.08,-.5],[.07,.1],[.08,.5],[.1,1.0],[.4,1.0],[.4,-.5]]), BELLY)
	for y in [.95,1.12,1.29,1.46]: C.new(C.curve([[-.18,y-.07,1],[-.02,y+.0,1],[-.18,y+.07,1]]), .06,.05,.12).add(n, "fffbea", .04)
	for y in [.14]: C.new(C.curve([[-.36,y-.13,1],[-.58,y+.03,1],[-.36,y+.13,1]]), .1, .1).add(n, GD, .05)
	var s := C.new(C.curve([[-.4,0,1],[-.42,.3],[-.5,.55],[-.47,.82],[-.38,1.05],[-.36,1.35],[-.42,1.55],[-.36,1.7],[-.22,1.72],[-.14,1.58],[-.14,1.2],[-.1,.86],[.06,.66],[.28,.5],[.4,.26],[.4,0,1]]), .34, .3, .02, [0.0]); s.add(n, G)
	s.decal(n, C.curve([[.16,0,1],[.18,.2],[.26,.36],[.5,.5],[.5,0,1]]), BELLY)
	scales(n, s, [[-.24,.2,.4],[-.05,.32,.2],[-.26,1.14,1.4],[-.25,1.36,1.5]])
	s.decal(n, C.oval(v(-.33,1.58), .035, .05, .2), "2f5526", .016)
	s.decal(n, C.oval(v(.02,.52), .1, .085), "ef9f7d")
	# arm
	var arm := C.new(C.stroke([[.12,.02],[.38,-.02],[.56,.16]], .19, .13), .13, .09, .24); arm.add(n, G)
	for k in 3: C.new(C.oval(v(.52+k*.045,.25-k*.05), .03,.05,-.5), .05,.03,.28).add(n, "fff6dc", .03)
	# lid and eye
	C.new(C.oval(v(-.43,.68), .21,.23), .2,.2,.16).add(n, G)
	if player == 1:
		C.new(C.stroke([[-.44,.52],[-.2,.42],[.1,.34],[.38,.3]], .1, .1), .07,.05,.31).add(n, "5b3a8c")
		C.new(C.oval(v(-.42,.69), .25,.26), .16,.09,.24).add(n, "8b5cd6")
		C.new(C.oval(v(-.42,.69), .185,.195), .05,.1,.38).add(n, "bfe3ee")
		eye(n, -.42, .69, .4, .135, Vector2(.25,.3))
	elif player == ROBOT:
		C.new(C.stroke([[-.45,.36],[-.62,.3],[-.72,.16]], .06,.05), .06,.03,.2).add(n, "5d6b7a", .04)
		C.new(C.oval(v(-.72,.1), .1,.1), .1,.09,.2).add(n, "8b5cd6", .04)
		var plate := C.new(C.curve([[-.4,.12],[-.2,.36],[.1,.4],[.36,.24],[.3,.06],[-.1,.02]]), .06,.07,.33); plate.add(n, "9aa7b5", .05)
		for t in [[-.24,.18],[.24,.2],[.0,.3]]: plate.decal(n, C.oval(v(t[0],t[1]), .035,.035), "5d6b7a")
		C.new(C.rrect(v(-.42,.69), v(.5,.5), .1), .16,.08,.24).add(n, "9aa7b5", .05)
		C.new(C.rrect(v(-.42,.69), v(.37,.37), .07), .05,.06,.38).add(n, "2b3a4a", .05)
		var light := C.new(C.oval(v(-.39,.72), .115,.115), .06,.09,.41); light.add(n, "7fe3f0", .04)
		light.decal(n, C.oval(v(-.42,.76), .035,.035), "ffffff", .01, .03)
	else:
		eye(n, -.42, .69, .32, .165, Vector2(.25,.3))
		var sc := C.new(C.stroke([[-.45,-.03],[.0,-.13],[.44,-.03]], .21,.21), .2,.1,.26); sc.add(n, "e8622c")
		for x in [-.3,-.1,.12,.32]: sc.decal(n, C.dash(v(x,-.09), .22,.045,1.35), "ffd9a0")
		C.new(C.stroke([[-.1,-.12],[-.16,-.32],[-.08,-.5]], .16,.2), .1,.08,.36).add(n, "d4521f")
	return n
static func tile(kind: String) -> Node3D:
	var n := Node3D.new(); var pl := C.new(C.rrect(v(0,0), v(1.54,1.62), .13), .1, .07); pl.add(n, "fff4dc", .2)
	var inner := C.rrect(v(0,0), v(1.4,1.48), .09); var d := func(p: PackedVector2Array, c: String, l: float) -> void:
		for q in Geometry2D.intersect_polygons(p, inner): pl.decal(n, q, c, l, .2)
	match kind:
		"land":
			d.call(inner, "b9dd8c", .008)
			d.call(C.curve([[-.9,.1],[-.4,.38],[.1,.12],[.5,.3],[.9,.1],[.9,-.9,1],[-.9,-.9,1]]), "8cc25f", .014)
			d.call(C.curve([[-.9,-.3],[-.2,-.22],[.4,-.34],[.9,-.2],[.9,-.9,1],[-.9,-.9,1]]), "67a845", .02)
			for t in [[-.55,-.62],[.5,-.6],[-.1,-.66],[.6,-.32]]:
				for k in 3: d.call(C.dash(v(t[0]+(k-1)*.035,t[1]), .12,.028,1.57-(k-1)*.5), "3f7a30", .026)
		"water":
			d.call(inner, "3f9fce", .008)
			d.call(C.curve([[-.9,.42],[-.5,.5],[-.2,.42],[.1,.5],[.4,.42],[.9,.5],[.9,.9,1],[-.9,.9,1]]), "7cc6e4", .014)
			d.call(C.curve([[-.9,-.42],[-.4,-.34],[.0,-.46],[.5,-.36],[.9,-.44],[.9,-.9,1],[-.9,-.9,1]]), "2e84b5", .014)
			for t in [[-.5,.28],[.45,.32],[-.3,-.52],[.35,-.56]]: d.call(C.dash(v(t[0],t[1]), .26,.03,.05), "c8ebf5", .02)
			for t in [[.56,.12,.05],[.62,.25,.035],[-.6,-.24,.045]]: d.call(C.oval(v(t[0],t[1]), t[2],t[2]), "d8f2f8", .02)
		"air":
			d.call(inner, "fbd96f", .008); d.call(C.oval(v(.44,.44), .2,.2), "f7a23c", .014)
			for t in [[-.4,.42,1.0],[.45,-.3,.85],[-.5,-.5,.8]]:
				for k in [[-.13,0,.09],[0,.05,.125],[.14,0,.095],[.0,-.03,.09]]: d.call(C.oval(v(t[0]+k[0]*t[2],t[1]+k[1]*t[2]), k[2]*t[2]*1.25,k[2]*t[2]), "fffdf2", .02)
		_:
			d.call(inner, "f3d9a2", .008)
			for t in [[0,-.12,.2,.17,0],[-.21,.13,.075,.13,.5],[0,.21,.075,.14,0],[.21,.13,.075,.13,-.5]]: d.call(C.oval(v(t[0],t[1]), t[2],t[3],t[4]), "d9ae66", .016)
			for t in [[-.55,.55],[.55,.55],[-.55,-.55],[.55,-.55]]: d.call(C.oval(v(t[0],t[1]), .035,.035), "d9ae66", .016)
	return n
static func lion() -> Node3D:
	var n := Node3D.new(); var y1 := "e5a93d"
	C.new(C.stroke([[-.38,-.05],[-.58,.02],[-.56,.26]], .07,.05), .06,.04,.0).add(n, y1, .05)
	C.new(C.curve([[-.62,.22],[-.52,.24],[-.5,.36],[-.57,.46,1],[-.64,.36]]), .07,.07,.02).add(n, "a5501f", .05)
	for x in [-.28,.16]: C.new(C.curve([[x-.07,-.15],[x+.07,-.15],[x+.08,-.5],[x+.13,-.56],[x-.07,-.57]]), .1,.08,.0).add(n, "c98d2b", .05)
	var b := C.new(C.curve([[-.44,.0],[-.3,.14],[.1,.14],[.26,.0],[.2,-.28],[-.1,-.26],[-.4,-.28]]), .2,.17,.03); b.add(n, y1)
	for x in [-.38,.06]:
		var l := C.new(C.curve([[x-.08,-.1],[x+.1,-.12],[x+.08,-.52],[x+.15,-.6],[x-.08,-.61]]), .14,.09,.1); l.add(n, y1, .05)
		for k in 2: l.decal(n, C.dash(v(x+.03+k*.05,-.585), .05,.014,1.57), "8c5a1c")
	for t in [[-.25,.0,.3],[-.12,.05,.2],[-.3,-.1,.3]]: b.decal(n, C.dash(v(t[0],t[1]), .08,.02,t[2]), "c98d2b")
	var m := []
	for i in 26: m.append([.22+cos(TAU*i/26.0)*(.43 if i%2 else .35), .17+sin(TAU*i/26.0)*(.43 if i%2 else .35)])
	var mane := C.new(C.curve(m,5), .2,.18,.17); mane.add(n, "a5501f")
	for i in 13: mane.decal(n, C.dash(v(.22,.17)+Vector2.from_angle(TAU*(i+.5)/13)*.32, .1,.022,TAU*(i+.5)/13), "7d3713")
	for x in [.03,.41]:
		var e := C.new(C.oval(v(x,.38), .085,.085), .08,.07,.33); e.add(n, y1,.04); e.decal(n, C.oval(v(x,.375), .045,.045), "f3c9a0")
	var f := C.new(C.curve([[-.02,.2],[.05,.38],[.22,.42],[.39,.38],[.46,.2],[.38,.0],[.22,-.06],[.06,.0]]), .15,.18,.33); f.add(n, "efbb52", .05)
	for x in [.02,.42]: f.decal(n, C.oval(v(x,.13), .05,.04), "f0935c")
	for x in [.155,.285]: C.new(C.oval(v(x,.08), .085,.07), .07,.07,.45).add(n, "fff0cc", .04)
	C.new(C.curve([[.16,.17],[.28,.17],[.22,.1]]), .05,.04,.51).add(n, "5a2d1a", .03)
	eye(n,.12,.25,.45,.06); eye(n,.32,.25,.45,.06); return n
static func shark() -> Node3D:
	var n := Node3D.new()
	var s := C.new(C.curve([[.64,.1],[.5,.23],[.25,.28],[.12,.3,1],[-.06,.58,1],[-.14,.27,1],[-.42,.12],[-.52,.18],[-.68,.42,1],[-.62,.12],[-.64,-.2,1],[-.46,-.02],[-.2,-.18],[.2,-.27],[.5,-.16]]), .24,.22,.03); s.add(n, "587389", .05)
	s.decal(n, C.curve([[.8,.03],[.5,.02],[.1,-.05],[-.45,.04],[-.3,-.3],[.2,-.5],[.7,-.3]]), "f4f1e2")
	for k in 3: s.decal(n, C.dash(v(.14-k*.065,.07), .17,.024,1.75), "36495a", .016)
	s.decal(n, C.curve([[.14,.03,1],[.3,-.05],[.48,-.06],[.6,.0,1],[.5,-.17],[.3,-.17]]), "8e2f34", .016)
	for k in 4:
		var x := .27+k*.075; s.decal(n, PackedVector2Array([v(x-.034,-.035),v(x,-.095),v(x+.034,-.035)]), "ffffff", .024)
	s.decal(n, C.oval(v(.2,.03), .06,.045), "ef9f7d", .016)
	for t in [[-.2,.16],[-.3,.1],[.02,.22],[-.05,.4]]: s.decal(n, C.dash(v(t[0],t[1]), .08,.02,.3), "7f9ab0")
	var f := C.new(C.curve([[.06,-.1],[-.04,-.32],[-.2,-.44,1],[-.12,-.2],[-.1,-.08]]), .1,.08,.2); f.add(n, "48617a", .05)
	eye(n,.4,.14,.24,.08,Vector2(.3,-.1)); return n
static func parrot() -> Node3D:
	var n := Node3D.new()
	C.new(C.stroke([[-.62,-.38],[-.1,-.36],[.6,-.3]], .1,.07), .08,.05,.0).add(n, "8a5a33", .05)
	for t in [[-.2,-.66,"2f7fb8"],[-.1,-.62,"2a9d8f"]]: C.new(C.curve([[t[0]+.02,-.1],[t[0]+.16,-.12],[t[0]+.05,-.5],[t[0]-.08,t[1],1],[t[0]-.06,-.4]]), .07,.06,.06).add(n, t[2], .05)
	var b := C.new(C.curve([[-.2,.1],[-.12,.4],[.08,.54],[.28,.46],[.34,.26],[.26,-.02],[.14,-.24],[-.06,-.3],[-.2,-.14]]), .24,.22,.08); b.add(n, "2a9d8f", .05)
	b.decal(n, C.curve([[.2,.16],[.05,.04],[.02,-.2],[.2,-.4],[.5,.0]]), "f2795c")
	for t in [[.16,.02],[.2,-.08],[.12,-.12],[.1,.06]]: b.decal(n, C.dash(v(t[0],t[1]), .06,.02,-.9), "fbb08e", .016)
	b.decal(n, C.oval(v(.2,.33), .13,.14), "fff6e0")
	var w := C.new(C.curve([[-.16,.16],[.0,.14],[.04,-.02],[-.06,-.26],[-.26,-.42,1],[-.28,-.1]]), .13,.11,.27); w.add(n, "2f7fb8", .05)
	w.decal(n, C.curve([[-.3,.3],[.1,.3],[.1,.02],[-.1,.04],[-.3,-.02]]), "f6c445")
	for t in [[-.1,-.06],[-.16,-.14],[-.08,-.17],[-.18,-.26]]: w.decal(n, C.dash(v(t[0],t[1]), .1,.022,1.1), "1f5c8a")
	for k in 3: C.new(C.curve([[-.02+k*.07,.5],[.05+k*.07,.52],[-.1+k*.08,.72-k*.02,1]]), .05,.03,.14).add(n, "f6c445", .04)
	C.new(C.curve([[.28,.42],[.42,.38],[.48,.24],[.43,.12,1],[.36,.22],[.27,.24]]), .13,.09,.18).add(n, "39322e", .04)
	for x in [.04,.14]: C.new(C.oval(v(x,-.31), .045,.05), .08,.04,.08).add(n, "6b5a4a", .03)
	eye(n,.2,.35,.31,.065); return n

static func elephant() -> Node3D:
	var n := Node3D.new(); var g := "93a3b3"; var gd := "7b8b9c"
	C.new(C.stroke([[-.5,.12],[-.62,-.02],[-.6,-.2]], .05,.035), .04,.03,.0).add(n, gd, .05)
	for x in [-.24,.14]: C.new(C.rrect(v(x,-.4), v(.22,.42), .08), .1,.09,.0).add(n, gd, .06)
	var b := C.new(C.curve([[-.55,.05],[-.42,.32],[-.1,.38],[.2,.3],[.3,.0],[.2,-.3],[-.15,-.34],[-.48,-.28]]), .26,.24,.03); b.add(n, g, .06)
	for t in [[-.4,.1,.4],[-.3,.22,.5],[-.36,-.05,.2]]: b.decal(n, C.dash(v(t[0],t[1]), .09,.02,t[2]), gd)
	for x in [-.4,.0]:
		var l := C.new(C.rrect(v(x,-.4), v(.24,.44), .09), .16,.1,.12); l.add(n, g, .06)
		for k in 3: l.decal(n, C.oval(v(x-.06+k*.06,-.585), .028,.03), "f4ead2", .01, .03)
	var tr := C.new(C.stroke([[.4,.12],[.56,-.12],[.62,-.3],[.5,-.42],[.38,-.34]], .2,.1), .14,.08,.24); tr.add(n, g, .05)
	for t in [[.5,-.02,.5],[.55,-.12,.35],[.59,-.22,.2]]: tr.decal(n, C.dash(v(t[0],t[1]), .12,.018,t[2]), gd)
	C.new(C.curve([[.34,-.04],[.44,-.06],[.5,-.24,1],[.38,-.18]]), .07,.05,.34).add(n, "fff6dc", .04)
	var h := C.new(C.curve([[.02,.2],[.1,.46],[.32,.54],[.52,.42],[.56,.2],[.42,-.02],[.18,-.02]]), .2,.2,.24); h.add(n, g, .05)
	h.decal(n, C.oval(v(.32,.06), .06,.05), "ef9f9a", .012)
	var e := C.new(C.curve([[.12,.42],[-.08,.5],[-.28,.36],[-.3,.08],[-.14,-.12],[.06,-.02],[.16,.18]]), .12,.1,.36); e.add(n, g, .05)
	e.decal(n, C.curve([[.06,.34],[-.08,.4],[-.22,.3],[-.23,.1],[-.12,-.03],[.02,.05],[.08,.18]]), "e3aeb0")
	eye(n,.36,.28,.41,.07); return n
static func octopus() -> Node3D:
	var n := Node3D.new(); var c := "dc5f8d"; var i := 0
	for t in [[[-.12,-.08],[-.42,-.02],[-.62,-.16],[-.58,.06]],[[.12,-.08],[.42,-.02],[.62,-.16],[.58,.06]],[[-.12,-.12],[-.38,-.24],[-.44,-.46],[-.62,-.44]],[[.12,-.12],[.38,-.24],[.44,-.46],[.62,-.44]],[[-.06,-.12],[-.16,-.38],[-.1,-.58],[-.26,-.6]],[[.06,-.12],[.16,-.38],[.1,-.58],[.26,-.6]]]:
		var s := C.new(C.stroke(t, .22,.09), .13,.08,.04+.02*(i%3)); s.add(n, c if i%2==0 else "c94c7b", .05)
		for k in 3:
			var p := v(t[1][0],t[1][1]).lerp(v(t[2][0],t[2][1]), k*.4); s.decal(n, C.oval(p, .035,.035), "f7b3c6", .01, .03)
		i += 1
	var h := C.new(C.curve([[-.34,.2],[-.26,.5],[.0,.64],[.26,.5],[.34,.2],[.24,-.1],[.0,-.18],[-.24,-.1]]), .3,.28,.08); h.add(n, c, .05)
	for t in [[-.14,.5,.05],[.02,.55,.035],[.16,.47,.045]]: h.decal(n, C.oval(v(t[0],t[1]), t[2]*1.2,t[2]), "f191af")
	for x in [-.23,.23]: h.decal(n, C.oval(v(x,.04), .06,.045), "f58f7d")
	h.decal(n, C.curve([[-.09,.03,1],[.0,.01],[.09,.03,1],[.05,-.06],[-.05,-.06]]), "7d2450", .014, .04)
	eye(n,-.13,.2,.33,.115,Vector2(.2,.05)); eye(n,.13,.2,.33,.115,Vector2(-.2,.05)); return n
static func butterfly() -> Node3D:
	var n := Node3D.new()
	for d in [-1,1]:
		var low := C.new(C.curve([[d*.04,.0],[d*.36,-.04],[d*.52,-.26],[d*.36,-.54],[d*.14,-.42]]), .1,.09,.03); low.add(n, "f08a5d", .05)
		low.decal(n, C.oval(v(d*.32,-.27), .13,.14), "ffd27a"); low.decal(n, C.oval(v(d*.32,-.27), .06,.065), "c9502f", .016)
		var up := C.new(C.curve([[d*.04,.1],[d*.2,.44],[d*.5,.56],[d*.66,.36],[d*.56,.06],[d*.28,-.06]]), .12,.1,.08); up.add(n, "8a5fc7", .05)
		up.decal(n, C.curve([[d*.14,.14],[d*.26,.38],[d*.48,.46],[d*.55,.32],[d*.46,.1],[d*.28,.03]]), "b48be3")
		for t in [[.42,.32,.075],[.3,.18,.05],[.45,.17,.035]]: up.decal(n, C.oval(v(d*t[0],t[1]), t[2],t[2]), "fff2c9", .016)
		C.new(C.stroke([[d*.04,.36],[d*.1,.54],[d*.2,.62]], .03,.025), .03,.02,.18).add(n, "4a3558", .04)
		C.new(C.oval(v(d*.21,.62), .045,.045), .05,.04,.18).add(n, "f6c445", .03)
	var b := C.new(C.curve([[-.09,.2],[.09,.2],[.08,-.15],[.0,-.42],[-.08,-.15]]), .12,.09,.14); b.add(n, "6a4a80", .04)
	for y in [.08,-.04,-.16]: b.decal(n, C.dash(v(0,y), .18,.04,0), "f6c445", .01, .04)
	var h := C.new(C.oval(v(0,.27), .16,.15), .15,.14,.18); h.add(n, "6a4a80", .04)
	h.decal(n, C.stroke([[-.05,.2],[.0,.175],[.05,.2]], .018,.018), "ffe9ef", .012, .03)
	eye(n,-.07,.29,.3,.06); eye(n,.07,.29,.3,.06,Vector2(-.2,.1)); return n
static func medal() -> Node3D:
	var n := Node3D.new()
	for d in [-1,1]: C.new(C.stroke([[d*.26,.42],[d*.05,.1]], .13,.13), .05,.04,.0).add(n, "3f86c9", .05)
	var m := C.new(C.oval(v(0,-.08), .3,.3), .1,.06,.04); m.add(n, "f5b829", .06); var star := []
	m.decal(n, C.oval(v(0,-.08), .225,.225), "ffd766")
	for i in 10: star.append([cos(PI/2+TAU*i/10)*(.17 if i%2==0 else .075), -.08+sin(PI/2+TAU*i/10)*(.17 if i%2==0 else .075), 1])
	m.decal(n, C.curve(star), "e08a1b", .016, .05); return n

static func island() -> Node3D:
	var n := Node3D.new(); var rng := RandomNumberGenerator.new(); rng.seed = 3
	var sea := C.new(C.rrect(v(0,0), v(18,11), .1), .01,.01,-.6); sea.add(n, "4ba6ba", 1.5)
	for i in 70: sea.decal(n, C.dash(v(rng.randf_range(-8,8), rng.randf_range(-5,5)), .35,.04,0), "8fd0d8", .01, .3)
	C.new(shore(.2), .02,.05,-.5).add(n, "d6f0ea", .5)
	var sand := C.new(shore(0.0), .4,.2,-.42); sand.add(n, "efcf8d", .4)
	for i in 70: sand.decal(n, C.dash(v(rng.randf_range(-6.6,6.6), rng.randf_range(-3.1,3.1)), rng.randf_range(.05,.16),.03,rng.randf_range(-.3,.3)), "d9b269", .008, .2)
	for t in [[-4.75,2.55],[-3.95,-2.75],[3.95,-2.75],[-4.1,1.5],[4.75,.9]]:
		for k in 5: C.new(C.curve([[t[0]+(k-2)*.05-.035,t[1],1],[t[0]+(k-2)*.13,t[1]+.3-absf(k-2)*.06,1],[t[0]+(k-2)*.05+.035,t[1],1]]), .07,.04,-.02).add(n, ["6fa63f","5b9136"][k%2], .06)
	return n
static func shore(extra: float) -> PackedVector2Array:
	var p := []
	for i in 40:
		var a := TAU*i/40.0; var c := Vector2(cos(a), sin(a)); var q := pow(pow(absf(c.x),6.0)+pow(absf(c.y),6.0),-1.0/6)
		p.append([c.x*q*(6.72+extra)+.07*sin(a*9+1), c.y*q*(3.2+extra)+.05*sin(a*11)])
	return C.curve(p,3)
static func board() -> Node3D:
	var n := Node3D.new(); var rng := RandomNumberGenerator.new(); rng.seed = 5
	var grass := C.new(C.rrect(v(0,0), v(6.98,5.54), .22), .02,.03,.0); grass.add(n, "93c264", .5)
	for i in 90: grass.decal(n, C.dash(v(rng.randf_range(-3.3,3.3), rng.randf_range(-2.6,2.6)), .1,.025,rng.randf_range(1.2,1.9)), "72a549", .006, .2)
	return n
# White: the game gives these the colour of the player.
static func frame() -> Node3D:
	var n := Node3D.new(); C.new(C.rrect(v(0,0), v(7.32,5.88), .32), .025,.05,-.02).add(n, "ffffff", .5); return n
static func pad() -> Node3D:
	var n := Node3D.new(); C.new(C.rrect(v(0,0), v(1.5,1.7), .2), .05,.05,-.04).add(n, "ffffff", .4); return n
# A cube with rounded edges, like a real die.
static func die() -> Node3D:
	var half := .7; var rad := .2; var co := [-half]
	for i in range(1,6): co.append(-half + rad*i/5.0)
	for i in range(0,5): co.append(half - rad + rad*i/5.0)
	co.append(half)
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ax in 3:
		for sg in [-1.0,1.0]:
			for i in co.size()-1:
				for j in co.size()-1:
					var q := []
					for k in [[0,0],[1,0],[1,1],[0,1]]:
						var p := Vector3(); p[ax] = half*sg; p[(ax+1)%3] = co[i+k[0]]; p[(ax+2)%3] = co[j+k[1]]
						var inner := p.clamp(Vector3.ONE*(rad-half), Vector3.ONE*(half-rad)); var d := (p-inner).normalized(); q.append([inner+d*rad, d, Vector2.ZERO])
					for t in ([0,2,1,0,3,2] if sg > 0 else [0,1,2,0,2,3]): st.set_normal(q[t][1]); st.set_uv(q[t][2]); st.add_vertex(q[t][0])
	st.index()
	var n := Node3D.new(); var m := MeshInstance3D.new(); m.mesh = st.commit(); m.material_override = C.mat(Color("fbf4e2")); n.add_child(m); return n

# The button for one kind of game: the two crocodiles that play, face to face.
static func choice(opponent: int) -> Node3D:
	var n := Node3D.new(); var pl := C.new(C.rrect(v(0,0), v(3.1,3.3), .32), .2,.12); pl.add(n, "fff4dc", .3)
	var inner := C.rrect(v(0,0), v(2.86,3.06), .24)
	pl.decal(n, inner, "8fd0d8", .008, .3)
	for q in Geometry2D.intersect_polygons(C.curve([[-2,-.5],[-.8,-.3],[.4,-.55],[2,-.35],[2,-2,1],[-2,-2,1]]), inner): pl.decal(n, q, "93c264", .016, .3)
	for side in [0,1]:
		var body := Node3D.new(); body.name = "Player%d" % side; n.add_child(body)
		body.position = Vector3(-.66 if side == 0 else .66, -1.3, .2); body.scale = Vector3(1 if side == 0 else -1, 1, 1)
		var piece := croc_piece(.55, 0); piece.name = "Piece"; body.add_child(piece)
		var head := croc_head(0 if side == 0 else opponent); head.name = "Head"; head.position.y = .5; body.add_child(head)
	return n
