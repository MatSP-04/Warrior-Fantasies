extends ColorRect

const BASE_SPEED := 100.0
const SPEED_UP_MULTIPLIER := 10.0
const LINE_TIME := 0.3
const TITLE_COLOR := Color.RED

var section: Array = []
var section_next: bool = true
var section_timer: float = 0.0
var line_timer: float = 0.0
var started: bool = false
var finished: bool = false
var speed_up: bool = false


@onready var container: Control = $CreditsContainer
@onready var line_template: Label = $CreditsContainer/Line
var lines: Array = []


var credits = [
	[
		"A game by Awesome Game Company"
	],[
		"CS 291 Game Programming",
		"",
		"Matthew Sanchez",
		""

	],[
		"GODOT",
		"",
		"REALLY COOL"
	],[
		"Music",
		"",
		"TIME FOR ADVENTURE"

	],[
		"Tools used",
		"",
		"Developed with Godot Engine",
		"",
		"https://godotengine.org/license",
		"",

	]
]

func _ready():
	# Ensure template exists
	if line_template == null:
		push_error("Line template not found!")
		return
	line_template.visible = false
	print("Credits ready!")
	if line_template == null:
		push_error("Line template not found! Check the path.")
	else:
		line_template.visible = false
		print("Line template found!")
	

func _process(delta: float):
	print("Scrolling... delta =", delta)
	var scroll_amount: float = BASE_SPEED * delta
	if speed_up:
		scroll_amount *= SPEED_UP_MULTIPLIER

	# Handle section timing
	if section_next:
		section_timer += delta * (SPEED_UP_MULTIPLIER if speed_up else 1.0)
		if section_timer >= 2.0 and credits.size() > 0:
			section_timer = 0.0
			started = true
			section = credits.pop_front()
			add_line()
	else:
		line_timer += delta * (SPEED_UP_MULTIPLIER if speed_up else 1.0)
		if line_timer >= LINE_TIME and section.size() > 0:
			line_timer = 0.0
			add_line()

	# Move lines upward
	for i in range(lines.size() - 1, -1, -1):
		var l: Label = lines[i]
		l.position.y -= scroll_amount
		var lh: float = l.get_minimum_size().y
		if l.position.y + lh < 0:
			l.queue_free()
			lines.remove_at(i)

	if lines.size() == 0 and started:
		finish()

func add_line():
	if section.size() == 0:
		section_next = true
		return

	var new_line: Label = line_template.duplicate() as Label
	new_line.visible = true
	new_line.text = section.pop_front()

	# Make sure the anchors are top-left
	new_line.anchor_left = 0
	new_line.anchor_top = 0
	new_line.anchor_right = 0
	new_line.anchor_bottom = 0

	# Position below last line or at bottom of viewport
	var spawn_y: float = get_viewport_rect().size.y + 20.0
	if lines.size() > 0:
		var last_line: Label = lines.back()
		spawn_y = last_line.position.y + last_line.get_minimum_size().y + 10.0

	new_line.position = Vector2(50, spawn_y)  # x=50 for horizontal padding

	container.add_child(new_line)
	lines.append(new_line)
	section_next = section.size() == 0

	print("Added line:", new_line.text, " at y=", spawn_y)


func finish():
	if not finished:
		finished = true
		print("Credits finished. Returning to menu...")
		get_tree().change_scene_to_file("res://scenes/mainmenu.tscn")

func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		finish()
	elif event.is_action_pressed("ui_down") and not event.is_echo():
		speed_up = true
	elif event.is_action_released("ui_down") and not event.is_echo():
		speed_up = false
