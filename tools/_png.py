import zlib,struct,sys
def load(p):
    d=open(p,'rb').read(); i=8; idat=b''
    while i<len(d):
        n,t=struct.unpack('>I4s',d[i:i+8]); c=d[i+8:i+8+n]
        if t==b'IHDR': w,h,bd,ct=struct.unpack('>IIBB',c[:10])
        if t==b'IDAT': idat+=c
        i+=12+n
    assert bd==8 and ct==6
    raw=zlib.decompress(idat); bpp=4; st=w*bpp; rows=[]; prev=bytearray(st); o=0
    for y in range(h):
        f=raw[o]; line=bytearray(raw[o+1:o+1+st]); o+=1+st
        for x in range(st):
            a=line[x-bpp] if x>=bpp else 0; b=prev[x]; c=prev[x-bpp] if x>=bpp else 0
            if f==1: line[x]=(line[x]+a)&255
            elif f==2: line[x]=(line[x]+b)&255
            elif f==3: line[x]=(line[x]+(a+b)//2)&255
            elif f==4:
                pa=abs(b-c);pb=abs(a-c);pc=abs(a+b-2*c)
                pr=a if pa<=pb and pa<=pc else (b if pb<=pc else c)
                line[x]=(line[x]+pr)&255
        rows.append(line); prev=line
    return w,h,rows
if __name__=='__main__':
    for p in sys.argv[1:]:
        w,h,rows=load(p)
        al=[rows[y][x*4+3] for y in range(h) for x in range(w)]
        lum=[(rows[y][x*4]+rows[y][x*4+1]+rows[y][x*4+2])//3 for y in range(h) for x in range(w) if rows[y][x*4+3]>128]
        print(p,w,h,'alpha0',sum(1 for a in al if a<16),'alpha255',sum(1 for a in al if a>240),'of',len(al))
        import collections
        print(' lum hist',sorted(collections.Counter(l//32 for l in lum).items()))
        # ascii preview of alpha/lum
        for y in range(0,h,max(1,h//28)):
            print(''.join(' ' if rows[y][x*4+3]<64 else ('#' if (rows[y][x*4]+rows[y][x*4+1]+rows[y][x*4+2])//3>150 else '.') for x in range(0,w,max(1,w//90))))
