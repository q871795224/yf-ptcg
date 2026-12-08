extends "../../pocket/tests/standard_a_touch_check.gd"
const Flow=preload("update_flow_check.gd")
var lobby: Control
func until(states: Array) -> void:
	for tick in 500:
		if lobby.updater.state in states: return
		await create_timer(.02).timeout
	check(false,"update UI state timeout")
func run() -> void:
	if not OS.get_user_data_dir().contains("yf-ptcg-update-test"):
		check(false,"isolated update UI saves");quit(1);return
	output=OS.get_cmdline_user_args()[1]
	var updater:=Flow.FixtureUpdater.new()
	updater.endpoint=OS.get_cmdline_user_args()[0]
	updater.config={"github_repository":"q871795224/yf-ptcg","package_name":"org.yfptcg.amidgame","version_code":17}
	updater.installer=Flow.FakeInstaller.new()
	if FileAccess.file_exists(updater.APK): DirAccess.remove_absolute(updater.APK)
	lobby=Lobby.new();lobby.updater.free();lobby.updater=updater
	root.add_child(lobby);lobby.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	await settle();await snap("update-01-home")
	await tap(find(lobby.page,"检查更新"));await until(["available","error"])
	check(updater.state=="available","home button checks latest release")
	await snap("update-02-available")
	await tap(find(lobby.overlay,"下载 APK"));await until(["ready","error"])
	check(updater.state=="ready","normal touch downloads and validates APK")
	await snap("update-03-ready")
	await tap(find(lobby.overlay,"安装更新"));check(updater.state=="permission","install button exposes authorization return state")
	await snap("update-04-permission")
	await tap(find(lobby.overlay,"继续安装"));check(updater.state=="installing","continue button retries system installer")
	await tap(find(lobby.overlay,"关闭"))
	check(not lobby.update_visible and lobby.scene_name=="home","close returns to home")
	await tap(find(lobby.page,"检查更新"));await until(["ready","error"])
	await tap(find(lobby.overlay,"清理安装包"))
	check(updater.state=="available" and not FileAccess.file_exists(updater.APK),"clear download UI removes cached APK")
	check(lobby.update_progress.text=="","cache size disappears after clear")
	updater.mode="slow"
	await tap(find(lobby.page,"检查更新"));await until(["available","error"])
	await tap(find(lobby.overlay,"下载 APK"))
	for tick in 200:
		if updater.progress().downloaded>0: break
		await create_timer(.02).timeout
	await snap("update-05-downloading")
	check(lobby.update_progress.text.contains("MB"),"download progress visible")
	await tap(find(lobby.overlay,"取消下载"));check(not updater.busy() and not FileAccess.file_exists(updater.PART),"cancel button removes partial download")
	var fixture:=HTTPRequest.new()
	root.add_child(fixture)
	fixture.download_file="user://base.apk"
	check(fixture.request(updater.endpoint+"/delta/base.apk")==OK,"fetch UI delta base fixture")
	var received: Array=await fixture.request_completed
	check(received[0]==HTTPRequest.RESULT_SUCCESS and received[1]==200,"UI base fixture downloaded")
	fixture.queue_free()
	updater.base_path="user://base.apk"
	updater.mode="delta"
	for full: bool in [false,true]:
		updater.downloads.clear()
		await tap(find(lobby.page,"检查更新"));await until(["available","error"])
		var prefix:="下载完整包 " if full else "差分更新 "
		var buttons: Array[Node]=lobby.overlay.find_children("*","Button",true,false)
		var choice: Button
		for item: Button in buttons:
			if item.text.begins_with(prefix): choice=item; break
		check(choice!=null and choice.text.ends_with("MB"),"update UI shows download size "+prefix)
		if choice==null: break
		await tap(choice);await until(["ready","error"])
		check(updater.state=="ready" and updater.downloads==(["apk"] if full else ["patch"]),
			"homepage uses selected download path "+prefix)
		updater.clear_download()
		await tap(find(lobby.overlay,"关闭"))
	updater.mode="delta-missing"
	await tap(find(lobby.page,"检查更新"));await until(["available","error"])
	await tap(find(lobby.overlay,"差分更新"));await until(["ready","error"])
	var labels: Array[Node]=lobby.overlay.find_children("*","Label",true,false)
	check(labels.any(func(label: Label): return label.text.contains("GitHub 差分下载失败（HTTP 404）")),
		"the update dialog keeps the exact delta failure visible after the full package is ready")
	await tap(find(lobby.overlay,"清理安装包"))
	DirAccess.remove_absolute(updater.Content.PATH)
	updater.mode="content"
	updater.config.version_code=18
	updater.downloads.clear()
	await tap(find(lobby.overlay,"关闭"))
	await tap(find(lobby.page,"检查更新"));await until(["content_available","error"])
	await tap(find(lobby.overlay,"下载内容补丁"));await until(["content_ready","error"])
	check(updater.state=="content_ready" and updater.downloads==["content"],"homepage installs an in-game content update")
	check(updater.Content.installed(18).get("revision")==1,"homepage applies the verified data revision")
	await snap("update-06-content-ready")
	DirAccess.remove_absolute(updater.base_path)
	check(Store.read(Store.BATTLE).get("sentinel")=="battle" and Store.read(Store.DECKS).get("sentinel")=="decks","UI update keeps existing saves")
	if not failed: print("UPDATE_TOUCH_PASS checks=",checks)
	lobby.queue_free();await settle();quit(1 if failed else 0)
