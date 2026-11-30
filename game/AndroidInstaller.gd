extends RefCounted
const Metadata=preload("res://ApkMetadata.gd")
## Godot's file-provider URI grants read access only to the selected downloaded APK.
func request_install(path: String,package_name: String,version_code: int) -> Dictionary:
	if OS.get_name()!="Android": return {"state":"desktop","message":"已下载并校验。请在 Android 手机上安装 APK。"}
	if not Engine.has_singleton("AndroidRuntime") or not Engine.has_singleton("JavaClassWrapper"):
		return {"state":"error","message":"当前 Android 运行环境不支持打开安装器"}
	var runtime: Object=Engine.get_singleton("AndroidRuntime")
	var java: Object=Engine.get_singleton("JavaClassWrapper")
	var activity: Object=runtime.getActivity()
	if activity==null: return {"state":"error","message":"暂时无法打开安装界面，请返回游戏重试"}
	var absolute:=ProjectSettings.globalize_path(path)
	var manager: Object=activity.getPackageManager()
	var archive: Object=manager.getPackageArchiveInfo(absolute,0)
	if java.get_exception()!=null or archive==null: return {"state":"error","message":"Android 暂时无法读取安装包，已保留文件，请重试"}
	var metadata:=Metadata.read_apk(path)
	if not metadata.ok:
		return {"state":"error","message":"无法读取安装包应用信息，已保留下载文件，可重试或清理后重新下载"}
	if not Metadata.matches(metadata,package_name,version_code):
		return {"state":"error","discard_download":true,"message":"安装包的应用或版本信息不符，已清理，请重新下载"}
	if str(activity.getPackageName())!=package_name: return {"state":"error","message":"此安装包无法覆盖当前应用"}
	var android_version: Object=java.wrap("android.os.Build$VERSION")
	if int(android_version.get("SDK_INT"))>=26 and not manager.canRequestPackageInstalls():
		var intents: Object=java.wrap("android.content.Intent")
		var uris: Object=java.wrap("android.net.Uri")
		var intent: Object=intents.Intent("android.settings.MANAGE_UNKNOWN_APP_SOURCES")
		intent.setData(uris.parse("package:"+package_name))
		activity.startActivity(intent)
		if java.get_exception()!=null: return {"state":"error","message":"无法打开安装授权设置，请在系统设置允许本游戏安装应用"}
		return {"state":"permission","message":"请允许本游戏安装应用，返回后点击“继续安装”。"}
	if OS.shell_open(absolute)!=OK: return {"state":"error","message":"未能打开系统安装器，请重试"}
	return {"state":"installing","message":"已打开系统安装确认。完成后重新打开游戏即可。"}
