extends Node2D
## The view consumes poses, never drives simulation or timers.
const Sim = preload("res://scripts/simulation.gd")
const Rooms = preload("res://scripts/chambers.gd")
const BACKS = [preload("res://art/lab.webp"), preload("res://art/garden.webp"), preload("res://art/engine.webp"), preload("res://art/core.webp")]
const TITLE = preload("res://art/title.webp")
const SPRITES = preload("res://art/runners.png")
const MACHINE = preload("res://art/machine.png")
const BLOOM = preload("res://art/bloom.png")
const SKY = Color("64f7ff")
const GOLD = Color("ffbe59")
const PAPER = Color("effbff")
const DULL = Color("a1bdcf")
const INK = Color("051422")
const PINK = Color("ff72b1")
const VIOLET = Color("d7a1ff")
const SECTOR_COLORS = [SKY, Color("8ff8ba"), GOLD, VIOLET]
const SCREEN = Rect2(0,0,1280,720)
var sim = Sim.new()
var clock := 0.0
var reduced := false
var flash := 0.0
var particles: Array = []
var regular: Font
var heavy: FontVariation
var italic: FontVariation

func setup_type():
	regular = ThemeDB.fallback_font
	heavy = FontVariation.new()
	heavy.base_font = regular
	heavy.variation_embolden = 0.79
	italic = FontVariation.new()
	italic.base_font = regular
	italic.variation_embolden = 1.18
	italic.variation_transform = Transform2D(Vector2(1,0.16),Vector2(0,1),Vector2.ZERO)

