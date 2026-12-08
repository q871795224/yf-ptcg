extends RefCounted

const PATH := "user://updates/runtime-content.save"
const MAX_BYTES := 65536
const Store = preload("res://LocalStore.gd")
const Manifest = preload("res://scripts/card_content/ContentManifest.gd")
const DEFAULT_BEAM := {"core":7.4,"glow":0.57,"ring_radius":47.0}

static func descriptor(raw: Variant, code: int, base_url: String) -> Dictionary:
	if not Manifest.keys(raw,["revision","client_version_code","name","size","sha256"]): return {}
	if not Manifest.integer(raw.revision,1,1000000) or raw.client_version_code!=code: return {}
	if raw.name!="runtime-content-%d-%d.json"%[code,int(raw.revision)]: return {}
	if not Manifest.integer(raw.size,1,MAX_BYTES) or not Manifest.matches("^[a-f0-9]{64}$",raw.sha256): return {}
	return {"revision":int(raw.revision),"size":int(raw.size),"sha256":raw.sha256,"url":base_url+"/"+raw.name}

static func valid(data: Variant, code: int) -> bool:
	if not Manifest.keys(data,["schema","revision","client_version_code","railgun"]): return false
	if data.schema!=1 or data.client_version_code!=code or not Manifest.integer(data.revision,1,1000000): return false
	var beam: Variant=data.railgun
	return Manifest.keys(beam,["core","glow","ring_radius"]) and bounded(beam.core,3.,12.) \
		and bounded(beam.glow,.1,.8) and bounded(beam.ring_radius,20.,64.)

static func bounded(value: Variant, low: float, high: float) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and value>=low and value<=high

static func installed(code: int) -> Dictionary:
	var data:=Store.read(PATH)
	return data if valid(data,code) else {}

static func apply(bytes: PackedByteArray, patch: Dictionary, code: int) -> String:
	if bytes.size()!=int(patch.size) or Manifest.hash_bytes(bytes)!=patch.sha256:
		return "内容补丁校验失败"
	var data: Variant=JSON.parse_string(bytes.get_string_from_utf8())
	if not valid(data,code) or data.revision!=patch.revision:
		return "内容补丁与当前版本不兼容"
	if int(data.revision)<=int(installed(code).get("revision",0)): return ""
	if DirAccess.make_dir_recursive_absolute(PATH.get_base_dir())!=OK or not Store.write(PATH,data):
		return "无法保存内容补丁，请检查存储空间"
	return ""
