"""Normalize Android manifest provider IDs, disable debugging, align and re-sign an APK."""
import argparse,os,struct,subprocess,tempfile,zipfile
from pathlib import Path
U32=0xffffffff

def _length(data,offset,utf8):
    unit=1 if utf8 else 2;fmt='<B' if utf8 else '<H';high=0x80 if utf8 else 0x8000
    value=struct.unpack_from(fmt,data,offset)[0];offset+=unit
    if value&high:
        low=struct.unpack_from(fmt,data,offset)[0];offset+=unit
        value=((value&(high-1))<<(8 if utf8 else 16))|low
    return value,offset

def _encode_length(value,utf8):
    if utf8:
        if value<128:return bytes([value])
        return bytes([(value>>8)|0x80,value&255])
    if value<32768:return struct.pack('<H',value)
    return struct.pack('<HH',(value>>16)|0x8000,value&65535)

def patch_manifest(data,package):
    kind,header,total=struct.unpack_from('<HHI',data,0)
    if kind!=3 or header!=8 or total!=len(data):raise ValueError('Unexpected Android binary XML header')
    chunks=[];offset=header;strings=None;pool_index=None
    while offset<total:
        t,h,size=struct.unpack_from('<HHI',data,offset)
        if size<h or offset+size>total:raise ValueError('Invalid XML chunk')
        chunk=bytearray(data[offset:offset+size]);chunks.append(chunk)
        if t==1:
            count,styles,flags,start,style_start=struct.unpack_from('<IIIII',chunk,8)
            if styles or style_start:raise ValueError('Styled manifest strings need review')
            utf8=bool(flags&0x100);strings=[]
            for index in range(count):
                pointer=start+struct.unpack_from('<I',chunk,h+index*4)[0]
                length,pointer=_length(chunk,pointer,utf8)
                if utf8:byte_length,pointer=_length(chunk,pointer,True)
                else:byte_length=length*2
                strings.append(bytes(chunk[pointer:pointer+byte_length]).decode('utf-8' if utf8 else 'utf-16-le'))
            pool_index=len(chunks)-1;pool_header=h;pool_flags=flags
        offset+=size
    if strings is None:raise ValueError('Missing string pool')
    changes=[]
    def string(index):return strings[index] if index!=U32 else ''
    def string_index(value):
        if value not in strings:strings.append(value)
        return strings.index(value)
    providers=[]
    for chunk in chunks:
        t=struct.unpack_from('<H',chunk,0)[0]
        if t!=0x102:continue
        name=string(struct.unpack_from('<I',chunk,20)[0])
        attribute_start,attribute_size,count=struct.unpack_from('<HHH',chunk,24)
        if attribute_size!=20:raise ValueError('Unsupported XML attribute size')
        attrs={}
        for index in range(count):
            base=16+attribute_start+index*attribute_size
            attr_name=string(struct.unpack_from('<I',chunk,base+4)[0])
            value_type=chunk[base+15];value=struct.unpack_from('<I',chunk,base+16)[0]
            attrs[attr_name]=(base,string(value) if value_type==3 else value)
        if name=='application' and 'debuggable'in attrs:
            base,value=attrs['debuggable'];struct.pack_into('<I',chunk,base+8,U32);chunk[base+15]=0x12;struct.pack_into('<I',chunk,base+16,0)
            if value:changes.append('application.debuggable=false')
        if name=='provider' and 'authorities'in attrs:
            clazz=attrs.get('name',(0,''))[1]
            expected=package+'.fileprovider' if clazz=='androidx.core.content.FileProvider' else (package+'.androidx-startup' if clazz=='androidx.startup.InitializationProvider' else None)
            if expected:
                base,old=attrs['authorities'];index=string_index(expected)
                struct.pack_into('<I',chunk,base+8,index);chunk[base+15]=3;struct.pack_into('<I',chunk,base+16,index)
                if old!=expected:changes.append(clazz+' authority corrected')
                providers.append(expected)
            else:providers.append(attrs['authorities'][1])
    if package+'.fileprovider'not in providers or len(providers)!=len(set(providers)):raise ValueError('File provider identities are not unique')
    encoded=[];offsets=[];cursor=0;utf8=bool(pool_flags&0x100)
    for s in strings:
        text=s.encode('utf-8' if utf8 else 'utf-16-le');length=len(s.encode('utf-16-le'))//2
        item=_encode_length(length,utf8)+(_encode_length(len(text),True) if utf8 else b'')+text+(b'\0' if utf8 else b'\0\0')
        offsets.append(cursor);encoded.append(item);cursor+=len(item)
    payload=b''.join(encoded);payload+=b'\0'*((-len(payload))%4)
    start=pool_header+len(strings)*4
    pool=bytearray(struct.pack('<HHIIIIII',1,pool_header,start+len(payload),len(strings),0,pool_flags&~1,start,0))
    if len(pool)!=pool_header:raise ValueError('Unsupported string pool header extension')
    pool.extend(struct.pack('<'+'I'*len(offsets),*offsets));pool.extend(payload);chunks[pool_index]=pool
    body=b''.join(chunks)
    return struct.pack('<HHI',3,8,8+len(body))+body,changes

def finalize(apk,package,tools,jdk,keystore,key_alias="androiddebugkey",password=None):
    password=password or os.environ.get('YF_PTCG_KEYSTORE_PASSWORD')
    if not password:raise ValueError('Set YF_PTCG_KEYSTORE_PASSWORD before signing')
    apk=Path(apk);tools=Path(tools);jdk=Path(jdk)
    env=dict(os.environ,YF_PTCG_APK_PASSWORD=password,JAVA_HOME=str(jdk),PATH=str(jdk/'bin')+os.pathsep+os.environ['PATH'])
    with tempfile.TemporaryDirectory(dir=apk.parent) as folder:
        folder=Path(folder);raw=folder/'normalized.apk';aligned=folder/'aligned.apk'
        with zipfile.ZipFile(apk) as old,zipfile.ZipFile(raw,'w') as new:
            if len(old.namelist())!=len(set(old.namelist())):raise ValueError('Duplicate APK entries')
            for info in old.infolist():
                if info.filename.upper().startswith('META-INF/') and (info.filename.upper().endswith(('.RSA','.DSA','.EC','.SF')) or info.filename.upper()=='META-INF/MANIFEST.MF'):continue
                data=old.read(info)
                if info.filename=='AndroidManifest.xml':data,changes=patch_manifest(data,package)
                new.writestr(info,data)
        subprocess.run([str(tools/'zipalign'),'-P','16','-f','4',str(raw),str(aligned)],check=True,capture_output=True)
        subprocess.run([str(tools/'apksigner'),'sign','--ks',str(keystore),'--ks-key-alias',key_alias,'--ks-pass','env:YF_PTCG_APK_PASSWORD','--key-pass','env:YF_PTCG_APK_PASSWORD',str(aligned)],env=env,check=True,capture_output=True)
        subprocess.run([str(tools/'apksigner'),'verify','--verbose',str(aligned)],env=env,check=True,capture_output=True)
        os.replace(aligned,apk)
    return changes

if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    for name in ['apk','tools','jdk','keystore']:parser.add_argument('--'+name,type=Path,required=True)
    parser.add_argument('--key-alias',default='androiddebugkey');parser.add_argument('--package',default='org.yfptcg.amidgame');a=parser.parse_args()
    print('\n'.join(finalize(a.apk,a.package,a.tools,a.jdk,a.keystore,a.key_alias)))
