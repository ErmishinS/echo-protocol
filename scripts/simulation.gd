extends RefCounted
## Fixed-step game model, independent of input devices, audio, graphics and save files.
## Tape samples are (x, feet_y, signed animation frame + 1, grounded).
const HZ = 120
const DT = 1.0 / HZ
const LIMIT = HZ * 10
const FLOOR_Y = 550.0
const SPEED = 378.0
const CATALOG = preload("res://scripts/chambers.gd")
var room: Dictionary
var number: int
var pos: Vector2
var vel: Vector2
var face: int
var phase: float
var grounded: bool
var riding: bool
var jump_buffer: int
var grace: int
var land: int
var lift_y: float
var lift_charge: int
var tick: int
var running: bool
var cleared: bool
var elapsed: int
var tries: int
var found: bool
var tapes: Array[PackedVector4Array] = []
var cues: Array = [] # First contact ticks by plate for each immutable tape.
var tape: PackedVector4Array
var lit: Array[bool] = []
var occupied: Array[bool] = []
var pulse: Array[int] = []
var unlocked: bool
var door: float
var events: Array[String] = []
var message := ""
var message_time := 0

func _init(index: int = 0):
	load_room(index)

func load_room(index: int):
	number = index
	room = CATALOG.ROOMS[index]
	tapes.clear()
	cues.clear()
	elapsed = 0
	tries = 0
	found = false
	rewind()

func rewind():
	pos = Vector2(room.spawn, FLOOR_Y)
	vel = Vector2.ZERO
	face = 1 if room.pads[0][0] > pos.x else -1
	phase = 0
	grounded = true
	riding = false
	grace = 11
	land = 0
	jump_buffer = 0
	lift_y = FLOOR_Y
	lift_charge = 0
	tick = 0
	running = false
	cleared = false
	lit.resize(room.pads.size())
	occupied.resize(room.pads.size())
	pulse.resize(room.pads.size())
	lit.fill(false)
	occupied.fill(false)
	pulse.fill(0)
	unlocked = false
	door = 0
	tape = PackedVector4Array([pose()])
	events.clear()
	message_time = 0

func alert(s: String, ticks: int = 165):
	message = s
	message_time = ticks

func begin():
	if not running and not cleared:
		running = true
		message_time = 0
		tries += 1

func retry():
	rewind()
	events.append("rewind")
	alert("Loop reset. Your recordings are intact." if tapes.size() else "Ready. Move to try again.")

func undo():
	if tapes.is_empty():
		alert("No echoes to remove.")
		return
	tapes.pop_back()
	cues.pop_back()
	rewind()
	events.append("rewind")
	alert("Last echo erased.")

func commit(automatic := false):
	if cleared:
		return
	if tapes.size() >= room.slots:
		if automatic:
			retry()
			alert("Out of time. Your echoes are ready for another attempt.")
		else:
			alert("No echo slots here. Race the pulse." if room.slots == 0 else "All slots in use. Z removes the last echo.")
		return
	if not running or tick == 0:
		alert("Move or press S to start recording.")
		return
	if not grounded and not automatic:
		alert("Land before saving your echo.", 70)
		return
	if grounded:
		tape[tick] = Vector4(pos.x, pos.y, face, 1)
	var markers: Array = []
	for i in room.pads.size():
		for t in tape.size():
			if on_pad(tape[t],room.pads[i]):
				markers.append(Vector2i(t,i))
				break
	cues.append(markers)
	tapes.append(tape)
	rewind()
	events.append("save")
	if automatic:
		alert("Ten seconds elapsed. Move to replay your echo.")

func pose() -> Vector4:
	var frame := 0
	if not grounded:
		frame = 24 + clampi(int((vel.y + 815) / 260.0), 0, 5)
	elif land > 0:
		frame = 30 if land > 6 else 31
	elif absf(vel.x) > 30:
		frame = 8 + int(phase * 16 / TAU) % 16
	else:
		frame = int(tick / 13.0) % 8
	return Vector4(pos.x, pos.y, (frame + 1) * face, int(grounded))

func echo_at(i: int, offset := 0) -> Vector4:
	var history := tapes[i]
	return history[clampi(tick + offset, 0, history.size() - 1)]

static func on_pad(sample: Vector4, pad: Array) -> bool:
	return sample.w == 1 and absf(sample.x - pad[0]) <= 63 and absf(sample.y - pad[1]) < 2

func planned(i: int) -> bool:
	for history in tapes:
		if on_pad(history[-1], room.pads[i]):
			return true
	return false

