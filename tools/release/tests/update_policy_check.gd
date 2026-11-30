extends SceneTree
const Policy=preload("res://UpdatePolicy.gd")
var checks:=0
var failed:=false
func check(value: bool,label: String) -> void:
	checks+=1
	if not value: failed=true; push_error("UPDATE_POLICY_FAILED "+label)
func _initialize() -> void:
	var config:={"github_repository":"q871795224/yf-ptcg","package_name":"org.yfptcg.amidgame","version_code":17}
	var manifest:={"schema":1,"package_name":config.package_name,"tag_name":"v0.18.0","version_name":"0.18.0","version_code":18,"apk_name":"PTCG-A.apk","size":100,"sha256":"a".repeat(64),"notes":"Release notes"}
	var valid:=Policy.validate(manifest,config)
	check(valid.ok and valid.version_code==18 and valid.notes=="Release notes","new release metadata")
	check(valid.url=="https://github.com/q871795224/yf-ptcg/releases/download/v0.18.0/PTCG-A.apk","download bound to configured repository and tag")
	check(valid.release_page=="https://github.com/q871795224/yf-ptcg/releases/tag/v0.18.0","release notes link")
	for pair: Array in [["schema",2],["package_name","other.app"],["version_code",18.5],["version_code",-1],["version_code","18"],["sha256","bad"],["size",0],["size",999999999],["apk_name","../PTCG-A.apk"],["apk_name","app.exe"],["tag_name","v0.19.0"],["version_name",""],["version_name","0.18.0?url=other"]]:
		var changed:=manifest.duplicate(true); changed[pair[0]]=pair[1]
		check(not Policy.validate(changed,config).ok,"reject manifest field "+str(pair[0]))
	var changed_config:=config.duplicate();changed_config.github_repository="owner/../repo"
	check(not Policy.validate(manifest,changed_config).ok,"reject invalid repository")
	var injected:=manifest.duplicate();injected.url="http://evil.test/app.apk"
	check(Policy.validate(injected,config).url==valid.url,"external download URL is never consumed")
	var old:=manifest.duplicate();old.erase("notes")
	check(Policy.validate(old,config).ok,"support original schema without release notes")
	check(not Policy.repository_valid("owner/../repo") and not Policy.repository_valid("http://host/repo"),"validate configured repository")
	if not failed: print("UPDATE_POLICY_PASS checks=",checks)
	quit(1 if failed else 0)
