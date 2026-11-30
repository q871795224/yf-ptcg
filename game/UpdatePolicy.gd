extends RefCounted
## The trusted manifest is read from this repository's latest public Release.
const MAX_APK_BYTES:=512*1024*1024
static func repository_valid(repo: String) -> bool:
	var pattern:=RegEx.new();pattern.compile("^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$")
	return pattern.search(repo)!=null and not ".." in repo
static func checksum_valid(value: String) -> bool:
	var pattern:=RegEx.new();pattern.compile("^[a-f0-9]{64}$")
	return pattern.search(value)!=null
static func failure(message: String) -> Dictionary: return {"ok":false,"error":message}
static func validate(manifest: Dictionary,config: Dictionary) -> Dictionary:
	if manifest.get("schema")!=1: return failure("更新清单版本暂不支持")
	if manifest.get("package_name")!=config.get("package_name"): return failure("安装包不属于本游戏")
	var repo:=str(config.get("github_repository",""))
	if not repository_valid(repo): return failure("更新仓库配置无效")
	var code: Variant=manifest.get("version_code")
	var size: Variant=manifest.get("size")
	if not (code is int or code is float) or int(code)!=code or code<=0: return failure("更新版本号无效")
	if not (size is int or size is float) or int(size)!=size or size<=0 or size>MAX_APK_BYTES: return failure("安装包大小无效")
	var version:=str(manifest.get("version_name",""))
	var tag:=str(manifest.get("tag_name",""))
	var pattern:=RegEx.new();pattern.compile("^[0-9]+\\.[0-9]+\\.[0-9]+(?:-[A-Za-z0-9.-]+)?$")
	if pattern.search(version)==null or tag!="v"+version: return failure("更新版本信息不一致")
	var sha:=str(manifest.get("sha256",""))
	if not checksum_valid(sha): return failure("安装包校验值无效")
	var name:=str(manifest.get("apk_name",""))
	if not name.ends_with(".apk") or "/" in name or "\\" in name or name.is_empty(): return failure("安装包名称无效")
	var page:="https://github.com/"+repo+"/releases/tag/"+tag.uri_encode()
	var url:="https://github.com/"+repo+"/releases/download/"+tag.uri_encode()+"/"+name.uri_encode()
	return {"ok":true,"version_code":int(code),"version_name":version,"sha256":sha,"size":int(size),"url":url,"release_page":page,"notes":str(manifest.get("notes","完整更新内容见发行说明。")),"tag_name":tag}
