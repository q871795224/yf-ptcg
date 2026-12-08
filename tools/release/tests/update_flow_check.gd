extends SceneTree
const Updater=preload("res://AppUpdater.gd")
const Store=preload("res://LocalStore.gd")
const Content=preload("res://RuntimeContent.gd")
class FixtureUpdater extends Updater:
	var endpoint: String
	var mode:="normal"
	var base_path:=""
	var enough_space:=true
	var downloads: Array[String]=[]
	func installed_apk() -> String: return base_path
	func has_download_space(required: int) -> bool:
		return enough_space and super.has_download_space(required)
	func start_request(url: String,kind: String,file:="") -> void:
		if kind!="manifest": downloads.append(kind)
		super.start_request(url,kind,file)
	func latest_url() -> String: return endpoint+"/"+mode+"/update.json"
	func transport_url(url: String) -> String:
		return url if url.begins_with(endpoint) else endpoint+"/"+mode+"/"+url.get_file()
class ErrorInstaller extends RefCounted:
	var discard:=false
	func request_install(_path: String,_package_name: String,_version_code: int) -> Dictionary:
		return {"state":"error","message":"Fixture install failure","discard_download":discard}
class FakeInstaller extends RefCounted:
	var calls:=0
	func request_install(path: String,package_name: String,version_code: int) -> Dictionary:
		assert(path==Updater.APK and package_name=="org.yfptcg.amidgame" and version_code==18)
		calls+=1
		return {"state":"permission" if calls==1 else "installing","message":"Fixture installation"}
var checks:=0
var failed:=false
func _initialize() -> void: call_deferred("run")
func check(value: bool,label: String) -> void:
	checks+=1
	if not value: failed=true; push_error("UPDATE_FLOW_FAILED "+label)
func until(updater: Updater,expected: Array) -> void:
	for tick in 800:
		if updater.state in expected: return
		await create_timer(.02).timeout
	check(false,"timeout waiting for "+str(expected)+" / "+updater.state)
