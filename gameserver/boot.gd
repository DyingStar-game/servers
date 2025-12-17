extends Node

func _ready():
	print("=== [BOOT] Starting boot sequence ===")
	print("[BOOT] Attempting to get GameOrchestrator...")
	var go = get_node("/root/GameOrchestrator")
	if go:
		print("[BOOT] ✓ GameOrchestrator found!")
		print("[BOOT] Changing network role to SERVER (1)...")
		var role_result = go.change_network_role(1)
		print("[BOOT] Network role change result: ", role_result)
		print("[BOOT] Changing game state to SERVER_PLAYING (6)...")
		var state_result = go.change_game_state(6)
		print("[BOOT] Game state change result: ", state_result)
		print("[BOOT] ✓ Boot sequence complete!")
	else:
		printerr("[BOOT] ✗ ERROR: GameOrchestrator not found!")
	print("=== [BOOT] Boot script finished ===")
