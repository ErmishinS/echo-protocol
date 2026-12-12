extends "res://scripts/chamber_view.gd"
const Profile = preload("res://scripts/profile.gd")
const SONG = preload("res://audio/drift.ogg")
const SOUNDS = ["menu","jump","rewind","save","land","step","shard","lift","on","off","win","tick"]
var profile=Profile.new()
var state := "title"
var return_to := "title"
var selected := 0
var actions: Array = []
var hint := false
var music: AudioStreamPlayer
var clips := {}
var voices: Array[AudioStreamPlayer]=[]
var sound_index := 0
var keys := {}
var pending_jump := false
var slow_count := 0
var show_clock := 0.0
var old_best := 0
var record_flash := 0.0
var controller := false
var mouse_pos := Vector2(-1,-1)
var pointer := false

func _ready():
	setup_type()
	profile.persistent = profile.persistent and not OS.get_cmdline_user_args().has("--temporary")
	profile.read_save()
	reduced = profile.reduced
	for key in SOUNDS:
		clips[key]=load("res://audio/"+key+".wav")
	for j in 10:
		var voice=AudioStreamPlayer.new()
		add_child(voice)
		voices.append(voice)
	music=AudioStreamPlayer.new()
	music.stream=SONG
	music.volume_db=-14
	add_child(music)
	if profile.music and AudioServer.get_driver_name()!="Dummy": music.play()
	if profile.fullscreen: set_fullscreen(true)
	get_window().focus_exited.connect(lost_focus)
	get_window().min_size=Vector2i(768,432)
	change("title")

func sfx(key):
	if AudioServer.get_driver_name()=="Dummy" or not profile.effects or not clips.has(key): return
	var voice=voices[sound_index]
	sound_index=(sound_index+1)%voices.size()
	voice.stream=clips[key]
	voice.volume_db=-8 if key not in ["menu","step"] else -13
	voice.play()

func lost_focus():
	keys.clear()
	pending_jump=false
	if state=="play":
		change("paused")

func clear_inputs():
	keys.clear()
	pending_jump=false

func change(next: String, index:=0):
	clear_inputs()
	state=next
	selected=index
	actions.clear()
	pointer=false
	mouse_pos=Vector2(-1,-1)
	show_clock=0
	queue_redraw()

func start_level(i):
	assert(i>=0 and i<Rooms.ROOMS.size())
	hint=false
	old_best=profile.best(i)
	sim.load_room(i)
	slow_count=0
	particles.clear()
	flash=0
	profile.current=i
	profile.save()
	change("play")

func _physics_process(_dt):
	if state!="play":
		return
	if sim.message_time>0: sim.message_time-=1
	if profile.slow:
		slow_count=(slow_count+1)%4
		if slow_count==0:return
	var h=int(keys.has(KEY_D) or keys.has(KEY_RIGHT))-int(keys.has(KEY_A) or keys.has(KEY_LEFT))
	if controller and Input.get_connected_joypads().size():
		var axis=Input.get_joy_axis(Input.get_connected_joypads()[0],JOY_AXIS_LEFT_X)
		if absf(axis)>.45: h=signf(axis)
	sim.step(h,pending_jump)
	pending_jump=false
	consume_events()
	if sim.cleared:
		profile.finish(sim)
		change("won")

func consume_events():
	for item in sim.events:
		sfx(item)
		match item:
			"jump","land": spark(sim.pos,Color("b9e4ff"),6)
			"save","rewind":
				flash=.32
				particles.clear()
				clear_inputs()
			"shard":
				spark(sim.pos-Vector2(0,55),VIOLET,23)
				record_flash=1.3
			"on":
				for i in sim.lit.size():
					if sim.lit[i]:
						var p=sim.room.pads[i]
						spark(Vector2(p[0],p[1]-9),SKY if p.size()==2 else GOLD,8)
	sim.events.clear()

func _process(dt):
	show_clock+=dt
	if state!="paused" and not (state=="options" and return_to=="paused"):
		tick_effects(dt)
		record_flash=maxf(0,record_flash-dt)
	if state in ["title","play","ending"] or show_clock<.35:
		queue_redraw()

func set_fullscreen(on):
	profile.fullscreen=on
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if on else DisplayServer.WINDOW_MODE_WINDOWED)

