extends Node
signal changed
const Policy=preload("res://UpdatePolicy.gd")
const Metadata=preload("res://ApkMetadata.gd")
const Delta=preload("res://ApkDelta.gd")
const Content=preload("res://RuntimeContent.gd")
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
var delta_issue:=""
var delta_base_path:=""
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
	delta_issue=""
	delta_base_path=""
	status("checking","正在检查新版本…")
	start_request(latest_url(),"manifest")

func start_request(url: String,kind: String,file:="") -> void:
	generation+=1
	request_node=HTTPRequest.new()
	add_child(request_node)
	request_node.use_threads=true
	request_node.timeout=1800. if kind in ["apk","patch"] else 25.
	request_node.max_redirects=8
	request_node.body_size_limit=transfer_size if kind in ["apk","patch","content"] else 65536
	request_node.download_file=file
	request_node.request_completed.connect(completed.bind(generation,kind,request_node),CONNECT_ONE_SHOT)
	var err:=request_node.request(transport_url(url),PackedStringArray(["User-Agent: yf-ptcg-updater","Accept: application/octet-stream"]))
	if err!=OK:
		request_node.queue_free(); request_node=null
		if kind=="patch": fallback("补丁请求启动失败（错误 %d）"%err); return
		status("error","无法发起更新请求，请检查网络后重试")

func completed(result: int,code: int,_headers: PackedStringArray,body: PackedByteArray,serial: int,kind: String,node: HTTPRequest) -> void:
	node.queue_free()
	if serial!=generation: return
	request_node=null
	if result!=HTTPRequest.RESULT_SUCCESS or code!=200:
		if kind=="content": status("content_available","内容补丁下载失败，可以重试。"); return
		if kind=="patch": fallback(patch_download_issue(result,code)); return
		if kind=="apk": remove_partial()
		var reason:="下载失败，请检查网络后重试" if kind=="apk" else "检查失败，请检查网络后重试"
		if code==404: reason="暂时没有可用的正式发行版"
		elif code in [403,429]: reason="GitHub 暂时限制了请求，请稍后重试"
		status("error",reason); return
	if kind=="content":
		var issue:=Content.apply(body,info.content,int(config.version_code))
		if issue.is_empty(): status("content_ready","内容修订 %d 已应用，重新打开招式试放即可查看。"%int(info.content.revision))
		else: status("content_available",issue)
		return
	if kind=="patch":
		status("verifying","正在校验并还原差分安装包…")
		var issue:=await run_patch_task(restore_update.bind(delta_base_path,info.delta,info.size,info.sha256))
		if serial!=generation: remove_partial(); changed.emit(); return
		if not issue.is_empty(): fallback(issue); return
		DirAccess.remove_absolute(PATCH)
	if kind in ["apk","patch"]:
		status("verifying","下载完成，正在校验安装包…")
		await get_tree().process_frame
		if serial!=generation: return
		if kind=="apk" and not file_matches(PART): remove_partial(); status("error","安装包校验失败，请重新下载"); return
		if FileAccess.file_exists(APK): DirAccess.remove_absolute(APK)
		if DirAccess.rename_absolute(PART,APK)!=OK:
			if kind=="patch": fallback("还原后无法保存安装包，请检查存储空间"); return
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
	if info.version_code<=int(config.get("version_code",0)):
		if offers_content(): status("content_available","当前 APK 已是最新版，有新的游戏内容可以下载。")
		else: status("current","当前已是最新版本。")
	elif file_matches(APK): status("ready","新版本已下载并校验，可以安装。")
	else: await check_delta(serial)

func check_delta(serial: int) -> void:
	if info.has("delta"):
		var base_code:=int(info.delta.base_version_code)
		var current_code:=int(config.version_code)
		if base_code!=current_code:
			delta_issue="差分仅支持版本码 %d，当前为 %d"%[base_code,current_code]
		else:
			var path:=installed_apk()
			status("checking","正在核对已安装的 APK…")
			var issue:=await run_patch_task(check_base_apk.bind(path,info.delta))
			if serial!=generation: changed.emit(); return
			delta_issue=issue
			if issue.is_empty(): delta_base_path=path
	elif OS.get_name()=="Android":
		delta_issue="本次发布没有可用的差分包"
	if not delta_issue.is_empty(): print("差分更新：",delta_issue)
	status("available","发现新版本 "+str(info.version_name))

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
	return not delta_base_path.is_empty() and delta_issue.is_empty()

func offers_content() -> bool:
	var code:=int(config.get("version_code",0))
	return info.has("content") and int(info.version_code)<=code and int(info.content.revision)>int(Content.installed(code).get("revision",0))

