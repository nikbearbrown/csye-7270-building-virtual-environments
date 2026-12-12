extends SceneTree
## A10 probe (scratch, not in the repo): prints where user:// resolves. Writes nothing itself.
func _initialize() -> void:
	print("APPDATA=", OS.get_environment("APPDATA"))
	print("user_data_dir=", OS.get_user_data_dir())
	print("globalize(user://)=", ProjectSettings.globalize_path("user://"))
	print("config_name=", ProjectSettings.get_setting("application/config/name"))
	print("use_custom_user_dir=", ProjectSettings.get_setting("application/config/use_custom_user_dir"))
	print("file_logging=", ProjectSettings.get_setting("debug/file_logging/enable_file_logging.pc"), " log_path=", ProjectSettings.get_setting("debug/file_logging/log_path"))
	quit()
