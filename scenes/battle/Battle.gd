extends Control
signal act
var player: Node = null
var current_acting_character = null

# Expanded character system to support party members
var characters = {
	"player1": {"progress": 0.0, "speed": 3.0, "type": "party", "name": "Hero", "max_health": 100, "current_health": 100},
	"player2": {"progress": 0.0, "speed": 2.5, "type": "party", "name": "Mage", "max_health": 80, "current_health": 80},
	"player3": {"progress": 0.0, "speed": 4.0, "type": "party", "name": "Rogue", "max_health": 90, "current_health": 90},
	"enemy": {"progress": 0.0, "speed": 9.0, "type": "enemy", "name": "Wild Enemy", "max_health": 200, "current_health": 200}
}

func _ready():
	var action_timer = Timer.new()
	setup_ui_elements()
	setup_timer(action_timer)
	initialize_characters()
	
	$Textbox.hide()
	$ActionsPanel.hide()
	hide_all_act_buttons()
	display_text("Wild Enemy appears!")

func setup_ui_elements():
	
	$Player/Action.min_value = 10
	$Player/Action.max_value = 100
	$Player/Action.value = 0
	$Player/Health.max_value = characters["player1"]["max_health"]
	$Player/Health.value = characters["player1"]["current_health"]
	
	if has_node("Player2"):
		$Player2/Action.min_value = 10
		$Player2/Action.max_value = 100
		$Player2/Action.value = 0
		$Player2/Health.max_value = characters["player2"]["max_health"]
		$Player2/Health.value = characters["player2"]["current_health"]
	
	if has_node("Player3"):
		$Player3/Action.min_value = 10
		$Player3/Action.max_value = 100
		$Player3/Action.value = 0
		$Player3/Health.max_value = characters["player3"]["max_health"]
		$Player3/Health.value = characters["player3"]["current_health"]
	
	# Setup Enemy
	$EnemyStack/Enemy/Health.value = characters["enemy"]["current_health"]
	$EnemyStack/Enemy/Action.min_value = 14
	$EnemyStack/Enemy/Action.max_value = 100
	$EnemyStack/Enemy/Action.value = 0

func setup_timer(action_timer):
	action_timer.wait_time = 0.2 
	action_timer.autostart = true
	action_timer.timeout.connect(_on_timer_timeout)
	add_child(action_timer)

func initialize_characters():
	# Set initial health values
	for char_name in characters:
		var char_data = characters[char_name]
		char_data["current_health"] = char_data["max_health"]

func hide_all_act_buttons():
	$Player/ActButton.hide()
	if has_node("Player2"):
		$Player2/ActButton.hide()
	if has_node("Player3"):
		$Player3/ActButton.hide()

func _on_timer_timeout():
	for character_name in characters:
		var char_data = characters[character_name]
		
		# Skip if character is defeated
		if char_data["current_health"] <= 0:
			continue
			
		char_data.progress += char_data.speed
		
		# Update UI progress bars
		update_character_ui(character_name, char_data)
		
		# Check if character can act
		if char_data.progress >= 100.0:
			handle_character_ready(character_name, char_data)

func update_character_ui(character_name: String, char_data: Dictionary):
	match character_name:
		"player1":
			$Player/Action.value = char_data.progress
		"player2":
			if has_node("Player2"):
				$Player2/Action.value = char_data.progress
		"player3":
			if has_node("Player3"):
				$Player3/Action.value = char_data.progress
		"enemy":
			$EnemyStack/Enemy/Action.value = char_data.progress

func handle_character_ready(character_name: String, char_data: Dictionary):
	if char_data["type"] == "party":
		show_character_act_button(character_name)
		current_acting_character = character_name
	elif char_data["type"] == "enemy":
		enemy_attack()
		reset_character_progress(character_name)

func show_character_act_button(character_name: String):
	match character_name:
		"player1":
			$Player/ActButton.show()
		"player2":
			if has_node("Player2"):
				$Player2/ActButton.show()
		"player3":
			if has_node("Player3"):
				$Player3/ActButton.show()

func hide_character_act_button(character_name: String):
	match character_name:
		"player1":
			$Player/ActButton.hide()
		"player2":
			if has_node("Player2"):
				$Player2/ActButton.hide()
		"player3":
			if has_node("Player3"):
				$Player3/ActButton.hide()

