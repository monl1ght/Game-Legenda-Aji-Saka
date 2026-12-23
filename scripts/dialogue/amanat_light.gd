extends "res://scripts/dialogue/prolog_anime_inserts.gd"
## Light, wind and atmospheric depth in the 85 s edit. Everything uses the VO clock.

var bow := Vector2.ZERO

func expose(seconds: float, glow: Texture2D) -> void:
	_time = seconds
	_mote = glow
	queue_redraw()

func _draw() -> void:
	var t := _time
	if t < 4.2:
		_birds(Vector2(1100, 191), 0.82, 0.0)
		_glitter(Vector2(1090, 580), 246, 0.93)
		_spray()
		_flash(Vector2(1114,263), 0.13 + 0.36*smoothstep(3.94,4.20,t))
	elif t < 5.95:
		_wind(0.68)
		_flash(Vector2(1114,263), 0.49*(1.0-smoothstep(4.2,4.4,t)))
	elif t >= 5.95 and t < 11.51:
		_wind(.38)
		if t >= 8.55:
			_flash(Vector2(150,51),.154+.045*cos(1.8*t))
	elif t >= 11.51 and t < 13.14:
		_wind(0.76)
	elif t >= 17.0 and t < 19.83:
		var trace := smoothstep(17.28,18.48,t)
		_star(Vector2(415+325*trace,328+18*trace),0.40*sin(PI*trace),0.08)
	elif t >= 19.83 and t < 39.7:
		_wind(0.53)
		if t >= 22.54 and t < 24.19:
			var trace := smoothstep(22.6,24.12,t)
			_star(Vector2(410+335*trace,410-17*trace),0.80*sin(PI*trace),0.038)
		elif t < 28.76:
			_flash(Vector2(1110,58),0.10+0.04*sin(2.3*t))
		elif t > 33.55 and t < 36.52:
			_glitter(Vector2(772,460),73,0.53)
		elif t >= 36.52:
			_flash(Vector2(55,160),0.09+0.25*smoothstep(39.28,39.7,t))
	elif t >= 39.7 and t < 43.66:
		_wind(.38)
		_flash(Vector2(55,160),0.34*(1.-smoothstep(39.7,40.12,t)))
	elif t >= 43.66 and t < 49.36:
		_glitter(Vector2(295,510),123,0.87-0.72*smoothstep(45.,49.12,t))
		_birds(Vector2(704,285),0.57,43.66)
		_wind(0.6)
	elif t >= 49.36 and t < 52.82:
		_birds(Vector2(1013,189),0.77,49.36)
		_wind(0.65)
	elif t >= 52.82 and t < 55.10:
		_wind(0.45,true)
		_flash(Vector2(916,114),0.15*(1.-smoothstep(53.17,54.73,t)))
	elif t >= 67.99 and t < 73.03:
		_embers(1.0)
		var surge := smoothstep(70.9,71.79,t)
		_flash(Vector2(640,781),0.08+0.06*surge+0.024*sin(t*19.))
		var rush := smoothstep(67.99,68.96,t)
		for side: float in [-1.,1.]:
			var center := Vector2(640+side*(430+89*rush),116+32*rush)
			draw_texture_rect(_mote,Rect2(center-Vector2(270,245),Vector2(540,490)),false,
				Color(1.,0.31,0.05,(0.13+0.051*sin(t*15.+side))*(1.-surge*0.5)))
		_flash(Vector2(640,264),0.32*(1.-rush))
	elif t >= 73.4 and t < 76.17:
		_wind(0.7,true)
	elif t >= 78.78 and t < 80.73:
		var light := smoothstep(79.80,80.73,t)
		_star(Vector2(849,355),light*0.86,-0.04)
		_flash(Vector2(849,355),0.23*light)
	elif t >= 80.73:
		_flash(Vector2(971,169),.27*(1.-smoothstep(80.73,80.97,t)))
		if t < 81.82:
			_ribbon(smoothstep(80.43,81.82,t))
		if t >= 80.88: _filaments()

	# Bridge changes of time and place with directional light from the sun
	# or the doorway. Cuts during dialogue stay on the voice.
	for at: float in [5.95,8.55,43.66,49.36,59.62,67.99,81.6]:
		if absf(t-at) > .49: continue
		var f := smoothstep(at-.33,at,t)-smoothstep(at,at+.47,t)
		var west := at == 5.95 or at == 49.36 or at == 8.55
		var source := Vector2(230 if west else 640,249 if west else 336)
		if at == 43.66: source = Vector2(302,431)
		var hue := Color(1.,.78,.45) if at < 59. else Color(1.,.39,.12)
		hue.a = f*(.23 if at < 59. else .14)
		draw_texture_rect(_mote,Rect2(source-Vector2(1160,693),Vector2(2320,1386)),false,hue)
		if at == 49.36 or at == 5.95:
			_star(source,.48*f,-.05)
		elif at == 81.6:
			_star(Vector2(642,442),.86*f,.015)

