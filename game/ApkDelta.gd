extends RefCounted

const CHUNK := 1024 * 1024

static func matches(path: String, size: int, sha: String) -> bool:
	var input := FileAccess.open(path,FileAccess.READ)
	if input==null or input.get_length()!=size: return false
	input.close()
	return FileAccess.get_sha256(path)==sha

static func restore(base_path: String,patch_path: String,output_path: String,size: int) -> bool:
	var base := FileAccess.open(base_path,FileAccess.READ)
	var patch := FileAccess.open(patch_path,FileAccess.READ)
	if base==null or patch==null: return false
	if patch.get_buffer(8)!=PackedByteArray([89,70,65,80,75,68,49,0]): return false
	var output := FileAccess.open(output_path,FileAccess.WRITE)
	if output==null: return false
	var produced := 0
	while patch.get_position()<patch.get_length():
		if patch.get_length()-patch.get_position()<9: return false
		var kind := patch.get_8()
		var offset := patch.get_32()
		var count := patch.get_32()
		if count<=0 or count>size-produced: return false
		var source := patch
		if kind==1:
			if offset+count>base.get_length(): return false
			source=base
			source.seek(offset)
		elif kind!=0 or offset!=0 or patch.get_position()+count>patch.get_length():
			return false
		produced+=count
		while count>0:
			var step := mini(CHUNK,count)
			var bytes := source.get_buffer(step)
			if bytes.size()!=step or not output.store_buffer(bytes): return false
			count-=step
	output.close()
	return produced==size
