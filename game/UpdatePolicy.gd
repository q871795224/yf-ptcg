extends RefCounted
## Release metadata is bound to the configured repository and one APK asset.
const MAX_APK_BYTES:=512*1024*1024

static func repository_valid(repo: String) -> bool:
	var pattern:=RegEx.new()
	pattern.compile("^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$")
	return pattern.search(repo)!=null and not ".." in repo

static func checksum_valid(value: String) -> bool:
	var pattern:=RegEx.new()
	pattern.compile("^[a-f0-9]{64}$")
	return pattern.search(value)!=null

static func release_url_valid(url: String,repo: String,tag: String) -> bool:
	return repository_valid(repo) and not tag.is_empty() and url.begins_with("https://github.com/"+repo+"/releases/download/"+tag.uri_encode()+"/") and not "?" in url and not "#" in url

static func failure(message: String) -> Dictionary: return {"ok":false,"error":message}

static func manifest_asset(release: Dictionary,repo: String) -> Dictionary:
	if release.get("draft",true)!=false or release.get("prerelease",true)!=false: return failure("此版本不是正式发行版")
	var tag:=str(release.get("tag_name",""))
	var found: Array=[]
	if not release.get("assets") is Array: return failure("发行版缺少附件")
	for asset: Variant in release.assets:
		if asset is Dictionary and asset.get("name")=="update.json": found.append(asset)
	if found.size()!=1: return failure("发行版缺少唯一的更新清单")
	if not release_url_valid(str(found[0].get("browser_download_url","")),repo,tag): return failure("更新清单地址与仓库不符")
	if int(found[0].get("size",0))<=0 or int(found[0].get("size",0))>65536: return failure("更新清单大小无效")
	return {"ok":true,"asset":found[0]}

static func validate(manifest: Dictionary,release: Dictionary,config: Dictionary) -> Dictionary:
	if manifest.get("schema")!=1: return failure("更新清单版本暂不支持")
	if manifest.get("package_name")!=config.get("package_name"): return failure("安装包不属于本游戏")
	var code: Variant=manifest.get("version_code")
	var size: Variant=manifest.get("size")
	if not (code is int or code is float) or int(code)!=code or code<=0: return failure("更新版本号无效")
	if not (size is int or size is float) or int(size)!=size or size<=0 or size>MAX_APK_BYTES: return failure("安装包大小无效")
	var tag:=str(release.get("tag_name",""))
	if manifest.get("tag_name")!=tag or str(manifest.get("version_name","")).is_empty(): return failure("更新版本信息不一致")
	var sha:=str(manifest.get("sha256",""))
	if not checksum_valid(sha): return failure("安装包校验值无效")
	var name:=str(manifest.get("apk_name",""))
	if not name.ends_with(".apk") or "/" in name or "\\" in name: return failure("安装包名称无效")
	var found: Array=[]
	for asset: Variant in release.get("assets",[]):
		if asset is Dictionary and asset.get("name")==name: found.append(asset)
	if found.size()!=1: return failure("发行版缺少对应的安装包")
	var asset: Dictionary=found[0]
	if asset.get("size")!=size: return failure("安装包大小与清单不符")
	if not release_url_valid(str(asset.get("browser_download_url","")),str(config.get("github_repository","")),tag): return failure("安装包地址与仓库不符")
	var digest: String=asset.get("digest","") if asset.get("digest") is String else ""
	if not digest.is_empty() and digest!="sha256:"+sha: return failure("GitHub 校验值与清单不符")
	return {"ok":true,"version_code":int(code),"version_name":str(manifest.version_name),"sha256":sha,"size":int(size),"url":str(asset.browser_download_url),"notes":str(release.get("body","")),"tag_name":tag}
