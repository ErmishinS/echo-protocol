extends SceneTree
const Main = preload("res://scenes/main.tscn")
var game
func _initialize():
	call_deferred("run")

func shot(tag):
	game.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	var folder=OS.get_environment("ECHO_SCREENSHOTS")
	if folder.is_empty():folder=ProjectSettings.globalize_path("user://screenshots")
	DirAccess.make_dir_recursive_absolute(folder)
	var out=folder.path_join(tag+".png")
	print("FRAME ",tag," status ",img.save_png(out))

func run():
	game=Main.instantiate()
	game.profile.persistent=false
	root.add_child(game)
	game.set_physics_process(false)
	root.focus_exited.disconnect(game.lost_focus)
	await shot("title")
	game.start_level(0)
	await shot("entry")
	for i in 84:game.sim.step(1 if i<71 else 0,false)
	game.sim.commit()
	await shot("saved")
	game.sim.retry()
	await shot("retry")
	for i in 130:game.sim.step(1,i==76)
	await shot("flight")
	game.activate("pause")
	await shot("pause")
	game.activate("guide")
	await shot("guide")
	game.profile.completed=16
	game.activate("select")
	await shot("select")
	for i in range(16):
		game.start_level(i)
		await shot("level%02d"%(i+1))
	game.hint=true
	await shot("hint")
	for i in 92:game.sim.step(-1 if i<74 else 0,false)
	game.sim.commit()
	for i in 386:game.sim.step(1 if i<63 else 0,false)
	for i in 166:game.sim.step(-1 if i<127 else 0,i==0)
	game.sim.commit()
	for i in 552:game.sim.step(1 if i<135 else 0,false)
	for i in 142:game.sim.step(1 if i<122 else 0,i==0)
	for i in 91:game.sim.step(-1 if i<74 else 0,false)
	game.sim.commit()
	for i in 614:game.sim.step(1 if i<100 or i>=552 else 0,i==552)
	game.hint=false
	await shot("final-echoes")
	for i in range(614,815):game.sim.step(1 if i<711 else 0,false)
	print("Final chamber replay cleared = ",game.sim.cleared)
	if not game.sim.cleared:
		quit(1)
		return
	game.profile.finish(game.sim)
	game.change("won")
	await shot("won")
	game.change("ending")
	await shot("ending")
	quit()