func activate(action):
	if action=="": return
	if action not in ["retry","save","undo"]:sfx("menu")
	match action:
		"go": start_level(profile.current)
		"select": change("select",profile.current)
		"title": change("title")
		"exit": get_tree().quit()
		"options","guide":
			return_to=state
			change(action)
		"back": change(return_to)
		"next":
			if sim.number==15: change("ending")
			else: start_level(sim.number+1)
		"restart": start_level(sim.number)
		"resume": change("play")
		"pause": change("paused")
		"hint": hint=not hint
		"save": sim.commit()
		"undo": sim.undo()
		"retry": sim.retry()
		"wait": sim.begin()
		"music","effects","reduced","slow","fullscreen":
			profile.set(action,not profile.get(action))
			if action=="music":
				if profile.music and AudioServer.get_driver_name()!="Dummy": music.play()
				else: music.stop()
			if action=="fullscreen":set_fullscreen(profile.fullscreen)
			if action=="effects" and not profile.effects:
				for voice in voices:voice.stop()
			reduced=profile.reduced
			profile.save()
		_:
			if action.begins_with("room") and int(action.substr(4))<=profile.completed:
				start_level(int(action.substr(4)))
	consume_events()
	queue_redraw()

func point_at(pos):
	for i in actions.size():
		if actions[i][0].has_point(pos):
			return i
	return -1

func move_focus(step):
	if actions.is_empty(): return
	var count=actions.size()
	if state=="select" and absi(step)==4 and selected<16:
		var dest=selected+step
		if dest>15:dest=16
		if dest<0:dest=16
		if actions[dest][1]!="":
			selected=dest
			sfx("menu")
			queue_redraw()
			return
	for k in count:
		selected=posmod(selected+signi(step),count)
		if actions[selected][1]!="":break
	sfx("menu")
	queue_redraw()

func _input(event):
	if event is InputEventMouseMotion or event is InputEventMouseButton:
		mouse_pos=get_local_mouse_position()
		pointer=true
		var idx=point_at(mouse_pos)
		if idx>=0 and actions[idx][1]!="":
			if state!="play":selected=idx
			if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
				activate(actions[idx][1])
		queue_redraw()
		return
	var code=0
	var shift=false
	if event is InputEventKey:
		if event.echo or event.ctrl_pressed or event.meta_pressed or event.alt_pressed:return
		controller=false
		code=event.physical_keycode if event.physical_keycode else event.keycode
		shift=event.shift_pressed
	elif event is InputEventJoypadButton:
		controller=true
		code={JOY_BUTTON_A:KEY_SPACE,JOY_BUTTON_B:KEY_ESCAPE,JOY_BUTTON_X:KEY_E,JOY_BUTTON_Y:KEY_R,JOY_BUTTON_BACK:KEY_Z,JOY_BUTTON_LEFT_SHOULDER:KEY_H,JOY_BUTTON_START:KEY_ESCAPE,JOY_BUTTON_DPAD_LEFT:KEY_LEFT,JOY_BUTTON_DPAD_RIGHT:KEY_RIGHT,JOY_BUTTON_DPAD_UP:KEY_UP,JOY_BUTTON_DPAD_DOWN:KEY_DOWN}.get(event.button_index,0)
	elif event is InputEventJoypadMotion:
		if absf(event.axis_value)>.45: controller=true
		return
	else:return
	if not event.pressed:
		keys.erase(code)
		return
	pointer=false
	if code==KEY_F or code==KEY_F11:
		activate("fullscreen")
		return
	if code==KEY_M:
		activate("music")
		return
	if code in [KEY_ESCAPE,KEY_P]:
		match state:
			"play":activate("pause")
			"paused":activate("resume")
			"options","guide":activate("back")
			"select","ending","won":activate("title")
		return
	if state=="play":
		match code:
			KEY_A,KEY_D,KEY_LEFT,KEY_RIGHT:keys[code]=true
			KEY_SPACE,KEY_UP,KEY_W:pending_jump=true
			KEY_E:activate("save")
			KEY_Z,KEY_BACKSPACE:activate("undo")
			KEY_R:activate("restart" if shift else "retry")
			KEY_S,KEY_DOWN:activate("wait")
			KEY_H:activate("hint")
		return
	if code in [KEY_UP,KEY_W,KEY_DOWN,KEY_S,KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D]:
		var vertical=code in [KEY_UP,KEY_W,KEY_DOWN,KEY_S]
		var direction=-1 if code in [KEY_UP,KEY_W,KEY_A,KEY_LEFT] else 1
		move_focus(direction*(4 if state=="select" and vertical else 1))
	elif code in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE] and selected<actions.size():
		if state!="won" or show_clock>.24:activate(actions[selected][1])

func _draw():
	actions.clear()
	match state:
		"title":title()
		"select":catalog()
		"guide","options":info_page()
		"ending":ending()
		_:
			chamber()
			hud(hint)
			controls()
			if state in ["paused","won"]:
				actions.clear()
				overlay()
	if profile.failed:
		box(0,0,1280,23,Color("83172a"))
		label("Could not save progress. This session is temporary.",640,11,15,PAPER,1,1)

func active(rect:Rect2,action:String):
	var yes=action!="" and (rect.has_point(mouse_pos) if pointer else (state!="play" and actions.size()==selected))
	actions.append([rect,action])
	return yes

