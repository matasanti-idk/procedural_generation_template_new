extends Node

var data
var ssdata
var debug_prints: bool = true
const SAVE_PATH = "user://file.data"
const SECCURITY_PATH = "user://file_security.data"


func _ready() -> void:
	LOAD_FROM_FILE_DIC(SAVE_PATH, data, Globaldata.save_data)
	Globaldata.dat += 2
	Globaldata.tsv += 1
	_continue()
	Globaldata.check_tsv()
#
func debugger_print(message, color = "white", message_2 = null, color_2 = "white") -> void:
	if debug_prints == false:
		return
	if message_2 == null:
		print_rich("[color=", color ,"]", message,"[/color]")
	else:
		print_rich("[color=", color ,"]", message,": [/color]","[color=", color_2 ,"]", message_2, "[/color]")

func save_to_file():
	
	data = Globaldata.save_data
	SSF_WRITE(false)
	ACTION_FILE(SAVE_PATH,data,false,true,true)




func LOAD_FROM_FILE_DIC(PATH, _data,global_dictionary):
	_data = ACTION_FILE(PATH, null, true, false, false, true)
	if not _data is Dictionary:
		debugger_print("No valid save dictionary to load yet.", "yellow")
		return
	LOAD_DIC(_data,global_dictionary ) 
	debugger_print("Loaded successfully!", "green")
	debugger_print(Globaldata.save_data)





func _continue():
	if not Globaldata.save_data.is_empty():
			debugger_print("player data found", "green")
			Globaldata.tsv += 1
	else:
		debugger_print("they cannot continue", "red")




func FORCE_RESET(PATH):
	SSF_CHECK()
	Globaldata.security_force_reset = true
	SSF_WRITE(true)
	ACTION_FILE(PATH, null, false, true, false, false)
	debugger_print("deleted file", "red", data)
	debugger_print("file was reset to null successfully", "green", data)
	debugger_print("updated file successfully to", "green", ProjectSettings.globalize_path(SAVE_PATH))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))


func SSF_CHECK():
	ssdata = ACTION_FILE(SECCURITY_PATH, null, true, false, true, false)
	if not ssdata is Dictionary:
		return
	if ssdata.has("Force_reset"):
		Globaldata.security_force_reset = ssdata.get("Force_reset")




func SSF_WRITE(FR: bool):
	ssdata = {"Force_reset": FR,}
	ACTION_FILE(SECCURITY_PATH, ssdata, false, true)
	debugger_print(ssdata)


func ACTION_FILE(PATH, _data, Read = false, Write = false, dictionary = false, check = false):
	
	if check:
		if not FileAccess.file_exists(PATH):#check for any data in file
			debugger_print("No file found", "red")
			SSF_CHECK()
			return
	if Write:
		if dictionary and not (_data is Dictionary):
			debugger_print(_data, "white", "is not dictionary")
			FORCE_RESET(PATH)
			return ERR_BUG
		var file = FileAccess.open(PATH, FileAccess.WRITE)
		if file:
			FILE_WRITE(file,_data)
			debugger_print("Saved successfully to", "green", ProjectSettings.globalize_path(PATH))
			debugger_print("information saved", "green", _data)
		else:
			debugger_print("Save Failed: Could not open file path.", "red")
	if Read:
		var file = FileAccess.open(PATH, FileAccess.READ)
		if not file:
			return ERR_BUG
		var a = file.get_var()
		file.close()
		if dictionary and not (a is Dictionary):
			debugger_print(a, "white", "is not dictionary")
			return null
		return a




func FILE_WRITE(file, _data):
		file.store_var(_data)
		file.flush()
		file.close()

func LOAD_DIC(dictionary: Dictionary ,global_script):
	for i in dictionary:
		if global_script.has(i):
			global_script[i] = dictionary[i]
