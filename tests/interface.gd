extends SceneTree
const Main = preload("res://scenes/main.tscn")
const Profile = preload("res://scripts/profile.gd")
var game
var errors:=0

func _initialize():
	call_deferred("run")

func check(valid,detail):
	if not valid:
		errors+=1
		print("FAILED ",detail)
	else: print("PASS ",detail)

func key(code, down=true):
	var e=InputEventKey.new()
	e.physical_keycode=code
	e.pressed=down
	game._input(e)

func press(code):
	key(code)
	key(code,false)

func ticks(n):
	for t in n:game._physics_process(1.0/120)

func run():
	game=Main.instantiate()
	var temp="user://ep-test-"+str(Time.get_ticks_usec())+".cfg"
	game.profile.path=temp
	root.add_child(game)
	game.set_physics_process(false)
	await process_frame
	await process_frame
	check(game.state=="title" and game.actions.size()==5,"Boot and menu")
	press(KEY_DOWN)
	press(KEY_ENTER)
	await process_frame
	await process_frame
	check(game.state=="select" and game.actions.size()==17 and game.actions[1][1]=="","Locked selection")
	press(KEY_ESCAPE)
	await process_frame
	await process_frame
	press(KEY_SPACE)
	check(game.state=="play" and game.sim.number==0 and not game.sim.running,"Keyboard start")
	check(game.echo_capacity() == "0/1 SAVED", "Empty slot on chamber entry")
	key(KEY_D)
	ticks(71)
	key(KEY_D,false)
	ticks(12)
	check(game.sim.lit[0],"Step on A with D")
	press(KEY_E)
	check(game.sim.tapes.size()==1 and not game.sim.running,"Keyboard echo")
	check(game.echo_capacity() == "1/1 SAVED", "Full slot after saving on A")
	press(KEY_R)
	check(game.echo_capacity() == "1/1 SAVED", "Retry retains the saved count")
	key(KEY_D)
	ticks(76)
	game.lost_focus()
	ticks(300)
	check(game.sim.tick==76 and game.state=="paused" and game.keys.size()==0,"Auto-pause and release input")
	press(KEY_ESCAPE)
	key(KEY_D)
	press(KEY_SPACE)
	ticks(96)
	press(KEY_SPACE)
	ticks(190)
	check(game.state=="won" and game.profile.completed==1 and game.profile.current==1,"Clear, record, unlock")
	game.activate("next")
	press(KEY_H)
	press(KEY_S)
	ticks(130)
	check(game.hint and game.sim.tick==130 and game.sim.pos.x==356,"Hint and stationary recording")
	press(KEY_R)
	check(game.sim.tick==0,"Retry")
	game.activate("slow")
	game.activate("reduced")
	ticks(4)
	press(KEY_S)
	ticks(120)
	check(game.sim.tick==90 and game.reduced,"Assist and motion options")
	var reload_test=Profile.new()
	reload_test.path=temp
	reload_test.read_save()
	check(not game.profile.failed and reload_test.current==1 and reload_test.completed==1 and reload_test.best(0)>0 and reload_test.slow and reload_test.reduced,"Progress and settings round trip")
	check(game.clips.size()==12 and game.music.stream.get_length()>39,"Audio assets available")
	check(game.sim.room.slots==1,"Chamber 2")
	game.start_level(0)
	key(KEY_D)
	ticks(96) # 90 simulation ticks per second with timing assist.
	key(KEY_D,false)
	ticks(16)
	press(KEY_E)
	check(game.echo_capacity() == "1/1 SAVED", "Saving with timing assist")
	press(KEY_Z)
	check(game.echo_capacity() == "0/1 SAVED" and game.sim.cues.is_empty(), "Undo clears count and contact dots")
	game.start_level(6)
	press(KEY_S)
	ticks(32)
	press(KEY_E)
	check(game.echo_capacity() == "NO SLOTS" and game.sim.running, "Zero slots rejects a save without rewinding")
	game.start_level(15)
	check(game.echo_capacity() == "0/3 SAVED", "Capacity refreshes for the final chamber")
	# Start a fresh chamber on normal speed, detour to the shard and retry.
	var shard_temp = temp + ".shard"
	game.profile = Profile.new()
	game.profile.path = shard_temp
	game.start_level(0)
	key(KEY_D)
	ticks(76)
	press(KEY_SPACE)
	ticks(93)
	key(KEY_D,false)
	ticks(20)
	press(KEY_SPACE)
	ticks(105)
	check(game.sim.found and not game.profile.has_gem(0), "A shard stays provisional until clear")
	press(KEY_R)
	check(game.sim.found and game.sim.tick == 0, "Retry keeps the provisional shard")
	key(KEY_D)
	ticks(71)
	key(KEY_D,false)
	ticks(12)
	press(KEY_E)
	key(KEY_D)
	ticks(76)
	press(KEY_SPACE)
	ticks(96)
	press(KEY_SPACE)
	ticks(190)
	key(KEY_D,false)
	var saved = Profile.new()
	saved.path = shard_temp
	saved.read_save()
	check(game.state == "won" and saved.has_gem(0) and saved.completed == 1, "Clear banks the retried shard on disk")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(shard_temp))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(temp))
	print("INTERFACE FAILURES ",errors)
	quit(1 if errors else 0)
