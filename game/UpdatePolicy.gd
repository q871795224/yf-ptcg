extends RefCounted
## The trusted manifest is read from this repository's latest public Release.
const MAX_APK_BYTES:=512*1024*1024
const RuntimeContent=preload("res://RuntimeContent.gd")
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
	var result:={"ok":true,"version_code":int(code),"version_name":version,"sha256":sha,"size":int(size),"url":url,"release_page":page,"notes":str(manifest.get("notes","完整更新内容见发行说明。")),"tag_name":tag}

	var content:=RuntimeContent.descriptor(manifest.get("content"),int(config.get("version_code",0)),url.get_base_dir())
	if not content.is_empty(): result.content=content

	var patch: Variant=manifest.get("delta")
	if patch is Dictionary:
		var base_code: Variant=patch.get("base_version_code")
		var base_size: Variant=patch.get("base_size")
		var patch_size: Variant=patch.get("size")
		var patch_name:=str(patch.get("name",""))
		pattern.compile("^[A-Za-z0-9_.-]+[.]apkd$")
		if patch.get("format")=="yf-apkd-1" and integer_between(base_code,1,int(code)-1) \
			and integer_between(base_size,1,MAX_APK_BYTES) and integer_between(patch_size,1,int(size)-1) \
			and checksum_valid(str(patch.get("base_sha256",""))) and checksum_valid(str(patch.get("sha256",""))) \
			and pattern.search(patch_name)!=null:
			result.delta={"base_version_code":int(base_code),"base_size":int(base_size),"base_sha256":patch.base_sha256,
				"size":int(patch_size),"sha256":patch.sha256,"url":url.get_base_dir()+"/"+patch_name.uri_encode()}
	return result

static func integer_between(value: Variant, minimum: int, maximum: int) -> bool:
	return (value is int or value is float) and value>=minimum and value<=maximum and int(value)==value
