extends Node
signal changed
const Policy=preload("res://UpdatePolicy.gd")
const Metadata=preload("res://ApkMetadata.gd")
const Delta=preload("res://ApkDelta.gd")
const PATCH:="user://updates/update.apkd"
const Installer=preload("res://AndroidInstaller.gd")
const PART:="user://updates/update.part"
const APK:="user://updates/update.apk"
var config: Dictionary={}
var state:="idle"
var message:="点击检查，获取最新正式版。"
var info: Dictionary={}
var request_node: HTTPRequest
var generation:=0
var delta_disabled:=false
var patch_worker: Thread
var transfer_size:=0
var installer: RefCounted=Installer.new()
# Tests replace transport endpoints in a subclass; the packaged app always uses HTTPS GitHub.
func latest_url() -> String: return "https://github.com/"+str(config.github_repository)+"/releases/latest/download/update.json"
func transport_url(url: String) -> String: return url

func _ready() -> void:
	if config.is_empty():
		var value: Variant=JSON.parse_string(FileAccess.get_file_as_string("res://app-release.json"))
		if value is Dictionary: config=value
	remove_partial()
	cleanup_installed_download()

func busy() -> bool: return patch_worker!=null or state in ["checking","downloading","verifying"]
func status(next: String,text: String) -> void:
	state=next; message=text; changed.emit()

func check_update() -> void:
	if busy(): return
	if not Policy.repository_valid(str(config.get("github_repository",""))): status("error","尚未配置更新仓库"); return
	info.clear()
	delta_disabled=false
	status("checking","正在检查新版本…")
	start_request(latest_url(),"manifest")

func start_request(url: String,kind: String,file:="") -> void:
	generation+=1
	request_node=HTTPRequest.new()
	add_child(request_node)
	request_node.use_threads=true
	request_node.timeout=1800. if kind in ["apk","patch"] else 25.
	request_node.max_redirects=8
	request_node.body_size_limit=transfer_size if kind in ["apk","patch"] else (65536 if kind=="manifest" else 2*1024*1024)
	request_node.download_file=file
	request_node.request_completed.connect(completed.bind(generation,kind,request_node),CONNECT_ONE_SHOT)
	var err:=request_node.request(transport_url(url),PackedStringArray(["User-Agent: yf-ptcg-updater","Accept: application/octet-stream"]))
	if err!=OK:
		request_node.queue_free(); request_node=null
		if kind=="patch": fallback(); return
		status("error","无法发起更新请求，请检查网络后重试")

func completed(result: int,code: int,_headers: PackedStringArray,body: PackedByteArray,serial: int,kind: String,node: HTTPRequest) -> void:
	node.queue_free()
	if serial!=generation: return
	request_node=null
	if result!=HTTPRequest.RESULT_SUCCESS or code!=200:
		if kind=="patch": fallback(); return
		if kind=="apk": remove_partial()
		var reason:="下载失败，请检查网络后重试" if kind=="apk" else "检查失败，请检查网络后重试"
		if code==404: reason="暂时没有可用的正式发行版"
		elif code in [403,429]: reason="GitHub 暂时限制了请求，请稍后重试"
		status("error",reason); return
	if kind=="patch":
		status("verifying","正在校验并还原差分安装包…")
		var valid:=await run_patch_task(restore_update.bind(installed_apk(),info.delta,info.size,info.sha256))
		if serial!=generation: remove_partial(); changed.emit(); return
		if not valid: fallback(); return
		DirAccess.remove_absolute(PATCH)
	if kind in ["apk","patch"]:
		status("verifying","下载完成，正在校验安装包…")
		await get_tree().process_frame
		if serial!=generation: return
		if kind=="apk" and not file_matches(PART): remove_partial(); status("error","安装包校验失败，请重新下载"); return
		if FileAccess.file_exists(APK): DirAccess.remove_absolute(APK)
		if DirAccess.rename_absolute(PART,APK)!=OK:
			if kind=="patch": fallback(); return
			remove_partial()
			status("error","无法保存安装包，请检查存储空间")
			return
		status("ready","安装包已校验，可以安装。")
		if OS.get_name()=="Android": install_update()
		return
	var parser:=JSON.new()
	if parser.parse(body.get_string_from_utf8())!=OK or not parser.data is Dictionary: status("error","更新信息无法读取，请稍后重试"); return
	var parsed: Dictionary=parser.data
	var checked:=Policy.validate(parsed,config)
	if not checked.ok: status("error",checked.error); return
	info=checked
	if info.version_code<=int(config.get("version_code",0)): status("current","当前已是最新版本。")
	elif file_matches(APK): status("ready","新版本已下载并校验，可以安装。")
	else: status("available","发现新版本 "+str(info.version_name))

func file_matches(path: String) -> bool:
	if info.is_empty() or not FileAccess.file_exists(path): return false
	var file:=FileAccess.open(path,FileAccess.READ)
	if file==null: return false
	var length:=file.get_length(); file.close()
	return length==int(info.size) and FileAccess.get_sha256(path)==str(info.sha256)