func wall_closed(w: Array) -> bool:
	return lit[w[1]] == w[2]

func _lift():
	if not room.has("lift"):
		return
	var spec: Array = room.lift
	var old := lift_y
	lift_charge = mini(304, lift_charge + 1) if lit[spec[3]] else 0
	var t := clampf((lift_charge * DT - 1.15) / 1.38, 0.0, 1.0)
	lift_y = minf(old + 260 * DT, lerpf(FLOOR_Y, spec[2], smoothstep(0.0,1.0,t)))
	if riding:
		pos.y += lift_y - old
	if lift_charge == 138:
		events.append("lift")

func _move(axis: int, jump: bool):
	var old_lift := lift_y
	_lift()
	var was_grounded := grounded
	grace = 11 if grounded else grace - 1
	jump_buffer = 17 if jump else jump_buffer - 1
	if jump_buffer > 0 and grace > 0:
		vel.y = -815
		grace = 0
		jump_buffer = 0
		grounded = false
		riding = false
		events.append("jump")
	land = maxi(0, land - 1)
	var accel := 3300 if grounded else 2670
	if axis == 0:
		accel = 4400 if grounded else 2380
	else:
		face = axis
	vel.x = move_toward(vel.x, axis * SPEED, accel * DT)
	var old_x := pos.x
	pos.x = clampf(pos.x + vel.x * DT, 23.0, 1257.0)
	for w in room.get("walls", []):
		if not wall_closed(w):
			continue
		# A closing field never changes a previously recorded position.
		if old_x < w[0] and pos.x > w[0] - 17:
			pos.x = w[0] - 17
			vel.x = 0
		elif old_x >= w[0] and pos.x < w[0] + 17:
			pos.x = w[0] + 17
			vel.x = 0
	if pos.x == 23 or pos.x == 1257:
		vel.x = 0
	var old_y := pos.y
	vel.y += 2110.0 * DT
	pos.y += vel.y * DT
	if pos.y < 111:
		pos.y = 111
		vel.y = 0
	grounded = false
	riding = false
	if vel.y < 0:
		return
	var top := FLOOR_Y
	for ledge in room.platforms:
		if ledge.size() > 3 and not lit[ledge[3]]:
			continue
		if pos.x >= ledge[0]-8 and pos.x <= ledge[0]+ledge[2]+8 and old_y <= ledge[1]+0.01 and pos.y >= ledge[1]:
			top = minf(top, ledge[1])
	if room.has("lift"):
		var l: Array = room.lift
		if pos.x >= l[0]-6 and pos.x <= l[0]+l[1]+6 and old_y <= maxf(old_lift,lift_y)+0.02 and pos.y >= lift_y-0.001 and lift_y <= top:
			top = lift_y
			riding = true
	if pos.y + 0.001 >= top:
		if not was_grounded and vel.y > 160:
			land = 12
			events.append("land")
		pos.y = top
		vel.y = 0
		grounded = true
		var stride := int(phase / PI)
		phase += absf(vel.x)*DT/24.5
		if int(phase / PI) != stride:
			events.append("step")

func _circuits():
	for i in room.pads.size():
		var pad: Array = room.pads[i]
		var contact := on_pad(tape[-1], pad)
		for k in tapes.size():
			contact = contact or on_pad(echo_at(k), pad)
		var before := lit[i]
		if pad.size() == 3:
			pulse[i] = roundi(pad[2]*HZ) if contact and not occupied[i] else maxi(0,pulse[i]-1)
			lit[i] = pulse[i] > 0
		else:
			lit[i] = contact
		occupied[i] = contact
		if lit[i] != before:
			events.append("on" if lit[i] else "off")
	unlocked = not lit.has(false)
	door = move_toward(door, 1.0 if unlocked else 0.0, DT * 3.6)

func step(axis: int, jump: bool, wait := false):
	if cleared:
		return
	if axis or jump or wait:
		begin()
	if not running:
		return
	tick += 1
	elapsed += 1
	_move(axis, jump)
	tape.append(pose())
	_circuits()
	if not found and absf(pos.x-room.shard[0])<38 and absf(pos.y-49-room.shard[1])<59:
		found = true
		events.append("shard")
	if grounded and pos.y == room.exit[1] and absf(pos.x - room.exit[0]) <= 53 and unlocked and door > 0.65:
		cleared = true
		running = false
		events.append("win")
	elif tick >= LIMIT:
		commit(true)
	elif tick >= 840 and tick % 120 == 0:
		events.append("tick")