func button(x,y,w,title_text,action,primary=false,h=50):
	var on=active(Rect2(x,y,w,h),action)
	var highlight=on or (primary and pointer and selected==0)
	var shade=SKY if highlight else Color("0b2233eb")
	panel(x,y,w,h,shade,SKY if on else Color("385567"),7)
	label(title_text,x+20,y+h*.5,19,INK if highlight else PAPER,1,0,w-64)
	if on or primary:
		var col=INK if highlight else SKY
		beam(x+w-31,y+h*.5-6,x+w-24,y+h*.5,col,2.5)
		beam(x+w-31,y+h*.5+6,x+w-24,y+h*.5,col,2.5)

func wordmark(x,y,small=false):
	var s=0.54 if small else 1.0
	for i in 2:
		var left=x+i*22*s
		shape([left,y,left+21*s,y-23*s,left+36*s,y-23*s,left+15*s,y,left+29*s,y+23*s,left+14*s,y+23*s],SKY)
	if small:
		label("ECHO  PROTOCOL",x+46,y,22,PAPER,2)

func title():
	draw_texture_rect(TITLE,SCREEN,false)
	motes(SKY)
	wordmark(72,94)
	label("ECHO",67,182,92,PAPER,2)
	label("PROTOCOL",69,258,64,SKY,2)
	label("Ten seconds. Three echoes. One way out.",72,318,19,Color("c1d7e5"))
	var start_text="Continue  /  %02d"%(profile.current+1) if profile.completed>0 else "Start campaign"
	if profile.completed==16:start_text="Replay  /  %02d"%(profile.current+1)
	button(72,373,317,start_text,"go",true,54)
	button(72,438,317,"Chamber select","select",false,46)
	button(72,493,317,"How to play","guide",false,46)
	button(72,548,317,"Settings","options",false,46)
	button(72,603,317,"Quit","exit",false,46)
	gem(82,681,10,VIOLET,true)
	label("%02d / 16   SHARDS"%profile.gems(),104,681,14,DULL,1)
	label("%02d / 16   CLEARED"%profile.completed,260,681,14,DULL,1)

func dark_page(bg):
	draw_texture_rect(bg,SCREEN,false)
	box(0,0,1280,720,Color("020b16df"))
	wordmark(65,47,true)

func catalog():
	var sector=clampi(floori(selected/4.0),0,3)
	dark_page(BACKS[sector])
	label("Chamber select",62,110,42,PAPER,2)
	label("%02d / 16  CLEARED"%profile.completed,1197,116,16,SKY,1,2)
	for j in 4:
		var y=158+j*111
		label("0"+str(j+1),65,y+20,17,SECTOR_COLORS[j],1)
		label(Rooms.SECTORS[j],65,y+52,18,PAPER,1,0,180)
		for k in 4:
			var i=4*j+k
			var x=252+240*k
			var locked=i>profile.completed
			var on=active(Rect2(x,y,226,92),"" if locked else "room"+str(i))
			var col=SECTOR_COLORS[j]
			panel(x,y,226,92,Color("10334a") if on else Color("08192ae6"),col if on else Color("283f53"))
			if on:box(x,y+9,4,74,col)
			label("%02d"%(i+1),x+15,y+21,15,DULL if locked else col,1)
			if not locked:gem(x+201,y+21,10,VIOLET,profile.has_gem(i))
			label(Rooms.ROOMS[i].title,x+15,y+48,19,DULL if locked else PAPER,1,0,200)
			var subtitle="LOCKED" if locked else "BEST  %.2f s"%(profile.best(i)*Sim.DT) if profile.best(i)>0 else "READY"
			label(subtitle,x+15,y+73,13,DULL)
	button(65,626,185,"Back","title")
	label("Select a chamber to replay it. Records are saved locally.",1197,652,17,DULL,0,2)

