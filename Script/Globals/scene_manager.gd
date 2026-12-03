extends Node

const LOADING_SCREEN: PackedScene = preload("uid://bwqj2mgnk0c1o")
## Part de la barre réservée au chargement des fichiers, le reste va à la génération.
const RESOURCE_SHARE: float = 0.3

var is_loading: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func load_scene(scene_path: String) -> void:
	if is_loading:
		return
	is_loading = true
	get_tree().paused = true

	var screen = LOADING_SCREEN.instantiate()
	get_tree().root.add_child(screen)
	await get_tree().process_frame

	# Étape 1 : chargement des ressources en arrière-plan
	ResourceLoader.load_threaded_request(scene_path, "", true)
	var progress: Array = []
	var status := ResourceLoader.load_threaded_get_status(scene_path, progress)
	while status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		screen.set_progress(progress[0] * RESOURCE_SHARE)
		await get_tree().process_frame
		status = ResourceLoader.load_threaded_get_status(scene_path, progress)

	if status != ResourceLoader.THREAD_LOAD_LOADED:
		printerr("SceneManager : échec du chargement de ", scene_path)
		screen.queue_free()
		get_tree().paused = false
		is_loading = false
		return

	screen.set_progress(RESOURCE_SHARE)
	get_tree().change_scene_to_packed(ResourceLoader.load_threaded_get(scene_path))
	await get_tree().scene_changed

	# Étape 2 : génération du niveau (si la scène en contient un)
	var level := get_tree().get_first_node_in_group("level_generator") as LevelGenerator
	if level:
		await level.generate(func(ratio: float) -> void:
			screen.set_progress(lerpf(RESOURCE_SHARE, 1.0, ratio)))

	# Étape 3 : on attend que l'horloge ait atteint minuit
	screen.set_progress(1.0)
	await screen.finished

	get_tree().paused = false
	is_loading = false


func free_current_scene() -> void:
	if get_tree().current_scene:
		get_tree().current_scene.queue_free()
