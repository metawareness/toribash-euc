-- T54 continuous tire contact: flat ground, isolated rotor, no firmware or rider.
-- No position, orientation, velocity, or balance overrides.
local H="euc_t54_contact";remove_hooks(H)
for i=25,53 do remove_hooks("euc_t"..i.."_launcher") end
remove_hooks("euc_t53_fit_launcher")
for i=48,53 do local f=_G["EUCT"..i.."Finish"];if f then f("T54 tire lab") end end
for _,n in ipairs({4,6,10})do remove_hooks("euc_t52_tire"..n)end
local L,M,dt=1.4,.001,.006
local major,minor=.26446/L,.05698/L
local k,c,mu,cs=100000,700,.9,900 -- provisional lab parameters, not measured tire data
local function v(x,y,z)return{x,y,z}end
local function add(a,b)return v(a[1]+b[1],a[2]+b[2],a[3]+b[3])end
local function sub(a,b)return v(a[1]-b[1],a[2]-b[2],a[3]-b[3])end
local function mul(a,k)return v(a[1]*k,a[2]*k,a[3]*k)end
local function dot(a,b)return a[1]*b[1]+a[2]*b[2]+a[3]*b[3]end
local function cross(a,b)return v(a[2]*b[3]-a[3]*b[2],a[3]*b[1]-a[1]*b[3],a[1]*b[2]-a[2]*b[1])end
local function norm(a)return math.sqrt(dot(a,a))end
local function unit(a)local n=norm(a);assert(n>1e-8,"degenerate vector");return mul(a,1/n)end
local function pos(i)return v(get_obj_pos(i))end
local function setf(i,f)set_obj_force(i,f[1],f[2],f[3])end
local function active()local g=get_game_rules();return g and (g.mod or ""):match("euc_t54_contact%.tbm$")end
local rows,last,start={},-1,os.clock_real()
local function save()
 local f=Files.Open("../data/euc_t54_contact.csv",FILES_MODE_WRITE)
 if f then f:writeLine("frame,load_N,drive_Nm,normal_N,penetration_mm,slip_mps,friction_N,hub_z_m,hub_y_m,vy_mps,omega_rad_s,camber_deg,node_error_mm,force_residual_N,moment_residual_Nm,friction_power_W");for _,r in ipairs(rows)do f:writeLine(r)end;f:close()end
end
local function finish(reason)
 if active() then for i=0,4 do pcall(set_obj_force,i,0,0,0)end end
 save();remove_hooks(H);echo("T54 contact: "..reason)
end
-- Solve J*w=tau using the actual node positions. Forces w cross r sum to zero
-- and produce the desired 3D moment; total translational contact force is applied at hub.
local function couple(tau)
 local p,mean={},v(0,0,0)
 for i=1,4 do p[i]=pos(i);mean=add(mean,p[i])end;mean=mul(mean,.25)
 local a,b,d,e,f,g=0,0,0,0,0,0
 for i=1,4 do local r=sub(p[i],mean);p[i]=r;local x,y,z=r[1],r[2],r[3];a=a+y*y+z*z;b=b-x*y;d=d-x*z;e=e+x*x+z*z;f=f-y*z;g=g+x*x+y*y end
 local A,B,C=v(a,b,d),v(b,e,f),v(d,f,g);local det=dot(A,cross(B,C));assert(math.abs(det)>1e-9,"moment lever collapsed")
 local w=mul(add(add(mul(cross(B,C),tau[1]),mul(cross(C,A),tau[2])),mul(cross(A,B),tau[3])),1/det)
 local sum,moment=v(0,0,0),v(0,0,0)
 for i=1,4 do local force=cross(w,p[i]);setf(i,force);sum=add(sum,force);moment=add(moment,cross(p[i],force))end
 return norm(sum)/(M*L),norm(sub(moment,tau))/(M*L*L)
end
local function tick()
 local w=get_world_state()
 if not active() then if os.clock_real()-start>15 then finish("load timeout")end;return end
 if not w or w.game_type~=0 or w.replay_mode~=0 then finish("left lab");return end
 if not players_accept_input() or w.match_frame==last then return end
 last=w.match_frame
 local hp=pos(0);local axis=unit(cross(sub(pos(1),pos(3)),sub(pos(2),pos(4))))
 local n=v(0,0,1);local radial=sub(n,mul(axis,dot(axis,n)));local rn=norm(radial)
 assert(rn>.15,"wheel nearly horizontal; flat test ended")
 -- Lowest point of a circular toroidal envelope, independent of spin angle.
 local r=add(mul(radial,-major/rn),mul(n,-minor))
 local h=hp[3]/L;local pen=math.max(0,-(h+r[3]))
 local omega=v(get_obj_angular_vel(0));local cv=add(mul(v(get_obj_linear_vel(0)),1/L),cross(omega,r))
 local normal=pen>0 and math.max(0,k*pen-c*cv[3]) or 0
 local slip=v(cv[1],cv[2],0);local sn=norm(slip)
 local friction=mul(slip,-math.min(cs,mu*normal/math.max(sn,1e-8)))
 local contact=add(mul(n,normal),friction)
 local load=800*math.min(1,math.max(0,(last-10)/50))
 local drive=(last>=100 and last<180) and 20 or ((last>=230 and last<310) and -20 or 0)
 local err=0;for i=1,4 do err=math.max(err,math.abs(norm(sub(pos(i),hp))-.25)/L*1000)end
 if pen>.03 or err>15 or normal>5000 then finish("structural/contact limit at "..last);return end
 if last>=400 then finish("complete");return end
 local f=add(contact,mul(n,-load));setf(0,mul(f,M*L))
 local torque=add(cross(r,contact),mul(axis,drive))
 local fe,te=couple(mul(torque,M*L*L))
 local _,vy=get_obj_linear_vel(0)
 rows[#rows+1]=string.format("%d,%.4f,%.4f,%.4f,%.4f,%.6f,%.4f,%.6f,%.6f,%.6f,%.6f,%.5f,%.5f,%.8g,%.8g,%.6f",last,load,drive,normal,pen*1000,sn,norm(friction),h,hp[2]/L,vy/L,dot(omega,axis),math.deg(math.asin(math.max(-1,math.min(1,dot(axis,n))))),err,fe,te,dot(friction,slip))
 if last%10==0 then save()end
 step_game(true,true)
end
add_hook("post_draw3d",H,function()local ok,e=pcall(tick);if not ok then finish(tostring(e))end end)
run_cmd("lm euc_t54_contact.tbm")
echo("T54: continuous flat-ground tire benchmark, automatic 400 frames.")