func reset_character_progress(character_name: String):
	characters[character_name]["progress"] = 0.0
	match character_name:
		"player1":
			$Player/Action.value = 0.0
		"player2":
			if has_node("Player2"):
				$Player2/Action.value = 0.0
		"player3":
			if has_node("Player3"):
				$Player3/Action.value = 0.0
		"enemy":
			$EnemyStack/Enemy/Action.value = 0.0

func enemy_attack():
	var random_int = randi_range(1,3)
	var target = get_random_alive_party_member()
	
	if target == null:
		return # No alive party members
	
	if random_int == 3:
		clear_text()
		damage_character(target, 15)
		display_text("Enemy attacks " + characters[target]["name"] + "!")
	else:
		clear_text()
		display_text("Enemy attacks " + characters[target]["name"] + "!")
		await get_tree().create_timer(0.75).timeout
		display_text("It missed!")

func get_random_alive_party_member():
	var alive_members = []
	for char_name in characters:
		if characters[char_name]["type"] == "party" and characters[char_name]["current_health"] > 0:
			alive_members.append(char_name)
	
	if alive_members.size() > 0:
		return alive_members[randi() % alive_members.size()]
	return null

func damage_character(character_name: String, damage: int):
	characters[character_name]["current_health"] -= damage
	characters[character_name]["current_health"] = max(0, characters[character_name]["current_health"])
	
	# Update UI
	match character_name:
		"player1":
			$Player/Health.value = characters[character_name]["current_health"]
		"player2":
			if has_node("Player2"):
				$Player2/Health.value = characters[character_name]["current_health"]
		"player3":
			if has_node("Player3"):
				$Player3/Health.value = characters[character_name]["current_health"]
		"enemy":
			$EnemyStack/Enemy/Health.value = characters[character_name]["current_health"]
	
	# Check if character is defeated
	if characters[character_name]["current_health"] <= 0:
		character_defeated(character_name)

func character_defeated(character_name: String):
	clear_text()
	display_text(characters[character_name]["name"] + " is defeated!")
	hide_character_act_button(character_name)
	
	# Check win/lose conditions
	if character_name == "enemy":
		await get_tree().create_timer(1.0).timeout
		display_text("Victory!")
	elif characters[character_name]["type"] == "party":
		if all_party_members_defeated():
			await get_tree().create_timer(1.0).timeout
			display_text("Game Over!")

func all_party_members_defeated() -> bool:
	for char_name in characters:
		if characters[char_name]["type"] == "party" and characters[char_name]["current_health"] > 0:
			return false
	return true

func clear_text():
	$Textbox/Label.text = ""
	
func display_text(text):
	$Textbox.show()
	$Textbox/Label.text = text

func textExist():
	if $Textbox/Label.text.is_empty():
		return true
	return false

# Button handlers - you'll need to connect these to the appropriate character buttons
func _on_run_pressed():
	pass # Replace with function body.

# Generic act button handler
func _on_act_button_pressed(character_name: String = "player1"):
	current_acting_character = character_name
	hide_character_act_button(character_name)
	$ActionsPanel.show()

func _on_player1_act_button_pressed():
	_on_act_button_pressed("player1")
	
func _on_player2_act_button_pressed():
	_on_act_button_pressed("player2")
	
func _on_player3_act_button_pressed():
	_on_act_button_pressed("player3")

func _on_attack_pressed():	
	if current_acting_character == null:
		return
		
	$ActionsPanel.hide()
	
	var damage = calculate_damage(current_acting_character)
	damage_character("enemy", damage)
	
	reset_character_progress(current_acting_character)
	
	clear_text()
	display_text(characters[current_acting_character]["name"] + " attacks!")
	await get_tree().create_timer(0.75).timeout
	display_text("Enemy takes " + str(damage) + " damage!")
	
	current_acting_character = null

func calculate_damage(character_name: String) -> int:
	# Different characters can have different damage ranges
	match character_name:
		"player1": # Hero - balanced damage
			return randi_range(15, 25)
		"player2": # Mage - high damage but variable
			return randi_range(10, 30)
		"player3": # Rogue - consistent moderate damage
			return randi_range(18, 22)
		_:
			return randi_range(1, 20)

func get_most_damaged_party_member():
	var most_damaged = null
	var lowest_health_percent = 1.0
	
	for char_name in characters:
		if characters[char_name]["type"] == "party" and characters[char_name]["current_health"] > 0:
			var health_percent = float(characters[char_name]["current_health"]) / float(characters[char_name]["max_health"])
			if health_percent < lowest_health_percent:
				lowest_health_percent = health_percent
				most_damaged = char_name
	
	return most_damaged
