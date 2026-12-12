extends RefCounted
## Only completed runs update records. Launching a chamber also updates Continue.
var path := "user://progress.cfg"
const COUNT = 16
var records = ConfigFile.new()
var persistent := true
var failed := false
var current := 0
var completed := 0
var music := true
var effects := true
var reduced := false
var slow := false
var fullscreen := false

func read_save():
	if not persistent or not FileAccess.file_exists(path):
		return
	if records.load(path) != OK:
		failed = true
		persistent = false
		return
	completed = clampi(int(records.get_value("run","completed",0)),0,COUNT)
	current = clampi(int(records.get_value("run","current",0)),0,mini(COUNT-1,completed))
	for k in ["music","effects","reduced","slow","fullscreen"]:
		set(k,bool(records.get_value("settings",k,get(k))))

func save():
	if not persistent:
		return
	records.set_value("run","completed",completed)
	records.set_value("run","current",current)
	for k in ["music","effects","reduced","slow","fullscreen"]:
		records.set_value("settings",k,get(k))
	var tmp=path+".temp"
	if records.save(tmp)!=OK or DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp),ProjectSettings.globalize_path(path))!=OK:
		failed=true

func best(i):
	return int(records.get_value("times",str(i),0))

func has_gem(i):
	return records.get_value("gems",str(i),false)

func gems():
	var n=0
	for i in COUNT:
		if has_gem(i): n+=1
	return n

func finish(sim):
	var i=sim.number
	completed=maxi(completed,i+1)
	current=mini(COUNT-1,i+1)
	if sim.found:
		records.set_value("gems",str(i),true)
	if best(i)==0 or sim.elapsed<best(i):
		records.set_value("times",str(i),sim.elapsed)
	save()