func run() -> void:
	if not OS.get_user_data_dir().contains("yf-ptcg-update-test"):
		check(false,"isolated updater test directory");quit(1);return
	check(Store.write(Store.BATTLE,{"sentinel":"battle"}) and Store.write(Store.DECKS,{"sentinel":"decks"}),"seed existing saves")
	var updater:=FixtureUpdater.new()
	updater.endpoint=OS.get_cmdline_user_args()[0]
	updater.config={"github_repository":"q871795224/yf-ptcg","package_name":"org.yfptcg.amidgame","version_code":17}
	root.add_child(updater)
	if FileAccess.file_exists(Updater.APK): DirAccess.remove_absolute(Updater.APK)
	updater.check_update();await until(updater,["available","error"])
	check(updater.state=="available" and updater.info.version_code==18,"HTTP release and manifest discover new version")
	updater.download_update();await until(updater,["ready","error"])
	check(updater.state=="ready" and updater.file_matches(Updater.APK) and not FileAccess.file_exists(Updater.PART),"download, checksum, atomic ready file")
	var installer:=FakeInstaller.new();updater.installer=installer
	updater.install_update();check(updater.state=="permission" and installer.calls==1,"open permission settings")
	updater.install_update();check(updater.state=="installing" and installer.calls==2,"retry installation after returning from settings")
	updater.check_update();await until(updater,["ready","error"])
	check(updater.state=="ready","reuse validated cached APK")
	var failure:=ErrorInstaller.new();updater.installer=failure
	updater.install_update()
	check(updater.state=="ready" and updater.file_matches(Updater.APK),"installer failure keeps verified APK available for retry")
	check(updater.cached_download_size()>0,"cached APK size exposed")
	updater.clear_download()
	check(updater.state=="available" and not FileAccess.file_exists(Updater.APK),"explicit clear removes complete download")
	updater.download_update();await until(updater,["ready","error"])
	failure.discard=true;updater.install_update()
	check(updater.state=="error" and not FileAccess.file_exists(Updater.APK),"actual metadata mismatch discards incompatible APK")
	DirAccess.remove_absolute(Updater.APK)
	updater.mode="current";updater.check_update();await until(updater,["current","error"])
	check(updater.state=="current","same version does not offer downgrade")
	for mode: String in ["malformed","notfound"]:
		updater.mode=mode;updater.check_update();await until(updater,["error"])
		check(updater.state=="error" and not updater.busy(),"recoverable request failure "+mode)
	updater.mode="corrupt";updater.check_update();await until(updater,["available","error"])
	updater.download_update();await until(updater,["ready","error"])
	check(updater.state=="error" and not FileAccess.file_exists(Updater.APK) and not FileAccess.file_exists(Updater.PART),"reject altered download without exposing installer")
	updater.mode="slow";updater.check_update();await until(updater,["available","error"]);updater.download_update()
	for tick in 200:
		if updater.progress().downloaded>0: break
		await create_timer(.02).timeout
	check(updater.progress().downloaded>0 and updater.progress().total>0,"streaming download progress")
	updater.cancel();check(not updater.busy() and not FileAccess.file_exists(Updater.PART),"cancel removes partial file")
	updater.mode="normal";updater.check_update();updater.cancel();updater.check_update();await until(updater,["available","error"])
	check(updater.state=="available","late canceled request cannot replace newer state")
	check(Store.read(Store.BATTLE).get("sentinel")=="battle" and Store.read(Store.DECKS).get("sentinel")=="decks","update leaves both save files unchanged")
	var fixture:=HTTPRequest.new()
	root.add_child(fixture)
	fixture.download_file="user://base.apk"
	check(fixture.request(updater.endpoint+"/delta/base.apk")==OK,"fetch delta base fixture")
	var received: Array=await fixture.request_completed
	check(received[0]==HTTPRequest.RESULT_SUCCESS and received[1]==200,"base fixture downloaded")
	fixture.queue_free()
	updater.base_path="user://base.apk"
	updater.mode="delta"
	updater.check_update();await until(updater,["available","error"])
	updater.enough_space=false
	updater.downloads.clear()
	updater.download_update()
	check(updater.state=="error" and updater.delta_issue.contains("存储空间不足") and updater.downloads.is_empty(),
		"insufficient storage is diagnosed before transferring either package")
	updater.enough_space=true
	var issues: Dictionary={
		"delta-corrupt":"下载的差分包校验失败",
		"delta-missing":"GitHub 差分下载失败（HTTP 404）",
		"delta-range":"差分包格式有误，无法还原",
		"delta-target":"还原后的 APK 校验失败",
		"delta-skip":"差分仅支持版本码 16，当前为 17",
		"delta-bad-base":"已安装 APK 的校验值与官方基准包不同",
	}
	for mode: String in ["delta","delta-corrupt","delta-missing","delta-range","delta-target","delta-skip","delta-manual","delta-bad-base"]:
		updater.clear_download()
		updater.mode=mode
		updater.downloads.clear()
		if mode=="delta-bad-base":
			var file:=FileAccess.open(updater.base_path,FileAccess.READ_WRITE)
			file.store_8(0)
			file.close()
		updater.check_update();await until(updater,["available","error"])
		check(updater.offers_delta()==(mode not in ["delta-skip","delta-bad-base"]),"delta is offered only after the installed APK passes verification")
		updater.download_update(mode=="delta-manual");await until(updater,["ready","error"])
		var expected: Array=["patch","apk"]
		if mode=="delta": expected=["patch"]
		if mode in ["delta-skip","delta-manual","delta-bad-base"]: expected=["apk"]
		check(updater.downloads==expected,"download path "+mode+" "+str(updater.downloads))
		check(updater.state=="ready" and updater.file_matches(Updater.APK),"verified complete APK "+mode)
		check(updater.delta_issue==issues.get(mode,""),"specific cause remains available after fallback "+mode)
		check(not FileAccess.file_exists(Updater.PART) and not FileAccess.file_exists(Updater.PATCH),"partial file cleanup "+mode)
	updater.clear_download()
	DirAccess.remove_absolute(updater.base_path)
	updater.mode="delta"
	updater.check_update();await until(updater,["available","error"])
	check(not updater.offers_delta() and updater.delta_issue=="无法读取当前已安装的 APK","missing base reports unreadable instead of a hash mismatch")
	DirAccess.remove_absolute(Content.PATH)
	updater.config.version_code=18
	updater.mode="content-corrupt"
	updater.downloads.clear()
	updater.check_update();await until(updater,["content_available","error"])
	check(updater.offers_content() and not updater.offers_delta(),"same-version content does not need an installed APK")
	updater.download_content();await until(updater,["content_available","error"])
	check(updater.message=="内容补丁校验失败" and Content.installed(18).is_empty(),"altered content never activates")
	updater.mode="content"
	updater.check_update();await until(updater,["content_available","error"])
	updater.download_content();await until(updater,["content_ready","error"])
	var active:=Content.installed(18)
	check(active.get("revision")==1 and is_equal_approx(float(active.get("railgun",{}).get("core",0)),5.6),"validated content applies persistently")
	check(updater.downloads==["content","content"] and not FileAccess.file_exists(Updater.APK),"only the changed content was downloaded")
	check(Content.installed(17).is_empty(),"content is bound to its client version")
	updater.check_update();await until(updater,["current","error"])
	check(updater.state=="current" and not updater.offers_content(),"installed revision does not download twice")
	var args:=OS.get_cmdline_user_args()
	if args.size()>1:
		var source:=ZIPReader.new();check(source.open(args[1])==OK,"open real APK cleanup fixture")
		var zip:=ZIPPacker.new();check(zip.open(Updater.APK)==OK,"write cached manifest fixture")
		zip.start_file("AndroidManifest.xml");zip.write_file(source.read_file("AndroidManifest.xml"));zip.close_file();zip.close();source.close()
		updater.config.version_code=2147483647
		updater.cleanup_installed_download()
		check(not FileAccess.file_exists(Updater.APK),"installed version removes stale cached APK")
	check(Store.read(Store.BATTLE).get("sentinel")=="battle" and Store.read(Store.DECKS).get("sentinel")=="decks","cache cleanup preserves both save files")
	updater.queue_free();await process_frame
	if not failed: print("UPDATE_FLOW_PASS checks=",checks)
	quit(1 if failed else 0)