func _ribbon(progress: float) -> void:
	# The headband catches the last light. Its curve carries through the cut to gold.
	for i in 3:
		var path := PackedVector2Array()
		var tint := PackedColorArray()
		for j in 64:
			var u := clampf(progress-(63-j)*0.007,0.,1.)
			var point := Vector2(710,196).bezier_interpolate(Vector2(402,45-18*i),
				Vector2(-141,422+55*i),Vector2(643,464+6*i),u)
			path.append(point)
			tint.append(Color(1.,0.74+0.065*i,0.37,0.82*pow(j/63.,2.)*sin(u*PI)))
		if progress > 0.02:
			draw_polyline_colors(path,tint,1.9-i*0.39,true)
			if i == 0: _star(path[-1],sin(progress*PI),-0.16)

func _star(at: Vector2, power: float, angle: float) -> void:
	if power < 0.001: return
	draw_set_transform(at,angle)
	for extent: Vector2 in [Vector2(98,98),Vector2(210,7),Vector2(6,58)]:
		draw_texture_rect(_mote,Rect2(-extent,extent*2.),false,Color(1.,0.84,0.42,power*0.77))
	draw_circle(Vector2.ZERO,2.9*power,Color(1.,1.,0.89,power),true,-1.,true)
	draw_set_transform(Vector2.ZERO)

func _spray() -> void:
	for i in 140:
		var seed := float(i)*4.7382
		var life := fposmod(_time*1.25+seed,1.)
		var v := Vector2(-145.+140.*sin(seed),-350.-127.*cos(seed))
		var crest := bow + Vector2(92.*sin(seed*3.5),8.*cos(seed))
		var p := crest + v*life + Vector2(0.,502.*life*life)
		draw_circle(p,0.8+1.3*pow(absf(cos(seed*0.37)),6.),Color(1,0.98,0.87,0.63*sin(life*PI)),true,-1,true)

func _filaments() -> void:
	# Two currents curl into gold filigree on opposite sides of the title.
	var t := _time-80.88
	var reveal := smoothstep(0.0,1.46,t)
	var strength := 1.0-smoothstep(1.33,3.38,t)
	if strength < 0.001: return
	for side: float in [-1.,1.]:
		for i in 3:
			var line := PackedVector2Array()
			var colors := PackedColorArray()
			for j in 82:
				var a := reveal - (81-j)*0.0085
				var angle := (1.32+0.052*i-a*1.76)*PI
				var radius := 1.0+0.045*i-0.28*smoothstep(0.64,1.,a)
				var point := Vector2(640,345) + Vector2(490.*side*cos(angle),247.*sin(angle))*radius
				point.y += (i+1)*6.*sin(12.*a+t*2.)
				line.append(point)
				colors.append(Color(1.,0.68+0.085*i,0.29,0.46*strength*smoothstep(0.,0.23,a)*pow(j/81.,1.55)))
			draw_polyline_colors(line,colors,1.45-i*0.29,true)
			if i==0: _star(line[-1],strength*sin(PI*reveal),0.04)
	_star(Vector2(640,494),sin(PI*smoothstep(0.65,1.54,t)),0.)
