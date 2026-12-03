local Mailbox=(function()
-- Private diagnostic only. No game hooks, engine writes or turn controls.
local M={}
local function finite(n) return type(n)=="number" and n==n and math.abs(n)<math.huge end
local function id(n) return finite(n) and n>=0 and n<=2147483647 and n%1==0 end
function M.request(session,seq,frame,dt,x)
 if not id(session) or not id(seq) or seq<1 or not id(frame)
  or not finite(dt) or dt<.0005 or dt>.05 or type(x)~="table" then return end
 local items={"Q",session,seq,frame,string.format("%.9g",dt)}
 for i=1,8 do
  if not finite(x[i]) or math.abs(x[i])>1000000 then return end
  items[#items+1]=string.format("%.9g",x[i])
 end
 items[#items+1]="END\n"
 return table.concat(items," ")
end
function M.response(s,session,seq,frame)
 if type(s)~="string" or #s>256 then return end
 local n,q,f,torque,volts,cycles=s:match("^R (%d+) (%d+) (%d+) ([%+%-%d.eE]+) ([%+%-%d.eE]+) (%d+) END\r?\n$")
 if not n or tonumber(n)~=session or tonumber(q)~=seq or tonumber(f)~=frame then return end
 torque,volts,cycles=tonumber(torque),tonumber(volts),tonumber(cycles)
 if not finite(torque) or math.abs(torque)>1000000 or not finite(volts) or volts<0 or volts>1000
  or not finite(cycles) or cycles>=2^53 then return end
 return {torque=torque,volts=volts,cycles=cycles}
end
return M
end)()
local Persistent=(function()
-- Workspace experiment, ordinary preallocated files only.
-- Each frame gets its own never-reused cell. Read uses a seek to clear EOF.
local M={}
M.size=256
local function checksum(s)
 local h=0
 for i=1,#s do h=(h*31+s:byte(i))%65521 end
 return string.format("%05d",h)
end
function M.pack(s)
 if type(s)~="string" or #s==0 or #s>248 or s:find("[\r\n%z]") then return end
 return string.format("%03d",#s)..s..string.rep(" ",248-#s)..checksum(s)
end
function M.unpack(s)
 if type(s)~="string" or #s~=M.size then return end
 local bytes=s:sub(1,3)
 if not bytes:match("^%d%d%d$") then return end
 local n=tonumber(bytes)
 if n<1 or n>248 then return end
 local msg=s:sub(4,3+n)
 if s:sub(4+n,251)~=string.rep(" ",248-n) or s:sub(252)~=checksum(msg) then return end
 return msg
end
function M.open(request,reply,opener)
 opener=opener or io.open
 local q,err=opener(request,"r+b")
 if not q then return nil,err end
 local a,err=opener(reply,"rb")
 if not a then q:close();return nil,err end
 q:setvbuf("no");a:setvbuf("no")
 local ch={}
 function ch.send(seq,msg)
  local block=M.pack(msg)
  if not block or seq%1~=0 or seq<1 or seq>5000 then return end
  if not q:seek("set",(seq-1)*M.size) then return end
  if not q:write(block) then return end
  return q:flush()
 end
 function ch.poll(seq)
  if seq%1~=0 or seq<1 or seq>5000 then return end
  if not a:seek("set",(seq-1)*M.size) then return end
  return M.unpack(a:read(M.size))
 end
 function ch.close() q:close();a:close() end
 return ch
end
return M
end)()


-- T62: actual single rider, full scan model, same 6ms firmware timebase.
local H="euc_t62_firmware"
remove_hooks(H)
local session=_G.EUCT62Session;if not session then echo("Use /ls euc_t62_ride.lua");return end
local folder="data/euc_t25_launcher/"..session.."/"
local sid,dt,g0,scale=session,.006,13.734,.001*1.4^2
local w=get_world_state();local rules=get_game_rules()
if not w or w.game_type~=0 or w.replay_mode~=0 or not (rules.mod or ""):match("euc_t62_%a+%.tbm$") or w.match_frame~=0 then echo("Load /ls euc_t62_ride.lua first, at frame 0.");return end
if tonumber(rules.matchframes)~=4000 or tostring(rules.turnframes)~="10" then echo("T62 rules mismatch: matchframes="..tostring(rules.matchframes).." turnframes="..tostring(rules.turnframes));return end
local function centered(body,pedal) local p=get_body_info(0,body).pos;local x,y,z=get_obj_pos(pedal);return math.abs(p.x-x)<.025 and math.abs(p.y-y)<.025 and math.abs(p.z-z-.09336)<.08 end
if not centered(19,7) or not centered(20,9) then local r,l=get_body_info(0,19).pos,get_body_info(0,20).pos;local rx,ry,rz=get_obj_pos(7);local lx,ly,lz=get_obj_pos(9);echo(string.format("EUC spawn mismatch: R %.3f %.3f %.3f L %.3f %.3f %.3f",r.x-rx,r.y-ry,r.z-rz-.09336,l.x-lx,l.y-ly,l.z-lz-.09336));return end
local rotor={};for i=2,5 do rotor[#rotor+1]=i end;local chassis={0,1,6,7,8,9,14,15}
local rows,prev,pending,cycles,angle={},nil,nil,nil,0
local queued,expected,shift=0,0,false
local ch,err=Persistent.open(folder.."q.dat",folder.."a.dat",function(path,mode)return io.open(path,mode,true)end)
if not ch then echo("T62 relay unavailable: "..tostring(err));return end
local function v(x,y,z)return{x,y,z}end
local function get(fn,i)return v(fn(i))end
local function add(a,b)return v(a[1]+b[1],a[2]+b[2],a[3]+b[3])end
local function sub(a,b)return v(a[1]-b[1],a[2]-b[2],a[3]-b[3])end
local function mul(a,k)return v(a[1]*k,a[2]*k,a[3]*k)end
local function dot(a,b)return a[1]*b[1]+a[2]*b[2]+a[3]*b[3]end
local function cross(a,b)return v(a[2]*b[3]-a[3]*b[2],a[3]*b[1]-a[1]*b[3],a[1]*b[2]-a[2]*b[1])end
local function norm(a)return math.sqrt(dot(a,a))end
local function unit(a)local n=norm(a);assert(n>1e-8);return mul(a,1/n)end
-- Arbitrary axis force couples: torque about physical axle, zero net external force.
local function command(group,tau,axis)
 local ps,mean={},v(0,0,0)
 for _,i in ipairs(group) do local p=get(get_obj_pos,i);ps[#ps+1]={i,p};mean=add(mean,p)end;mean=mul(mean,1/#ps)
 local den=0;for _,p in ipairs(ps) do local r=sub(p[2],mean);p[2]=sub(r,mul(axis,dot(axis,r)));den=den+dot(p[2],p[2])end
 assert(den>1e-8,"collapsed force lever arm")
 for _,p in ipairs(ps) do local f=mul(cross(axis,p[2]),tau/den);set_obj_force(p[1],f[1],f[2],f[3])end
end
local function couple(tau)
 local p,mean={},v(0,0,0)
 for i=1,4 do p[i]=get(get_obj_pos,i+1);mean=add(mean,p[i])end;mean=mul(mean,.25)
 local a,b,d,e,f,g=0,0,0,0,0,0
 for i=1,4 do local r=sub(p[i],mean);p[i]=r;local x,y,z=r[1],r[2],r[3];a=a+y*y+z*z;b=b-x*y;d=d-x*z;e=e+x*x+z*z;f=f-y*z;g=g+x*x+y*y end
 local A,B,C=v(a,b,d),v(b,e,f),v(d,f,g);local det=dot(A,cross(B,C));assert(math.abs(det)>1e-9,"moment lever collapsed")
 local w=mul(add(add(mul(cross(B,C),tau[1]),mul(cross(C,A),tau[2])),mul(cross(A,B),tau[3])),1/det)
 local sum,moment=v(0,0,0),v(0,0,0)
 for i=1,4 do local force=cross(w,p[i]);set_obj_force(i+1,force[1],force[2],force[3]);sum=add(sum,force);moment=add(moment,cross(p[i],force))end
 return norm(sum)/((.001*1.4)),norm(sub(moment,tau))/(scale)
end

-- T54 validated flat-plane continuous toroidal contact.
local function tireContact()
 local hp=get(get_obj_pos,0)
 local ax=unit(cross(sub(get(get_obj_pos,2),get(get_obj_pos,4)),sub(get(get_obj_pos,3),get(get_obj_pos,5))))
 local n=v(0,0,1);local radial=sub(n,mul(ax,dot(ax,n)));local rn=norm(radial)
 -- At near-horizontal lean the torus contact direction is underdetermined.
 -- Native chassis collisions take over; regularize this limit rather than inject a singular force.
 local r=add(mul(radial,-(.26446/1.4)/math.max(rn,1e-6)),mul(n,-.05698/1.4))
 local pen=math.max(0,-(hp[3]/1.4+r[3]))
 local cv=add(mul(get(get_obj_linear_vel,0),1/1.4),cross(get(get_obj_angular_vel,0),r))
 local normal=pen>0 and math.max(0,100000*pen-700*cv[3]) or 0
 assert(pen<.06 and normal<12000,"continuous tire contact outside validated force range")
 local slip=v(cv[1],cv[2],0);local sn=norm(slip)
 local friction=mul(slip,-math.min(900,.9*normal/math.max(sn,1e-8)))
 local force=add(mul(n,normal),friction)
 return force,cross(r,force),{normal,pen*1000,sn,norm(friction),dot(friction,slip),math.deg(math.asin(math.max(-1,math.min(1,dot(ax,n)))))}
end
local function zero()for _,group in ipairs({rotor,chassis})do for _,i in ipairs(group)do pcall(set_obj_force,i,0,0,0)end end end
local function save(path)local f=Files.Open(path or "../data/euc_t62_firmware.csv",FILES_MODE_WRITE);if f then f:writeLine("frame,pitch_deg,omega_rad_s,torque_nm,applied_nm,guest_cycles,wait_ms,axle_error,radial_error,hub_y,hub_z,rfoot_x,rfoot_y,rfoot_z,lfoot_x,lfoot_y,lfoot_z,rfoot_local_x,rfoot_local_y,rfoot_gap,lfoot_local_x,lfoot_local_y,lfoot_gap,rider_com_proxy_y,rider_com_proxy_z,imu_ax_g,imu_ay_g,imu_az_g,gyro_pitch_dps,system_mass_kg,wheel_mass_kg,system_com_y,system_com_z,system_vy,system_vz,hub_vy,hub_vz,r_front_pad_gap,r_rear_pad_gap,l_front_pad_gap,l_rear_pad_gap,suspension_compression_m,suspension_velocity_mps,spring_N,bumpstop_N,shell_stator_angle_deg,fore_aft_error_mm,guide_force_N,tire_normal_N,tire_compression_mm,tire_slip_mps,tire_friction_N,tire_friction_power_W,tire_camber_deg,tire_force_residual_N,tire_moment_residual_Nm");for _,r in ipairs(rows)do f:writeLine(r)end;f:close()end end
local function finish(reason)_G.EUCT62Step=nil;_G.EUCT62Finish=nil;local g=get_game_rules();local w=get_world_state();if g and w and w.replay_mode==0 and (g.mod or ""):match("euc_t62_%a+%.tbm$") then zero() end;if ch then ch.close();ch=nil end;save();save("../"..folder.."ride.csv");remove_hooks(H);echo("T62: "..reason);local f=Files.Open("../"..folder.."stop.txt",FILES_MODE_WRITE);if f then f:writeLine(reason);f:close()end end
_G.EUCT62Finish=finish
local bodyMass={2.265297743,3.621240000,3.778800000,3.189992000,2.400840000,3.347960000,0.000009600,1.293824000,3.347960000,0.000009600,1.293824000,0.571824000,0.571824000,2.812400000,2.812400000,10.224605669,10.224605669,4.265190387,4.265190387,0.789120000,0.789120000}
local function wholeCOM()
 local m,y,z,vy,vz=0,0,0,0,0
 for i=0,17 do local mi=get_obj_mass(i)*1000;local _,py,pz=get_obj_pos(i);local _,uy,uz=get_obj_linear_vel(i);m=m+mi;y=y+mi*py;z=z+mi*pz;vy=vy+mi*uy;vz=vz+mi*uz end
 local wheelMass=m
 for i=18,25 do local mi=get_obj_mass(i)*1000;local _,py,pz=get_obj_pos(i);local _,uy,uz=get_obj_linear_vel(i);m=m+mi;y=y+mi*py;z=z+mi*pz;vy=vy+mi*uy;vz=vz+mi*uz end
 for i=0,20 do local mi=bodyMass[i+1];local p=get_body_info(0,i).pos;local _,uy,uz=get_body_linear_vel(0,i);m=m+mi;y=y+mi*p.y;z=z+mi*p.z;vy=vy+mi*uy;vz=vz+mi*uz end
 return {m,wheelMass,y/m,z/m,vy/m,vz/m}
end
local function sample(frame)
 local hp,cp=get(get_obj_pos,0),get(get_obj_pos,1);local hw,cw=get(get_obj_angular_vel,0),get(get_obj_angular_vel,1)
 local axis=unit(sub(get(get_obj_pos,9),get(get_obj_pos,7)));local pedalCenter=mul(add(get(get_obj_pos,7),get(get_obj_pos,9)),.5);local shellRadial=sub(cp,pedalCenter);local up=unit(sub(shellRadial,mul(axis,dot(shellRadial,axis))));local f=unit(cross(axis,up))
 local pa,pb=get(get_obj_pos,14),get(get_obj_pos,15);local stator=mul(add(pa,pb),.5);local stUp=unit(sub(pb,pa));local motorAxis=unit(sub(axis,mul(stUp,dot(axis,stUp))));local sw=mul(add(get(get_obj_angular_vel,14),get(get_obj_angular_vel,15)),.5);local omega=dot(sub(hw,sw),motorAxis)
 local radial=sub(cp,stator);local length=dot(radial,up);assert(length>.1,"collapsed spring axis");local springAxis=up;local compression=(.616-length)/1.4;local stv=mul(add(get(get_obj_linear_vel,14),get(get_obj_linear_vel,15)),.5);local relv=sub(sub(get(get_obj_linear_vel,1),stv),cross(cw,radial));local cd=-dot(relv,up)/1.4
 -- The real rails constrain translation transverse to the shell up axis. Passive finite stiffness, no position writes.
 local transverse=sub(radial,mul(up,length));local transverseV=sub(relv,mul(up,dot(relv,up)));local guideF=mul(add(mul(transverse,55000/1.4),mul(transverseV,450/1.4)),-1)
 local lever=sub(cp,pedalCenter)
 local spring=math.max(0,45432.525951557*(.0034+compression)+761.24567474048*cd);local bump=math.max(0,compression-(.0935-.018));local top=math.max(0,.005-compression)
 -- Passive rebound bumper: engage 5 mm before full extension, linearized
 -- stiffness avoids the old quadratic force spike after large overshoot.
 local extensionStop=220000*top+1500*math.min(1,top/.005)*math.max(0,-cd)
 local stop=12000*(bump/.018)^2+2500*math.min(1,bump/.018)*math.max(0,cd)-extensionStop
 local guideTorque=mul(cross(radial,add(guideF,mul(up,spring+stop))),-1);local guideCouple=mul(cross(guideTorque,lever),1/dot(lever,lever))
 local sv=add(get(get_obj_linear_vel,1),cross(cw,mul(up,-.406)));local acc=v(0,0,0)
 if prev then assert(frame==prev.frame+1,"physics frame skipped");acc=mul(sub(sv,prev.vel),1/dt);angle=angle+.5*(prev.omega+omega)*dt end
 local spec=mul(add(acc,v(0,0,g0)),1/g0);local values={angle,omega,dot(spec,f),dot(spec,axis),dot(spec,up),dot(cw,f)*180/math.pi,dot(cw,axis)*180/math.pi,dot(cw,up)*180/math.pi}
 local pitch=math.atan2(-f[3],up[3])*180/math.pi;local ae=norm(sub(stator,hp));local re=0;for i=2,5 do re=math.max(re,math.abs(norm(sub(get(get_obj_pos,i),hp))-.25))end
 assert(ae<.07 and re<.07 and compression>=-.006 and compression<.12,string.format("structural limit: axle %.2fmm tire %.2fmm stroke %.2fmm",ae/1.4*1000,re/1.4*1000,compression*1000))
  local function foot(i,pedal)
  local body=get_body_info(0,i);assert(body and body.pos,"rider foot missing");local pt=v(body.pos.x,body.pos.y,body.pos.z);local localp=sub(pt,get(get_obj_pos,pedal));local half=(body.sides and body.sides.z or .08)*.5
  return {pt[1],pt[2],pt[3],dot(localp,axis),dot(localp,f),dot(localp,up)-.05-half}
 end
 local function padGap(leg,id,sgn) local p=get_body_info(0,leg).pos;local d=sub(v(p.x,p.y,p.z),get(get_obj_pos,id));return sgn*dot(d,f)-.045-.13 end
 local pads={padGap(18,10,-1),padGap(18,11,1),padGap(17,12,-1),padGap(17,13,1)}
 local rf,lf=foot(19,7),foot(20,9);local core=get_body_info(0,3).pos;local cm=wholeCOM();local _,vy,vz=get_obj_linear_vel(0)
 prev={frame=frame,vel=sv,omega=omega};return {frame=frame,seq=frame+1,axis=axis,values=values,pitch=pitch,omega=omega,ae=ae,re=re,hp=hp,rf=rf,lf=lf,core=core,cm=cm,vy=vy,vz=vz,pads=pads,motorAxis=motorAxis,springAxis=springAxis,guideF=guideF,guideCouple=guideCouple,susp={compression,cd,spring,stop,math.deg(math.acos(math.max(-1,math.min(1,dot(up,stUp))))),dot(radial,f)/1.4*1000,norm(guideF)},t=os.clock_real()}
end
local function tick()
 local w,g=get_world_state(),get_game_rules();if not w or not g or w.game_type~=0 or w.replay_mode~=0 or not (g.mod or ""):match("euc_t62_%a+%.tbm$") then finish("left test");return end
 if not players_accept_input() then return end
 if w.match_frame~=expected then finish("external frame change: expected "..expected..", got "..w.match_frame);return end
 if queued==0 then return end
 if not pending then
  pending=sample(w.match_frame);local p=pending;local req=assert(Mailbox.request(sid,p.seq,p.frame,dt,p.values));assert(ch.send(p.seq,(req:gsub("[\r\n]+$",""))),"request write failed")
 end
 local p=pending;assert(w.match_frame==p.frame,"external frame advance during firmware exchange")
 local raw=ch.poll(p.seq);local r=raw and Mailbox.response(raw.."\n",sid,p.seq,p.frame)
 if not r then if os.clock_real()-p.t>5 then finish("firmware reply timeout; physics paused")end;return end
 if cycles then assert(r.cycles-cycles==432000,"firmware clock mismatch")end;cycles=r.cycles
 local applied=r.torque;local cf,ct,td=tireContact();local hf=mul(cf,.001*1.4);set_obj_force(0,hf[1],hf[2],hf[3]);local fe,te=couple(mul(add(ct,mul(p.motorAxis,applied)),scale))
 -- Ideal torsional load transfer through the sliding guide; motor reaction is applied as a shell force couple.
 -- Spring stays between stator and shell. The stator receives no second motor torque.
 local sf=mul(add(mul(p.springAxis,p.susp[3]+p.susp[4]),p.guideF),.001*1.4);local gc=mul(p.guideCouple,.001*1.4)
 local group={1,6,7,8,9};local center=v(0,0,0);local points={};for _,i in ipairs(group)do local x=get(get_obj_pos,i);points[i]=x;center=add(center,x)end;center=mul(center,1/#group)
 local den=0;for _,i in ipairs(group)do local rr=sub(points[i],center);rr=sub(rr,mul(p.motorAxis,dot(rr,p.motorAxis)));points[i]=rr;den=den+dot(rr,rr)end;assert(den>1e-8,"shell reaction lever collapsed")
 for _,i in ipairs(group)do local tf=mul(cross(p.motorAxis,points[i]),-applied*scale/den);if i==1 then tf=add(tf,add(sf,gc)) elseif i==7 or i==9 then tf=sub(tf,mul(gc,.5)) end;set_obj_force(i,tf[1],tf[2],tf[3])end
 local stf=mul(sf,-.5);set_obj_force(14,stf[1],stf[2],stf[3]);set_obj_force(15,stf[1],stf[2],stf[3])
  local out=string.format("%d,%.8g,%.8g,%.8g,%.8g,%d,%.4f,%.8g,%.8g,%.8g,%.8g",p.frame,p.pitch,p.omega,r.torque,applied,cycles,(os.clock_real()-p.t)*1000,p.ae,p.re,p.hp[2],p.hp[3]);for _,x in ipairs({p.rf[1],p.rf[2],p.rf[3],p.lf[1],p.lf[2],p.lf[3],p.rf[4],p.rf[5],p.rf[6],p.lf[4],p.lf[5],p.lf[6],p.core.y,p.core.z,p.values[3],p.values[4],p.values[5],p.values[7]})do out=out..string.format(",%.8g",x)end;for _,x in ipairs({p.cm[1],p.cm[2],p.cm[3],p.cm[4],p.cm[5],p.cm[6],p.vy,p.vz}) do out=out..string.format(",%.8g",x) end;for _,x in ipairs(p.pads) do out=out..string.format(",%.8g",x) end;for _,x in ipairs(p.susp) do out=out..string.format(",%.8g",x) end;for _,x in ipairs(td) do out=out..string.format(",%.8g",x) end;out=out..string.format(",%.8g,%.8g",fe,te);rows[#rows+1]=out;pending=nil
 if p.frame%10==0 then save()end
 if p.frame>=3999 then finish("4000-sample limit reached");return end
 queued=queued-1;expected=p.frame+1
 step_game(true,true)
end
add_hook("post_draw3d",H,function()local ok,e=pcall(tick);if not ok then finish(tostring(e))end end)
-- Queue on key-down, never depend on key-up for triggering a turn.
local function isspace(k,code)return k==32 or code==44 end
local function isshift(k,code)return k==303 or k==304 or code==225 or code==229 end
local function manualActive()local w,g=get_world_state(),get_game_rules();return w and g and w.game_type==0 and w.replay_mode==0 and (g.mod or ""):match("euc_t62_%a+%.tbm$") end
local function queue(n)
 if not manualActive() then return false end
 if queued~=0 or pending then return false end
 queued=n;echo("T62 queued "..n.." frame(s)");return true
end
_G.EUCT62Step=queue
add_hook("key_down",H,function(k,code)
 if not manualActive() then return end
 if isshift(k,code) then shift=true;return end
 if isspace(k,code) or k==110 or k==78 then queue((get_keyboard_shift()~=0 or k==110 or k==78) and 1 or 10);return 1 end
end)
add_hook("key_up",H,function(k,code)
 if not manualActive() then return end
 if isshift(k,code) then shift=false;return end
 if isspace(k,code) or k==110 or k==78 then return 1 end
end)
-- The post_draw3d mod/replay guard handles exit; avoid transient leave_game events.
echo("EUC ready: Space = 10 physics frames; Shift+Space = 1.")
