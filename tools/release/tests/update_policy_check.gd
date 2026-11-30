extends SceneTree
const Policy=preload("res://UpdatePolicy.gd")
var checks:=0
var failed:=false
func check(value: bool,label: String) -> void:
	checks+=1
	if not value: failed=true; push_error("UPDATE_POLICY_FAILED "+label)
func _initialize() -> void:
	var repo:="q871795224/yf-ptcg"
	var prefix:="https://github.com/"+repo+"/releases/download/v0.18.0/"
	var sha:="a".repeat(64)
	var config:={"github_repository":repo,"package_name":"org.yfptcg.amidgame","version_code":17}
	var manifest:={"schema":1,"package_name":config.package_name,"tag_name":"v0.18.0","version_name":"0.18.0","version_code":18,"apk_name":"PTCG-A.apk","size":100,"sha256":sha}
	var release:={"draft":false,"prerelease":false,"tag_name":"v0.18.0","body":"Release notes","assets":[{"name":"update.json","size":400,"browser_download_url":prefix+"update.json"},{"name":"PTCG-A.apk","size":100,"digest":"sha256:"+sha,"browser_download_url":prefix+"PTCG-A.apk"}]}
	check(Policy.manifest_asset(release,repo).ok,"select unique manifest")
	var valid:=Policy.validate(manifest,release,config)
	check(valid.ok and valid.version_code==18 and valid.notes=="Release notes","new release metadata")
	for pair: Array in [["schema",2],["package_name","other.app"],["version_code",18.5],["version_code",-1],["version_code","18"],["sha256","bad"],["size",0],["size",999999999],["apk_name","../PTCG-A.apk"],["tag_name","v0.19.0"]]:
		var changed:=manifest.duplicate(true); changed[pair[0]]=pair[1]
		check(not Policy.validate(changed,release,config).ok,"reject manifest field "+str(pair[0]))
	for pair: Array in [["draft",true],["prerelease",true],["assets",[]]]:
		var changed:=release.duplicate(true); changed[pair[0]]=pair[1]
		check(not Policy.manifest_asset(changed,repo).ok,"reject incomplete or nonstable release")
	var changed:=release.duplicate(true); changed.assets[1].browser_download_url="http://github.com/"+repo+"/releases/download/v0.18.0/PTCG-A.apk"
	check(not Policy.validate(manifest,changed,config).ok,"reject HTTP download")
	changed=release.duplicate(true);changed.assets[1].browser_download_url="https://github.com/other/project/releases/download/v0.18.0/PTCG-A.apk"
	check(not Policy.validate(manifest,changed,config).ok,"reject another repository")
	changed=release.duplicate(true);changed.assets[1].digest="sha256:"+"b".repeat(64)
	check(not Policy.validate(manifest,changed,config).ok,"reject mismatched GitHub digest")
	changed=release.duplicate(true);changed.assets.append(changed.assets[1].duplicate())
	check(not Policy.validate(manifest,changed,config).ok,"reject duplicate APK name")
	check(not Policy.repository_valid("owner/../repo") and not Policy.repository_valid("http://host/repo"),"validate configured repository")
	if not failed: print("UPDATE_POLICY_PASS checks=",checks)
	quit(1 if failed else 0)
