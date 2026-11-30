extends Node
signal changed
const Policy=preload("res://UpdatePolicy.gd")
const Metadata=preload("res://ApkMetadata.gd")
const Installer=preload("res://AndroidInstaller.gd")
const PART:="user://updates/update.part"
const APK:="user://updates/update.apk"
var config: Dictionary={}
var state:="idle"
var message:="点击检查，获取最新正式版。"
var info: Dictionary={}
var request_node: HTTPRequest
var generation:=0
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

func busy() -> bool: return state in ["checking","downloading","verifying"]
func status(next: String,text: String) -> void:
	state=next; message=text; changed.emit()

func check_update() -> void:
	if busy(): return
	if not Policy.repository_valid(str(config.get("github_repository",""))): status("error","尚未配置更新仓库"); return
	info.clear()
	status("checking","正在检查新版本…")
	start_request(latest_url(),"manifest")

func start_request(url: String,kind: String,file:="") -> void:
	generation+=1
	request_node=HTTPRequest.new()
	add_child(request_node)
	request_node.use_threads=true
	request_node.timeout=1800. if kind=="apk" else 25.
	request_node.max_redirects=8
	request_node.body_size_limit=int(info.get("size",Policy.MAX_APK_BYTES)) if kind=="apk" else (65536 if kind=="manifest" else 2*1024*1024)
	request_node.download_file=file
	request_node.request_completed.connect(completed.bind(generation,kind,request_node),CONNECT_ONE_SHOT)
	var err:=request_node.request(transport_url(url),PackedStringArray(["User-Agent: yf-ptcg-updater","Accept: application/octet-stream"]))
	if err!=OK:
		request_node.queue_free(); request_node=null
		status("error","无法发起更新请求，请检查网络后重试")

func completed(result: int,code: int,_headers: PackedStringArray,body: PackedByteArray,serial: int,kind: String,node: HTTPRequest) -> void:
	node.queue_free()
	if serial!=generation: return
	request_node=null
	if result!=HTTPRequest.RESULT_SUCCESS or code!=200:
		if kind=="apk": remove_partial()
		var reason:="下载失败，请检查网络后重试" if kind=="apk" else "检查失败，请检查网络后重试"
		if code==404: reason="暂时没有可用的正式发行版"
		elif code in [403,429]: reason="GitHub 暂时限制了请求，请稍后重试"
		status("error",reason); return
	if kind=="apk":
		status("verifying","下载完成，正在校验安装包…")
		await get_tree().process_frame
		if serial!=generation: return
		if not file_matches(PART): remove_partial(); status("error","安装包校验失败，请重新下载"); return
		if FileAccess.file_exists(APK): DirAccess.remove_absolute(APK)
		if DirAccess.rename_absolute(PART,APK)!=OK: status("error","无法保存安装包，请检查存储空间"); return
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

func download_update() -> void:
	if busy() or info.is_empty() or int(info.version_code)<=int(config.get("version_code",0)): return
	if DirAccess.make_dir_recursive_absolute("user://updates")!=OK: status("error","无法创建下载目录，请检查存储空间"); return
	remove_partial()
	status("downloading","正在下载更新…")
	start_request(str(info.url),"apk",PART)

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
	return {"downloaded":request_node.get_downloaded_bytes() if is_instance_valid(request_node) and state=="downloading" else 0,"total":int(info.get("size",0))}

func remove_partial() -> void:
	if FileAccess.file_exists(PART): DirAccess.remove_absolute(PART)

func cancel() -> void:
	generation+=1
	if is_instance_valid(request_node): request_node.cancel_request(); request_node.queue_free()
	request_node=null; remove_partial()
	if busy(): status("available" if not info.is_empty() else "idle","已取消，可以稍后继续。")

func _exit_tree() -> void:
	generation+=1
	if is_instance_valid(request_node): request_node.cancel_request()
	remove_partial()
