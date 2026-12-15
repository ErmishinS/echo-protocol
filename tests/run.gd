extends SceneTree
const Sim = preload("res://scripts/simulation.gd")
const Plans = preload("res://tests/solutions.gd")
var errors := 0
var sim
var trace := false

func _initialize():
	trace = "--trace" in OS.get_cmdline_user_args()
	for i in Plans.PLANS.size():
		sim = Sim.new(i)
		var success := solve(Plans.PLANS[i])
		check(success,"Room %02d final position %s, plates %s, %d tapes" % [i+1,sim.pos,sim.lit,sim.tapes.size()])
		if success:
			print("CLEAR %02d  %-18s  %d echoes   %.2f s" % [i+1,sim.room.title,sim.tapes.size(),sim.tick*Sim.DT])
	for i in Plans.PLANS.size():
		sim = Sim.new(i)
		var ok := solve(Plans.PLANS[i], Plans.DETOURS[i])
		check(ok and sim.found, "Shard %02d" % (i+1))
		if sim.found and ok:
			print("SHARD %02d collected and chamber cleared" % (i+1))
	regression()
	print("FAILURES ",errors)
	quit(1 if errors else 0)

func check(ok: bool, why: String):
	if not ok:
		print("FAILED ",why)
		errors += 1

func execute(cmd: String):
	var is_jump := cmd.begins_with("j") or cmd == "u"
	if cmd[0] in ["w","t"]:
		var ticks := roundi(cmd.substr(1).to_float()*Sim.HZ)
		if cmd[0] == "t":
			ticks -= sim.tick
		for n in maxi(0,ticks):
			sim.step(0,false,true)
	elif cmd == "u":
		for n in 103:
			sim.step(0,n==0)
	else:
		var dest := cmd.trim_prefix("j").to_int()
		var sign_x := signi(dest-roundi(sim.pos.x))
		for n in 840:
			if sim.cleared or (n>0 and not sim.running):
				break
			var dx: float = (dest-sim.pos.x)*sign_x
			var brake := 16 if sim.grounded else 28
			if dx <= brake and n>0:
				break
			sim.step(sign_x,is_jump and n==0)
		for n in 94:
			if sim.cleared or not sim.running or (sim.grounded and absf(sim.vel.x)<1):
				break
			sim.step(0,false)
	if trace:
		print("%2d | %5s  %.2f  %s  %s" % [sim.number+1,cmd,sim.tick*Sim.DT,sim.pos,sim.lit])

func solve(plan: Array, detour: Array=[]) -> bool:
	for i in plan.size():
		if detour and i==detour[0]:
			for cmd in detour[1].split(" "):
				execute(cmd)
			sim.retry()
		for cmd in plan[i].split(" "):
			execute(cmd)
			if sim.cleared:
				return i==plan.size()-1
		if i < plan.size()-1:
			sim.commit()
			if sim.tapes.size() != i+1:
				return false
	return sim.cleared

func regression():
	sim = Sim.new()
	for k in 50: sim.step(0,false)
	check(sim.tick==0,"First movement starts clock")
	execute("321")
	var at = sim.tick
	sim.commit()
	for k in at: sim.step(0,false,true)
	check(sim.lit[0] and sim.unlocked and sim.tick==at,"Echo presses switch")
	execute("t9.7")
	check(sim.lit[0],"Frozen tail of recording")
	execute("w0.3")
	check(sim.tick==0 and sim.tapes.size()==1 and not sim.running,"Timeout retains full set")
	sim.undo()
	check(sim.tapes.is_empty() and not sim.lit[0],"Undo last take")
	sim.step(0,true)
	sim.commit()
	check(sim.running and sim.tapes.is_empty(),"Cannot freeze in midair")
	sim.retry()
	execute("321")
	execute("t10")
	check(not sim.running and sim.tapes.size()==1,"Automatic capture")
	sim.load_room(6)
	execute("344")
	execute("w3.2")
	check(not sim.lit[0],"Pulse expires under a stationary runner")
	execute("180")
	execute("344")
	check(sim.lit[0],"Pulse can retrigger after departure")
	sim.load_room(8)
	execute("130")
	sim.commit()
	execute("1080")
	check(sim.pos.x < 631 and sim.lit[0],"An early echo closes the inverse wall")
	# A recorded pause must let the next runner cross before the signal fires.
	sim.load_room(8)
	execute("t1.4")
	execute("130")
	sim.commit()
	check(sim.tapes.size() == 1 and sim.tick == 0 and sim.pos.x == sim.room.spawn, "Delayed take resets to spawn")
	execute("683")
	check(sim.pos.x > 631 and not sim.lit[0], "Cross while the delayed field is open")
	execute("t2.2")
	check(sim.lit[0] and sim.pos.x > 631, "The inverse field closes behind the runner")
	sim.load_room(5)
	execute("1000")
	check(sim.pos.x < 387,"Ordinary field blocks travel")