func label(s, x, y, size=18, col=PAPER, weight=0, align=0, max_w=0):
	var f: Font = [regular,heavy,italic][weight]
	var w := f.get_string_size(str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	if max_w and w>max_w:
		size = maxi(11, floori(size*max_w/w))
		w = f.get_string_size(str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	var pt := Vector2(roundf(x-w*align*0.5),roundf(y+(f.get_ascent(size)-f.get_descent(size))*0.5))
	draw_string(f,pt,str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,size,col)

func box(x,y,w,h,col):
	draw_rect(Rect2(x,y,w,h),col)

func shape(points:Array, color:Color):
	var a := PackedVector2Array()
	for i in range(0,points.size(),2):
		a.push_back(Vector2(points[i],points[i+1]))
	draw_colored_polygon(a,color)

func beam(x,y,u,v,col,thick=2.0):
	draw_line(Vector2(x,y),Vector2(u,v),col,thick,true)

func glow(x,y,w,h,col):
	draw_texture_rect(BLOOM,Rect2(x-w,y-h,w*2,h*2),false,col)

func panel(x,y,w,h,bg,stroke=Color.TRANSPARENT,cut=7):
	var pts := PackedVector2Array([Vector2(x+cut,y),Vector2(x+w-cut,y),Vector2(x+w,y+cut),Vector2(x+w,y+h-cut),Vector2(x+w-cut,y+h),Vector2(x+cut,y+h),Vector2(x,y+h-cut),Vector2(x,y+cut)])
	draw_colored_polygon(pts,bg)
	if stroke.a>0:
		pts.append(pts[0])
		draw_polyline(pts,stroke,1.4,true)

func gem(x,y,r,col,full):
	var pts:=PackedVector2Array([Vector2(x,y-r),Vector2(x+r*.74,y),Vector2(x,y+r),Vector2(x-r*.74,y),Vector2(x,y-r)])
	if full:
		draw_colored_polygon(pts,col)
		shape([x,y-r,x,y+1,x-r*.74,y],Color.WHITE)
		shape([x,y,x+r*.74,y,x,y+r],Color("47255fb0"))
	else:
		draw_polyline(pts,col,2,true)

func motes(color):
	if reduced:
		return
	for i in 48:
		var t: float = fposmod(clock*(9+i%7)+i*219.7,615)
		var x: float = fposmod(i*163.47+cos(i+clock*.4)*18,1280)
		draw_circle(Vector2(x,618-t),0.7+(i%3)*.45,Color(color,0.45*sin(t*.005)),true,-1.0,true)

func spark(at: Vector2, color: Color, amount: int):
	if reduced:
		return
	for j in amount:
		particles.append([at, Vector2(randf_range(-108,108),randf_range(-162,-30)),randf_range(.12,.44),color])

func tick_effects(dt):
	clock += dt
	flash = maxf(0,flash-dt)
	for i in range(particles.size()-1,-1,-1):
		var part: Array = particles[i]
		part[0] += part[1]*dt
		part[1].y += dt*300
		part[2] -= dt
		if part[2]<0:
			particles.remove_at(i)

func metal(x,y,w,moving=false):
	var src:=Rect2(6,1,304,62)
	var dst:=Rect2(x-2,y-5,w+4,62)
	if moving:
		src=Rect2(342,1,234,54)
		dst=Rect2(x-2,y-5,w+4,54)
	draw_texture_rect_region(MACHINE,dst,Rect2(src.position*2,src.size*2))

func rail(x,y,w,height):
	draw_texture_rect_region(MACHINE,Rect2(x,y,w,height),Rect2(4,144,120,820),Color("b0c7da"))

func draw_architecture(room):
	if room.has("lift"):
		var l=room.lift
		for x in [l[0]+25,l[0]+l[1]-45]:
			rail(x,0,22,552)
			for k in range(96,535,74):
				box(x+9,k,3,11,GOLD)
		for k in 3:
			var y:=423-21*k
			beam(l[0]+l[1]/2.0-14,y,l[0]+l[1]/2.0,y-11,Color("8cdaf677"),4)
			beam(l[0]+l[1]/2.0+14,y,l[0]+l[1]/2.0,y-11,Color("8cdaf677"),4)
	for l in room.platforms:
		if l.size()>3:
			continue
		var x:float = l[0]+l[2]*.5
		if l[0]==0: x=62
		if l[0]+l[2]==1280: x=1214
		rail(x-22,l[1]+26,44,550-l[1])
		var dx:float = clampf(l[2]*.34,55,158)
		var h:float = minf(533,l[1]+135)
		for k in [-1,1]:
			if (x<100 and k<0) or (x>1180 and k>0):
				continue
			beam(x,h,x+k*dx,l[1]+32,Color("08131e"),24)
			beam(x,h-2,x+k*dx,l[1]+30,Color("263e50"),17)
			beam(x,h,x+k*dx,l[1]+32,Color("122332"),13)
	box(0,550,1280,66,INK)
	for i in 4: metal(i*320,550,320)
	if room.has("lift"):
		var l=room.lift
		var y=sim.lift_y
		box(l[0],548,l[1],59,INK)
		box(l[0]+3,550,l[1]-6,4,Color("587587"))
		rail(l[0]+l[1]*.5-25,y+18,50,maxf(0,550-y))
		metal(l[0],y,l[1],true)
		for x in [l[0]+35,l[0]+l[1]-35]:
			panel(x-10,y-19,20,55,Color("0d2030"),Color("435669"),4)
			var col=SKY if sim.lit[l[3]] else GOLD
			box(x-3,y-12,6,30,col)
			glow(x,y,20,36,Color(col,.42))
		label("ABCD"[l[3]],l[0]+l[1]/2.0,y+30,17,SKY,1,1)
	for l in room.platforms:
		if l.size()==3:
			metal(l[0],l[1],l[2])
		else:
			var x=l[0]
			var y=l[1]
			var w=l[2]
			var active=sim.lit[l[3]]
			var col=SKY if active else Color("a2d5ee")
			if active:
				glow(x+w/2.0,y,w,36,Color(SKY,.45))
				box(x,y,w,16,Color("10bddfa8"))
				box(x,y,w,4,PAPER)
				box(x,y+16,w,2,SKY)
			else:
				for k in range(x,x+w-6,18): box(k,y,10,3,col)
			var tab = x+w*.5
			for pad in room.pads:
				if pad[1]==y and absf(pad[0]-tab)<65:
					tab=x+26 if pad[0]>=tab else x+w-26
			panel(tab-17,y+4,34,27,INK,col,4)
			label("ABCD"[l[3]],tab,y+17,16,col,1,1)
			for xx in [x,x+w]: box(xx-4,y-4,8,22,col)

func draw_exit(room):
	var x=room.exit[0]
	var y=room.exit[1]
	var index:=roundi(sim.door*5)
	if sim.door>0:
		glow(x,y-70,165,165,Color(GOLD,sim.door*.42))
	draw_set_transform(Vector2(x,y),0,Vector2(1 if x>=640 else -1,1))
	var uv=Vector2(158+181*(index%3),247+194*floori(index/3.0))
	draw_texture_rect_region(MACHINE,Rect2(-88,-166,176,184),Rect2((uv-Vector2(88,166))*2,Vector2(352,368)))
	draw_set_transform(Vector2.ZERO)
	if sim.unlocked: glow(x,y,161,29,Color(GOLD,.66))

func draw_switch(i,plate):
	var x=plate[0]
	var y=plate[1]
	var on=sim.lit[i]
	var timed=plate.size()==3
	var col=GOLD if timed else SKY
	var color=col if on else Color(col,.78)
	var cy=y-2 if sim.occupied[i] else y-7
	glow(x,y-10,121,84 if on else 39,Color(col,.57 if on else .27))
	shape([x-72,y+4,x-57,y-9,x+57,y-9,x+72,y+4],Color("061420"))
	panel(x-58,cy-6,116,9,col if on else Color("152b3c"),col,3)
	box(x-38,cy-4,76,2,PAPER)
	var w=95 if timed else 40
	panel(x-w*.5,y+7,w,34,col if on else INK,color,5)
	var s="ABCD"[i]
	if timed:
		s+=" %.1fs" % (sim.pulse[i]*Sim.DT if on else plate[2])
	label(s,x,y+24,17 if timed else 21,INK if on else col,1,1)
	if not on and absf(sim.pos.x-x)>62:
		var b=y-35+(0 if reduced else 3*sin(clock*3))
		beam(x-8,b-6,x,b,col,3)
		beam(x+8,b-6,x,b,col,3)
	if timed and on:
		box(x-46,y+44,92*sim.pulse[i]*Sim.DT/plate[2],3,col)

func draw_wall(w):
	var x=w[0]
	var closed=sim.wall_closed(w)
	var col=PINK if w[2] else SKY
	var h=Color("ff575d") if closed and not w[2] else col
	if closed:
		box(x-10,0,20,550,Color(h,.19))
		box(x-3,0,6,550,h)
		box(x-1,0,2,550,PAPER)
		for k in 10: glow(x,22+k*56,34,59,Color(h,.18))
	else:
		for y in range(4,540,24): box(x-1,y,2,9,Color(col,.38))
	panel(x-30,93,60,34,INK,col)
	label(("− " if w[2] else "+ ")+"ABCD"[w[1]],x,109,18,col,1,1)
	panel(x-16,539,32,19,INK,col,4)

func actor(sample: Vector4, ghost: int, fade:=1.0, trail:=false):
	var x=sample.x
	var y=sample.y
	var frame:=int(absf(sample.z))-1
	if frame<8 and not reduced:
		frame=int(clock*9)%8
	var src:=Rect2((frame%8)*288,(floori(frame/8.0)+(4 if ghost else 0))*256,288,256)
	if not trail:
		if sample.w: glow(x,y+1,46,7,Color("010710da"))
		if ghost:
			glow(x,y-53,55,82,Color(SKY,.36))
			if not reduced:
				for j in 5:
					var d:=fposmod(clock*1.95+j*.43,1)
					var x1=x-(14+78*d)*signf(sample.z)
					beam(x1,y-17-j*15,x1+(9+19*(1-d))*signf(sample.z),y-17-j*15,Color(SKY,.55),1)
	draw_set_transform(Vector2(x,y),0,Vector2(signf(sample.z),1))
	draw_texture_rect_region(SPRITES,Rect2(-72,-112,144,128),src,Color(1,1,1,fade))
	draw_set_transform(Vector2.ZERO)
	if trail or (ghost and absf(x-sim.pos.x)<46 and absf(y-sim.pos.y)<96):
		return
	var b=y-111
	if ghost and b>97:
		panel(x-19,b-27,38,25,Color("06324a"),SKY,4)
		label("%02d"%ghost,x,b-15,16,SKY,1,1)
	shape([x-7,b,x+7,b,x,b+7],SKY if ghost else GOLD)

func chamber():
	var r = sim.room
	var sector:=floori(sim.number/4.0)
	draw_texture_rect(BACKS[sector],SCREEN,false)
	box(0,0,1280,720,Color("020b1771") if sector>=2 else Color("020b1742"))
	motes(SECTOR_COLORS[sector])
	draw_architecture(r)
	if sim.number==0:
		var duct=PackedVector2Array([Vector2(321,559),Vector2(321,586),Vector2(1240,586),Vector2(1240,283),Vector2(1220,283)])
		draw_polyline(duct,Color("02111e"),11)
		draw_polyline(duct,Color("2a5064"),7)
		if sim.unlocked:
			draw_polyline(duct,Color("0abbd4"),5)
			draw_polyline(duct,Color("b4ffff"),2)
			if not reduced:
				var dot=Vector2(330+fposmod(clock*430,903),586)
				glow(dot.x,dot.y,56,14,Color(SKY,.7))
	draw_exit(r)
	for w in r.get("walls",[]): draw_wall(w)
	for i in r.pads.size(): draw_switch(i,r.pads[i])
	if not sim.found:
		var x=r.shard[0]
		var y=r.shard[1]+(0 if reduced else 4*sin(clock*2.8))
		glow(x,y,42,49,Color(VIOLET,.56))
		gem(x,y,17,VIOLET,true)
	if sim.tick>0:
		for i in sim.tapes.size():
			var sample=sim.echo_at(i)
			if not reduced and sim.tick>12 and absf(sample.x-sim.echo_at(i,-11).x)>10:
				actor(sim.echo_at(i,-11),i+1,.12,true)
				actor(sim.echo_at(i,-6),i+1,.21,true)
			actor(sample,i+1,.86)
	actor(sim.pose(),0)
	for q in particles:
		draw_circle(q[0],2,Color(q[3],minf(1,q[2]*4)))
	if flash>0 and not reduced:
		box(0,0,1280,605,Color(SKY,flash*.45))
		glow(flash*4350,310,145,682,Color(SKY,.26))

func objective(show_hint: bool) -> String:
	if show_hint: return sim.room.hint
	if sim.message_time>0: return sim.message
	for i in sim.room.pads.size():
		var pad=sim.room.pads[i]
		if Sim.on_pad(sim.pose(),pad) and pad.size()==2 and not sim.planned(i) and sim.tapes.size()<sim.room.slots:
			return "Press E to leave an echo holding %s for the next loop." % "ABCD"[i]
	if sim.number < 3:
		if not sim.planned(0):
			return ["Move right to A, then press E to save an echo.","Jump left onto A and press E to power the lift.","Save A first. Your echo will power the lift."][sim.number]
		if sim.number == 0:
			return "Your echo holds A. Jump across both ledges to the gold exit."
		if sim.riding:
			var side="left to B" if sim.number==2 and not sim.planned(1) else "right to the exit"
			return "Ride to the top, move toward the edge and jump "+side+"."
		if sim.pos.y>=549 and sim.lift_y<510:
			return "Missed the lift? Press R to retry with your echoes."
		if sim.pos.y<300 and sim.pos.x<400 and not sim.planned(1):
			return "Stand on B and press E. You need two echoes."
		if sim.pos.y>=549:
			return "Move right to the striped lift. Wait for it to rise."
	if sim.unlocked: return "All signals active. Reach the gold door."
	return sim.room.goal

func echo_capacity() -> String:
	if sim.room.slots == 0:
		return "NO SLOTS"
	return "%d/%d SAVED" % [sim.tapes.size(), sim.room.slots]

func hud(show_hint):
	var r=sim.room
	panel(24,21,353,50,Color("041526ee"),Color("32546a"))
	box(24,26,4,40,SKY)
	for x in [45,57]:
		beam(x+9,37,x,46,SKY,3)
		beam(x,46,x+9,55,SKY,3)
	label("LOOP %02d"%(sim.tapes.size()+1),79,46,21,PAPER,1)
	for k in 3:
		var x=183+16*k
		if k<r.slots:
			shape([x+5,36,x+14,36,x+9,56,x,56],SKY if k<sim.tapes.size() else Color("436377"))
		else:
			box(x+1,45,8,2,Color("597181"))
	box(237,31,1,30,Color("32546a"))
	var capacity_color = GOLD if r.slots == 0 else SKY if sim.tapes.size() == r.slots else PAPER
	label(echo_capacity(),307,46,18,capacity_color,1,1,126)
	var n=r.pads.size()
	for i in n:
		var x=640+(i-(n-1)*.5)*56
		var col=GOLD if r.pads[i].size()==3 else SKY
		panel(x-22,24,44,43,col if sim.lit[i] else Color("071a29ed"),col)
		label("ABCD"[i],x,45,21,INK if sim.lit[i] else col,1,1)
		if sim.pulse[i]:
			box(x-20,69,40*sim.pulse[i]*Sim.DT/r.pads[i][2],3,GOLD)
	panel(930,21,326,50,Color("041526ed"),Color("32546a"))
	gem(956,46,12,VIOLET,sim.found)
	label("%02d  /  %s" % [sim.number+1,r.title.to_upper()],984,46,18,PAPER,1,0,252)
	box(0,604,1280,116,Color("051421"))
	box(0,604,1280,2,Color("355870"))
	var col=GOLD if sim.tick>=840 else SKY
	label("%05.2f"%((Sim.LIMIT-sim.tick)*Sim.DT),30,635,34,PAPER if sim.tick<840 else GOLD,1)
	label("/ 10s",139,639,16,DULL,1)
	box(205,622,1,28,Color("486172"))
	label(objective(show_hint),228,636,20,SKY if show_hint else PAPER,1,0,1020)
	var frac=sim.tick/float(Sim.LIMIT)
	for i in 101:
		var h=13 if i%10==0 else 6
		box(31+i*12.15,669-h,4,h,Color("284052") if i<100*frac else col)
	# A dot marks the first time each saved echo touches a plate.
	for take in sim.cues:
		for marker in take:
			var mx=33+1215.0*marker.x/Sim.LIMIT
			var color=GOLD if r.pads[marker.y].size()==3 else SKY
			draw_circle(Vector2(mx,665),6,INK,true,-1,true)
			draw_circle(Vector2(mx,665),4,color,true,-1,true)
	var cursor=33+1215*frac
	shape([cursor-5,653,cursor+5,653,cursor,660],PAPER)
	box(cursor-1,658,3,14,PAPER)
