extends Node


var land_cords_x = []
var land_cords_y = []
#region temparery data
var can_they_continue: bool = false
var did_they_continue: bool = false
var tsv: int = 0
var dat: int = 0
var dat_int_pass: int = 2# for ever dat you use to check you what if you file have espesfic data add 1 + number
var file_warning: bool = false
var security_force_reset: bool = false
var cells_set: int = 0
var cells_water_set: int = 0
var cells_sand_set: int = 0
var cells_land_set: int = 0
var did_loading_finished: bool = false
#endregion

#region permanent_data
var seeds_list = []
#endregion
var save_data = {
	1 : seeds_list
}


func _ready() -> void:
	start_notes()
	dat_check()




func check_tsv():
	if tsv != 2 :
		FileData.debugger_print("security force rest", "white", security_force_reset)
		FileData.debugger_print("[color=red]ERROR accured during 2 step verifacation of seed in TSV check file data system unless file was forced reseted[/color]")
		FileData.debugger_print("tsv", "white", tsv)
	else:
		FileData.debugger_print("[color=green]Passed TSV verifacation[/color]")
		can_they_continue = true



func dat_check():
	if security_force_reset:
		FileData.debugger_print("[color=green]Passed DAT verifacation[/color]")
		FileData.debugger_print("[color=green]Passed Force Reset verifacation[/color]")
	if dat != dat_int_pass:
		file_warning = true
	FileData.debugger_print("[color=green]Passed DAT verifacation[/color]")
func start_notes():
	FileData.debugger_print("#-------------------------------------------------------------------------------------------------------------------------------------------")
	FileData.debugger_print("Hello, this is a template for Procedural Map Generation (MIT License).")
	FileData.debugger_print("In this template, there are pre-made features like a save file system, world generation, documentation, templates for expansions, and data warnings.")
	FileData.debugger_print("All buttons that change scenes use readable text, which is recommended to switch to their UID if you change the folder location.")
	FileData.debugger_print("It is highly recommended to check out the code to see the expansion templates provided, as well as the possible risks of not doing it properly.")
	FileData.debugger_print('To access more information about the features provided and how they work, you can click on "notes".')
	FileData.debugger_print("This template is provided as bare-bones for user customization, with higher quality code than most tutorials.")
	FileData.debugger_print('If you ever get stuck, a basic force close feature is included; press "Ctrl + Windows + Shift + Esc".')
	FileData.debugger_print('Enjoy!! (To turn these comments off at the start of the program, go to "globaldata.gd" and remove "start_notes()" inside "_ready()". \n To turn off all print statements in the terminal, go to "file_data.gd" and set "debug_prints" to false.) ;)')
	FileData.debugger_print("NOTE: (The current version, v01.00.04, does not have proper documentation; it is being added at the moment. Sorry for the inconvenience.) :(")
	FileData.debugger_print("#-------------------------------------------------------------------------------------------------------------------------------------------")
	FileData.debugger_print("")
