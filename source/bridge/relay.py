from pathlib import Path
import sys,time,math,traceback,csv
from native_session import boot
root=Path(sys.argv[1]);limit=5000;size=256;session=int(sys.argv[2])

def checksum(s):
 h=0
 for b in s:h=(h*31+b)%65521
 return f'{h:05d}'.encode()
def unpack(b):
 if len(b)!=size or not b[:3].isdigit():return None
 n=int(b[:3]);s=b[3:3+n]
 if not 1<=n<=248 or b[3+n:251]!=b' '*(248-n) or b[251:]!=checksum(s):return None
 return s.decode('ascii')
def pack(s):
 b=s.encode('ascii');assert 0<len(b)<=248
 return f'{len(b):03d}'.encode()+b+b' '*(248-len(b))+checksum(b)
(root/'q.dat').write_bytes(bytes(limit*size));(root/'a.dat').write_bytes(bytes(limit*size))
s=p=f=None
try:
 s,p,f,sid,cy=boot(root/'native.log',session);assert sid==session; origin=cy
 (root/'ready.txt').write_text('READY')
 with open(root/'q.dat','rb',buffering=0) as q,open(root/'a.dat','r+b',buffering=0) as a,open(root/'relay.csv','w',newline='') as l:
  w=csv.writer(l);w.writerow(['seq','frame','torque_nm','guest_cycles','service_ms','actual_guest_cycles','clock_overrun_cycles']);l.flush()
  for i in range(1,limit+1):
   end=time.monotonic()+1800
   while True:
    q.seek((i-1)*size);msg=unpack(q.read(size))
    if msg:break
    if time.monotonic()>end or (root/'stop.txt').exists():raise TimeoutError(f'no request {i}')
    time.sleep(.001)
   fields=msg.split();assert len(fields)==14 and fields[:3]==['Q',str(session),str(i)] and int(fields[3])==i-1 and fields[-1]=='END' and float(fields[4])==.006,fields
   assert all(math.isfinite(float(x)) for x in fields[5:13]);t=time.perf_counter();s.send(('T '+str(sid)+' '+str(i)+' '+' '.join(fields[5:13])).encode());r=s.recv(512).decode().split();assert len(r)>=8 and r[:3]==['T',str(sid),str(i)],r;actual,target=int(r[5]),int(r[6]);assert target==origin+i*432000 and 0<=actual-target<=64,r;cy=target;r=['R',str(sid+i),r[3],r[4],str(cy)];assert math.isfinite(float(r[2])) and math.isfinite(float(r[3]))
   a.seek((i-1)*size);a.write(pack('R '+str(session)+' '+str(i)+' '+fields[3]+' '+' '.join(r[2:])+' END'));w.writerow([i,fields[3],r[2],cy,(time.perf_counter()-t)*1000,actual,actual-target]);l.flush()
 (root/'status.txt').write_text('PASS all requests')
except Exception as e:
 (root/'status.txt').write_text('STOP '+repr(e));traceback.print_exc()
finally:
 if s:s.close()
 if p:p.terminate();p.wait(timeout=5)
 if f:f.close()
