extends SceneTree
var checks:=0
func check(value: bool,label: String) -> void:
	checks+=1
	if not value: push_error("APK_METADATA_FAILED "+label);quit(1);assert(value,label)
func _initialize() -> void:
	var script: Script=load("res://ApkMetadata.gd")
	check(script!=null,"APK metadata reader is available")
	if script==null: return
	check(script.read_length(PackedByteArray([0x81,0x2c]),0,2,true)==[300,2],"extended UTF-8 length")
	check(script.read_length(PackedByteArray([1,0x80,0x34,0x12]),0,4,false)==[0x11234,4],"extended UTF-16 length")
	var args:=OS.get_cmdline_user_args()
	var result: Dictionary=script.read_apk(args[0])
	check(result.get("ok",false),"read actual Android binary manifest")
	check(result.get("package_name")=="org.yfptcg.amidgame","actual Android package")
	check(result.get("version_code")==int(args[1]),"actual Android version code")
	check(script.matches(result,"org.yfptcg.amidgame",int(args[1])),"matching package accepted")
	check(not script.matches(result,"wrong.app",int(args[1])),"wrong app rejected")
	check(not script.matches(result,"org.yfptcg.amidgame",int(args[1])+1),"wrong version rejected")
	check(not script.read_apk(args[0]+".missing").ok,"missing APK rejected")
	var zip:=ZIPReader.new();check(zip.open(args[0])==OK,"open test APK")
	var manifest:=zip.read_file("AndroidManifest.xml");zip.close()
	for length in [0,7,31,manifest.size()-1]:
		check(not script.parse_manifest(manifest.slice(0,length)).ok,"truncated binary manifest rejected "+str(length))
	print("APK_METADATA_PASS checks=",checks)
	quit()