func installed_apk() -> String:
	if not Engine.has_singleton("AndroidRuntime"): return ""
	var runtime: Object=Engine.get_singleton("AndroidRuntime")
	var activity: Object=runtime.getActivity()
	return str(activity.getPackageCodePath()) if activity!=null else ""

func offers_delta() -> bool:
	return not delta_disabled and info.has("delta") and int(info.delta.base_version_code)==int(config.version_code) and not installed_apk().is_empty()

func base_verified(path: String,patch: Dictionary,package_name: String) -> bool:
	if not Delta.matches(path,patch.base_size,patch.base_sha256): return false
	return Metadata.matches(Metadata.read_apk(path),package_name,patch.base_version_code)

func restore_update(base_path: String,patch: Dictionary,size: int,sha: String) -> bool:
	return Delta.matches(PATCH,patch.size,patch.sha256) and Delta.matches(base_path,patch.base_size,patch.base_sha256) \
		and Delta.restore(base_path,PATCH,PART,size) and Delta.matches(PART,size,sha)

func run_patch_task(task: Callable) -> bool:
	patch_worker=Thread.new()
	if patch_worker.start(task)!=OK:
		patch_worker=null
		return false
	while patch_worker.is_alive(): await get_tree().process_frame
	var valid: bool=patch_worker.wait_to_finish()
	patch_worker=null
	return valid

func download_update(full:=false) -> void:
	if busy() or info.is_empty() or int(info.version_code)<=int(config.get("version_code",0)): return
	if DirAccess.make_dir_recursive_absolute("user://updates")!=OK: status("error","无法创建下载目录，请检查存储空间"); return
	remove_partial()
	if not full and offers_delta():
		var serial:=generation
		status("verifying","正在核对已安装的 APK…")
		var valid:=await run_patch_task(base_verified.bind(installed_apk(),info.delta,str(config.package_name)))
		if serial!=generation: remove_partial(); changed.emit(); return
		if not valid: fallback(); return
		transfer_size=int(info.delta.size)
		status("downloading","正在下载差分更新…")
		start_request(str(info.delta.url),"patch",PATCH)
		return
	download_full()

func download_full(text:="正在下载更新…") -> void:
	transfer_size=int(info.size)
	status("downloading",text)
	start_request(str(info.url),"apk",PART)

func fallback() -> void:
	remove_partial()
	delta_disabled=true
	download_full("差分更新不可用，正在下载完整安装包…")

func install_update() -> void:
	if busy() or state not in ["ready","permission","installing"]: return
	if not file_matches(APK): status("error","安装包校验失败，请重新下载"); return
	var outcome: Dictionary=installer.request_install(APK,str(config.package_name),int(info.version_code))
	if outcome.get("discard_download",false):
		if FileAccess.file_exists(APK): DirAccess.remove_absolute(APK)
	elif outcome.state=="error":
		# The verified download survives transient permission / installer failures.
		outcome.state="ready"
	status(str(outcome.state),str(outcome.message))

func cached_download_size() -> int:
	if not FileAccess.file_exists(APK): return 0
	var file:=FileAccess.open(APK,FileAccess.READ)
	if file==null: return 0
	var size:=file.get_length();file.close();return size

func cleanup_installed_download() -> void:
	if not FileAccess.file_exists(APK): return
	var metadata:=Metadata.read_apk(APK)
	if metadata.get("ok",false) and metadata.package_name==config.get("package_name","") and metadata.version_code<=int(config.get("version_code",0)):
		DirAccess.remove_absolute(APK)

func clear_download() -> void:
	cancel()
	if FileAccess.file_exists(APK) and DirAccess.remove_absolute(APK)!=OK:
		status("error","无法清理安装包，请稍后重试");return
	var next:="idle" if info.is_empty() else ("current" if int(info.version_code)<=int(config.get("version_code",0)) else "available")
	status(next,"已清理下载的安装包，牌组和对战存档已保留。")

func progress() -> Dictionary:
	return {"downloaded":request_node.get_downloaded_bytes() if is_instance_valid(request_node) and state=="downloading" else 0,"total":transfer_size}

func remove_partial() -> void:
	for path in [PART,PATCH]:
		if FileAccess.file_exists(path): DirAccess.remove_absolute(path)

func cancel() -> void:
	generation+=1
	if is_instance_valid(request_node): request_node.cancel_request(); request_node.queue_free()
	request_node=null
	if patch_worker==null: remove_partial()
	if state in ["checking","downloading","verifying"]: status("available" if not info.is_empty() else "idle","已取消，可以稍后继续。")

func _exit_tree() -> void:
	generation+=1
	if is_instance_valid(request_node): request_node.cancel_request()
	if patch_worker!=null:
		patch_worker.wait_to_finish()
		patch_worker=null
	remove_partial()
