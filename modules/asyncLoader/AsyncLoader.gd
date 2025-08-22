class_name AsyncLoader extends Node

var _loading_progress: Dictionary = {}
var _loading_status: Dictionary = {}
var _handle_res: Dictionary = {}




func _init() -> void:
	name = "AsyncAssets"
	print("AsyncAssets inited")
	set_process(false)


func _process(_delta: float) -> void:
	for res in _loading_status.keys():
		_loading_status[res] = ResourceLoader.load_threaded_get_status(res, _loading_progress[res])
		if _loading_status[res] == ResourceLoader.THREAD_LOAD_LOADED:
			_loading_progress.erase(res)
			_loading_status.erase(res)
			_handle_res[res].call(ResourceLoader.load_threaded_get(res), self)
			print("Resource completed -> %s" % res)
			print("————————————————————————")
	if _loading_status.is_empty():
		set_process(false)


func get_loading_progress(res_path: String) -> Variant:
	return _loading_progress.get(res_path, 1.0)


func request_handle(path: String, handle: Callable) -> Error:
	if ResourceLoader.exists(path):
		print("Resource requested -> %s" % path)
		_loading_progress[path] = []
		_loading_status[path] = ResourceLoader.THREAD_LOAD_INVALID_RESOURCE
		_handle_res[path] = handle
		set_process(true)
		return ResourceLoader.load_threaded_request(path)
	return ERR_FILE_BAD_PATH
