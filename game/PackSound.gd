extends AudioStreamPlayer

var clips: Dictionary={}
func cue(kind: String) -> void:
	if not clips.has(kind):
		var rate:=22050
		var length:=.36 if kind=="foil" else (.21 if kind=="tear" else .065)
		var samples:=PackedByteArray()
		samples.resize(roundi(rate*length)*2)
		var noise:=RandomNumberGenerator.new()
		noise.seed=714
		for i in samples.size()/2:
			var t:=float(i)/rate
			var envelope:=minf(1.,t/.006)*exp(-5.*t/length)*(1.-t/length)
			var tone:=noise.randf_range(-1.,1.)*(.45+.55*pow(sin(t*108.),2))
			if kind=="foil":
				tone=.48*sin(TAU*659.25*t)+.30*sin(TAU*987.77*t)+.22*sin(TAU*1318.51*t)
			samples.encode_s16(i*2,roundi(tone*envelope*6200))
		var clip:=AudioStreamWAV.new()
		clip.format=AudioStreamWAV.FORMAT_16_BITS
		clip.mix_rate=rate
		clip.data=samples
		clips[kind]=clip
	stream=clips[kind]
	play()
