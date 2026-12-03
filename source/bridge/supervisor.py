from pathlib import Path
import subprocess,time,sys,os
root=Path(sys.argv[1]); root.mkdir(exist_ok=True); here=Path(__file__).parent
last=None; proc=None; old=None
(root/'supervisor.txt').write_text(str(os.getpid()))
while not (root/'shutdown.txt').exists():
 try:
  req=(root/'request.txt').read_text().strip()
  if req.isdigit() and 0<int(req)<2147483647 and req!=last:
   if proc and proc.poll() is None:
    (old/'stop.txt').write_text('new session requested')
    try: proc.wait(timeout=10)
    except subprocess.TimeoutExpired: time.sleep(.1);continue
   folder=root/req;folder.mkdir(exist_ok=False)
   with open(folder/'process.log','w') as log:
    proc=subprocess.Popen([sys.executable,str(here/'relay.py'),str(folder),req],stdout=log,stderr=log,creationflags=subprocess.CREATE_NO_WINDOW)
   old=folder;last=req
 except FileNotFoundError:pass
 except FileExistsError:last=req
 except Exception as e:(root/'supervisor-error.txt').write_text(repr(e))
 time.sleep(.05)
if proc and proc.poll() is None:
 (old/'stop.txt').write_text('launcher shutdown');proc.wait(timeout=10)