func info_page():
	dark_page(BACKS[0])
	var options=state=="options"
	label("Settings" if options else "How to play",62,112,45,PAPER,2)
	if options:
		var properties=["music","effects","slow","reduced","fullscreen"]
		var descriptions=["Original ambient score","Movement, switches and countdown","Run the simulation at 75% speed. Echoes slow down too.","Disable flashes, trails and environmental particles.","Toggle with F or F11."]
		for i in properties.size():
			var prop=properties[i]
			var y=175+i*80
			var title_text=["Music","Sound effects","Timing assist","Reduced motion","Full screen"][i]
			button(68,y,356,title_text+"     "+("ON" if profile.get(prop) else "OFF"),prop)
			label(descriptions[i],464,y+25,18,DULL)
		label("ECHO PROTOCOL    /    Godot Engine 4.8    /    Original score and code    /    AI-assisted artwork",68,592,15,DULL)
	else:
		var guide=[
		["A  D    /    Arrows","Move. Space, W or Up jumps. Jump through platforms from below."],
		["S    /    Down","Start the 10-second clock without moving. Record a deliberate delay."],
		["E    /    Save echo","An early save holds your last pose. Timeline dots mark your echo’s first contacts."],
		["R    /    Retry","Retry with your echoes. Z removes the last one. Shift + R resets the chamber."],
		["Signals","Hold all cyan switches at the same time. Amber pulses expire even if you stay put."],
		["Fields","Lighting a switch opens its + field and closes its − field. Match bridge letters."],
		["Violet shards","Optional. Collect one on any attempt and finish the chamber to bank it."],
		["H    /    Hint","Toggle a solution hint. Esc pauses. The timer starts on your first action."]]
		for i in guide.size():
			var y=183+i*51
			label(guide[i][0],70,y,19,SKY if i!=6 else VIOLET,1)
			label(guide[i][1],322,y,18,PAPER,0,0,874)
			box(70,y+24,1128,1,Color("284054"))
		label("Gamepad   /   D-pad to navigate    A jump    X save    Y retry    Back undo    LB hint    Start pause",70,594,16,DULL)
	button(68,633,190,"Back","back",false,46)

func controls():
	var hints=[["A D","Move",""],["Space","Jump",""],["S","Wait","wait"],["E","Save","save"],["R","Retry","retry"],["Z","Undo","undo"],["H","Hide hint" if hint else "Hint","hint"],["Esc","Pause","pause"]]
	var joy=["Stick","A","Down","X","Y","Back","LB","Start"]
	for i in hints.size():
		var x=[28,196,385,529,672,816,960,1121][i]
		var s=joy[i] if controller else hints[i][0]
		var key_width=maxi(32,14+10*s.length())
		var on=active(Rect2(x-7,675,138,42),hints[i][2])
		var down=(i==0 and absf(sim.vel.x)>20) or (i==1 and not sim.grounded) or (i==6 and hint)
		panel(x,683,key_width,27,SKY if down or on else Color("132b3e"),SKY if i==3 or on else Color("426074"),4)
		label(s,x+key_width/2.0,696,15,INK if on or down else PAPER,1,1)
		label(hints[i][1],x+key_width+10,696,16,SKY if on else DULL,1)
	if record_flash>0:
		panel(534,83,212,39,INK,VIOLET)
		label("SHARD COLLECTED",640,102,15,VIOLET,1,1)

func overlay():
	box(0,0,1280,720,Color("020915bc"))
	panel(348,94,584,532,Color("071725fa"),Color("446075"),14)
	var paused=state=="paused"
	var win_title="Protocol complete" if sim.number==15 else "Chamber clear"
	label("CHAMBER %02d    /    %s"%[sim.number+1,sim.room.title.to_upper()],640,140,15,SKY,1,1)
	label("Paused" if paused else win_title,640,193,42,PAPER,2,1)
	if paused:
		label("Ten seconds per loop. Press H for a hint.",640,244,18,DULL,0,1)
		button(439,286,402,"Resume","resume",true)
		button(439,349,402,"Restart chamber","restart")
		button(439,412,402,"How to play","guide")
		button(439,475,402,"Settings","options")
		button(439,538,402,"Main menu","title")
	else:
		gem(507,254,14,VIOLET,sim.found)
		label("Shard collected" if sim.found else "Shard missed",536,254,18,VIOLET,1)
		label("1 echo" if sim.tapes.size()==1 else "%d echoes"%sim.tapes.size(),744,254,18,DULL,0,1)
		label("%.2f s    /    %d %s"%[sim.elapsed*Sim.DT,sim.tries,"attempt" if sim.tries==1 else "attempts"],640,297,21,PAPER,1,1)
		label("New best time" if not old_best or old_best>sim.elapsed else "Best time   %.2f s"%(old_best*Sim.DT),640,334,17,GOLD,1,1)
		button(439,388,402,"Finish campaign" if sim.number==15 else "Next chamber","next",true)
		button(439,453,402,"Replay chamber","restart")
		button(439,518,402,"Chamber select","select")

func ending():
	dark_page(BACKS[3])
	motes(VIOLET)
	label("16 / 16    •    SIGNAL RESTORED",640,169,18,SKY,1,1)
	label("Beyond the loop",640,245,65,PAPER,2,1)
	label("The door stays open. For the first time, the clock keeps going.",640,324,22,PAPER,0,1)
	gem(529,385,15,VIOLET,true)
	label("%02d / 16 shards recovered"%profile.gems(),558,385,19,VIOLET,1)
	button(455,461,370,"Chamber select","select",true)
	button(455,528,370,"Main menu","title")
