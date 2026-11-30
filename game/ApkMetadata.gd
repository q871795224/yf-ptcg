extends RefCounted
## Read AndroidManifest.xml without JavaObject instance-field access (unsupported by our Godot bridge).
const INVALID={"ok":false,"error":"无法读取 APK 的应用信息"}
const NONE=0xffffffff

static func read_apk(path: String) -> Dictionary:
	if not FileAccess.file_exists(path): return INVALID.duplicate()
	var zip:=ZIPReader.new()
	if zip.open(ProjectSettings.globalize_path(path))!=OK: return INVALID.duplicate()
	var bytes:=zip.read_file("AndroidManifest.xml") if zip.file_exists("AndroidManifest.xml") else PackedByteArray()
	zip.close()
	return parse_manifest(bytes)

static func matches(metadata: Dictionary,package_name: String,version_code: int) -> bool:
	return metadata.get("ok",false) and metadata.get("package_name")==package_name and metadata.get("version_code")==version_code

static func read_length(bytes: PackedByteArray,at: int,limit: int,utf8: bool) -> Array:
	var width:=1 if utf8 else 2
	if at+width>limit: return []
	var value:=int(bytes[at]) if utf8 else bytes.decode_u16(at)
	at+=width
	var high:=0x80 if utf8 else 0x8000
	if value&high:
		if at+width>limit: return []
		var low:=int(bytes[at]) if utf8 else bytes.decode_u16(at)
		value=((value&~high)<<(8 if utf8 else 16))|low
		at+=width
	return [value,at]

static func strings_from_pool(bytes: PackedByteArray,start: int,header: int,size: int) -> Array:
	if header<28: return []
	var count:=bytes.decode_u32(start+8)
	var flags:=bytes.decode_u32(start+16)
	var data_start:=bytes.decode_u32(start+20)
	if count>65536 or header+count*4>data_start or data_start>=size: return []
	var utf8:=bool(flags&0x100)
	var strings: Array=[]
	for index in count:
		var at:=start+data_start+bytes.decode_u32(start+header+index*4)
		var length:=read_length(bytes,at,start+size,utf8)
		if length.is_empty(): return []
		at=length[1]
		if utf8:
			length=read_length(bytes,at,start+size,true)
			if length.is_empty(): return []
			at=length[1]
		var byte_length: int=length[0]*(1 if utf8 else 2)
		var terminator:=1 if utf8 else 2
		if at+byte_length+terminator>start+size: return []
		strings.append(bytes.slice(at,at+byte_length).get_string_from_utf8() if utf8 else bytes.slice(at,at+byte_length).get_string_from_utf16())
	return strings

static func parse_manifest(bytes: PackedByteArray) -> Dictionary:
	if bytes.size()<8 or bytes.decode_u16(0)!=3 or bytes.decode_u16(2)!=8 or bytes.decode_u32(4)!=bytes.size(): return INVALID.duplicate()
	var strings: Array=[]
	var at:=8
	var metadata: Dictionary={}
	while at<bytes.size():
		if at+8>bytes.size(): return INVALID.duplicate()
		var kind:=bytes.decode_u16(at)
		var header:=bytes.decode_u16(at+2)
		var size:=bytes.decode_u32(at+4)
		if header<8 or size<header or at+size>bytes.size(): return INVALID.duplicate()
		if kind==1:
			strings=strings_from_pool(bytes,at,header,size)
			if strings.is_empty(): return INVALID.duplicate()
		elif kind==0x102:
			if size<36 or strings.is_empty(): return INVALID.duplicate()
			var name:=bytes.decode_u32(at+20)
			if name>=strings.size(): return INVALID.duplicate()
			if strings[name]=="manifest":
				var attribute_start:=16+bytes.decode_u16(at+24)
				var attribute_size:=bytes.decode_u16(at+26)
				var count:=bytes.decode_u16(at+28)
				if attribute_size!=20 or attribute_start<36 or attribute_start+count*20>size: return INVALID.duplicate()
				for index in count:
					var field:=at+attribute_start+index*20
					var ns:=bytes.decode_u32(field)
					var key:=bytes.decode_u32(field+4)
					var type:=bytes[field+15]
					var value:=bytes.decode_u32(field+16)
					if key>=strings.size(): return INVALID.duplicate()
					if strings[key]=="package" and ns==NONE and type==3 and value<strings.size(): metadata.package_name=strings[value]
					if ns<strings.size() and strings[ns]=="http://schemas.android.com/apk/res/android" and strings[key] in ["versionCode","versionCodeMajor"]:
						if type not in [0x10,0x11]: return INVALID.duplicate()
						metadata[strings[key]]=value
		at+=size
	if metadata.get("package_name","")=="" or int(metadata.get("versionCode",0))<=0: return INVALID.duplicate()
	metadata.version_code=int(metadata.get("versionCodeMajor",0))<<32|int(metadata.versionCode)
	metadata.ok=true
	return metadata