func download_content() -> void:
	if busy() or not offers_content(): return
	transfer_size=int(info.content.size)
	status("downloading","正在下载游戏内容…")
	start_request(str(info.content.url),"content")

func check_base_apk(path: String,patch: Dictionary) -> String:
	if path.is_empty(): return "系统没有提供当前 APK 的位置"
	var file:=FileAccess.open(path,FileAccess.READ)
	if file==null: return "无法读取当前已安装的 APK"
	var length:=file.get_length()
	file.close()
	if length!=int(patch.base_size): return "已安装 APK 的大小与官方基准包不同"
	# The manifest pins the exact signed base. The version code alone is insufficient.
	var sha:=FileAccess.get_sha256(path)
	if sha.is_empty(): return "无法校验当前已安装的 APK"
	if sha!=str(patch.base_sha256): return "已安装 APK 的校验值与官方基准包不同"
	return ""

func restore_update(base_path: String,patch: Dictionary,size: int,sha: String) -> String:
	if not Delta.matches(PATCH,patch.size,patch.sha256): return "下载的差分包校验失败"
	var err:=Delta.restore(base_path,PATCH,PART,size)
	if err==ERR_FILE_CANT_WRITE: return "无法写入还原文件，请检查存储空间"
	if err==ERR_FILE_CANT_READ: return "还原时无法读取已安装 APK 或补丁"
	if err!=OK: return "差分包格式有误，无法还原"
	if not Delta.matches(PART,size,sha): return "还原后的 APK 校验失败"
	return ""

func run_patch_task(task: Callable) -> String:
	patch_worker=Thread.new()
	if patch_worker.start(task)!=OK:
		patch_worker=null
		return "无法启动差分校验，请稍后重试"
	while patch_worker.is_alive(): await get_tree().process_frame
	var issue: String=patch_worker.wait_to_finish()
	patch_worker=null
	return issue

func download_update(full:=false) -> void:
	if busy() or info.is_empty() or int(info.version_code)<=int(config.get("version_code",0)): return
	if DirAccess.make_dir_recursive_absolute("user://updates")!=OK: status("error","无法创建下载目录，请检查存储空间"); return
	remove_partial()
	if not full and offers_delta():
		transfer_size=int(info.delta.size)
		if not has_download_space(transfer_size+int(info.size)):
			delta_issue="存储空间不足，无法下载并还原差分包"
			print("差分更新：",delta_issue)
			status("error","请释放空间后重新检查更新")
			return
		status("downloading","正在下载差分更新…")
		start_request(str(info.delta.url),"patch",PATCH)
		return
	download_full()

func download_full(text:="正在下载更新…") -> void:
	transfer_size=int(info.size)
	if not has_download_space(transfer_size):
		status("error","存储空间不足，无法下载完整安装包")
		return
	status("downloading",text)
	start_request(str(info.url),"apk",PART)

func has_download_space(required: int) -> bool:
	var dir:=DirAccess.open("user://updates")
	if dir==null: return false
	var available:=dir.get_space_left()
	return available==0 or available>=required

func patch_download_issue(result: int,code: int) -> String:
	if code!=0 and code!=200: return "GitHub 差分下载失败（HTTP %d）"%code
	if result in [HTTPRequest.RESULT_DOWNLOAD_FILE_CANT_OPEN,HTTPRequest.RESULT_DOWNLOAD_FILE_WRITE_ERROR]:
		return "无法写入差分包，请检查存储空间"
	if result==HTTPRequest.RESULT_TIMEOUT: return "差分包下载超时"
	if result==HTTPRequest.RESULT_BODY_SIZE_LIMIT_EXCEEDED: return "差分包大小超过清单标注"
	return "差分包下载中断（网络错误 %d）"%result

func fallback(reason: String) -> void:
	remove_partial()
	delta_issue=reason
	delta_base_path=""
	print("差分更新：",reason)
	download_full("正在改用完整安装包…")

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
	if offers_content(): next="content_available"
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
	if state in ["checking","downloading","verifying"]:
		var next:="idle" if info.is_empty() else ("current" if int(info.version_code)<=int(config.get("version_code",0)) else "available")
		if offers_content(): next="content_available"
		status(next,"已取消，可以稍后继续。")

func _exit_tree() -> void:
	generation+=1
	if is_instance_valid(request_node): request_node.cancel_request()
	if patch_worker!=null:
		patch_worker.wait_to_finish()
		patch_worker=null
	remove_partial()
