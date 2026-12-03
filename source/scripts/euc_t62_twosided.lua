-- T62 scan-derived visual preview. No simulated balance, suspension or propulsion.
local H="euc_t62_extreme_visual"
remove_hooks(H);remove_hooks("euc_t60_extreme_visual");remove_hooks("euc_t61_extreme_visual");remove_hooks("euc_t56_extreme_visual");remove_hooks("euc_t55_extreme_visual");remove_hooks("euc_t53_extreme_visual")
local models={
 {"tire_0_0_0",0.0837,0.0837,0.0885,0},
 {"tire_0_0_1",0.0837,0.0837,0.0885,0},
 {"tire_0_0_2",0.0837,0.0837,0.0885,0},
 {"hub_1_0_0",0.0909,0.0909,0.0956,0},
 {"hub_1_1_0",0.1024,0.1024,0.1067,0},
 {"rim_2_0_0",0.7708,0.2479,0.1389,0},
 {"shell_3_0_0",0.1274,0.1332,0.1427,1},
 {"shell_3_0_1",0.1274,0.1332,0.1427,1},
 {"shell_3_0_2",0.1274,0.1332,0.1427,1},
 {"shell_3_0_3",0.1274,0.1332,0.1427,1},
 {"shell_3_1_0",0.1274,0.1332,0.1427,1},
 {"shell_3_2_0",0.4061,0.4061,0.4270,1},
 {"seat_4_0_0",0.1024,0.1024,0.1067,1},
 {"seat_4_0_1",0.1024,0.1024,0.1067,1},
 {"roller_sleeve_left_5_0_0",0.2239,0.2311,0.2382,1},
 {"roller_sleeve_right_6_0_0",0.2239,0.2311,0.2382,1},
 {"roller_center_band_7_0_0",0.0786,0.0786,0.0837,1},
 {"speaker_left_8_0_0",0.1024,0.1024,0.1089,1},
 {"speaker_left_8_1_0",0.0750,0.0750,0.0750,1},
 {"speaker_right_9_0_0",0.1024,0.1024,0.1089,1},
 {"speaker_right_9_1_0",0.0750,0.0750,0.0750,1},
 {"ble_led_10_0_0",0.0786,0.1427,0.3513,1},
 {"rear_handle_11_0_0",0.8294,0.2786,0.0933,1},
 {"rear_handle_11_1_0",0.1024,0.1024,0.1089,1},
 {"rear_handle_11_2_0",0.7329,0.7329,0.7482,1},
 {"handle_12_0_0",0.8294,0.2786,0.0933,1},
 {"handle_12_1_0",0.0786,0.0786,0.0837,1},
 {"handle_12_2_0",0.7329,0.7329,0.7482,1},
 {"headlight_13_0_0",0.1234,0.1234,0.1313,1},
 {"headlight_lens_14_0_0",0.9338,0.9472,0.9500,1},
 {"display_window_15_0_0",0.0750,0.0750,0.0750,1},
 {"shock_links_16_0_0",0.0750,0.0750,0.0750,1},
 {"shock_17_0_0",0.1024,0.1024,0.1089,1},
 {"shock_17_1_0",0.0786,0.0786,0.0837,1},
 {"shock_17_2_0",0.8650,0.8650,0.8790,1},
 {"shock_17_3_0",0.6780,0.0786,0.1024,1},
 {"shock_mount_18_0_0",0.0750,0.0750,0.0750,1},
 {"link_bottom_19_0_0",0.0750,0.0750,0.0750,1},
 {"rocker_20_0_0",0.0750,0.0750,0.0750,1},
 {"rocker_20_1_0",0.0750,0.0750,0.0750,1},
 {"rocker_20_2_0",0.8294,0.8294,0.8509,1},
 {"link_21_0_0",0.0750,0.0750,0.0750,1},
 {"pedal_mount_left_22_0_0",0.1427,0.1427,0.1518,1},
 {"pedal_mount_left_22_1_0",0.7329,0.7329,0.7482,1},
 {"pedal_mount_right_23_0_0",0.1427,0.1427,0.1518,1},
 {"pedal_mount_right_23_1_0",0.7329,0.7329,0.7482,1},
 {"axle_24_0_0",0.5512,0.5512,0.5690,1},
 {"fender_27_0_0",0.1024,0.1024,0.1089,1},
 {"pedal_left_29_0_0",0.0909,0.0909,0.0979,1},
 {"pedal_left_29_1_0",0.9338,0.9338,0.9472,1},
 {"pedal_left_29_2_0",0.8509,0.8438,0.8222,1},
 {"pedal_left_29_3_0",0.8998,0.8998,0.9203,1},
 {"pedal_right_30_0_0",0.0909,0.0909,0.0979,1},
 {"pedal_right_30_1_0",0.9338,0.9338,0.9472,1},
 {"pedal_right_30_2_0",0.8509,0.8438,0.8222,1},
 {"pedal_right_30_3_0",0.8998,0.8998,0.9203,1},
 {"t62_pad_10",.105,.108,.115,10},
 {"t62_pad_11",.105,.108,.115,11},
 {"t62_pad_12",.105,.108,.115,12},
 {"t62_pad_13",.105,.108,.115,13},
}
local ids,base={},nil
local reported=false
local lastFrame=-1
local rows={}
local peak=0
local function active()
 local w,g=get_world_state(),get_game_rules()
 return w and g and (w.game_type==0 or w.replay_mode~=0) and (g.mod or ""):match("euc_t62_%a+%.tbm$")
end
local function mat(i)
 local t=get_obj_rot(i)
 if not t then return nil end
 if type(t.r10)=="number" then return t end
 local r={};local start=type(t[0])=="number" and 0 or 1
 for j=0,15 do r["r"..j]=t[j+start] or (j==15 and 1 or 0) end
 return r
end
local function rel(a,b)
 local r={}
 for i=0,2 do for j=0,2 do local v=0;for k=0,2 do v=v+a["r"..(i*4+k)]*b["r"..(j*4+k)] end;r["r"..(i*4+j)]=v end;r["r"..(i*4+3)]=0 end
 r.r12,r.r13,r.r14,r.r15=0,0,0,1;return r
end
local function meshpath(name)
 if name:match("^t62_pad_") then return "data/mod_assets/euc_t62_pads/"..name end
 return "data/mod_assets/euc_extreme_t53_twosided/"..name
end
local function load()
 _G.UIElement3DModelCache=_G.UIElement3DModelCache or {};local cache=_G.UIElement3DModelCache
 _G.EUCT03ModelIDs=_G.EUCT03ModelIDs or {};ids=_G.EUCT03ModelIDs
 for _,m in ipairs(models) do
  local path=meshpath(m[1])
  local old=ids[m[1]]
  if old and cache[old] and cache[old].name~=path then unload_obj(old);assert(load_obj(old,path,1),"two-sided mesh reload failed: "..path);cache[old].name=path end
  if not ids[m[1]] then
  local id;for j=127,0,-1 do if not cache[j] then id=j;break end end
  if not id then error("model slots exhausted") end
  local path=meshpath(m[1])
  if not load_obj(id,path,1) then error("model load failed: "..path) end
  cache[id]={name=path,count=1};ids[m[1]]=id
 end end
end
-- Visual-only rocker/link/shock pose from measured photo pivots and actual carriage displacement.
local function V(x,y,z)return {x,y,z}end
local function plus(a,b)return V(a[1]+b[1],a[2]+b[2],a[3]+b[3])end
local function minus(a,b)return V(a[1]-b[1],a[2]-b[2],a[3]-b[3])end
local function times(a,s)return V(a[1]*s,a[2]*s,a[3]*s)end
local function length2(a)return math.sqrt(a[2]*a[2]+a[3]*a[3])end
local function apply(q,v)return V(q.r0*v[1]+q.r1*v[2]+q.r2*v[3],q.r4*v[1]+q.r5*v[2]+q.r6*v[3],q.r8*v[1]+q.r9*v[2]+q.r10*v[3])end
local function localvec(q,v)return V(q.r0*v[1]+q.r4*v[2]+q.r8*v[3],q.r1*v[1]+q.r5*v[2]+q.r9*v[3],q.r2*v[1]+q.r6*v[2]+q.r10*v[3])end
local function pv(y,z)return V(0,-y*1.4,z*1.4-.308)end
local pivot,pin,eye,lower,lowerEye=pv(-.0666,.3981),pv(-.1770,.3130),pv(-.1850,.3780),pv(-.0270,.2700),pv(-.0338,.2471)
local function planar(a,b,stretch)
 local al,bl=length2(a),length2(b);if al<1e-6 or bl<1e-6 then return 1,0,0,1 end
 local ay,az,by,bz=a[2]/al,a[3]/al,b[2]/bl,b[3]/bl;local s=stretch and bl/al or 1
 return s*by*ay+bz*az,s*by*az-bz*ay,s*bz*ay-by*az,s*bz*az+by*ay
end
local function map(q,origin,old,new,a,b,stretch)
 local A,B,C,E=planar(a,b,stretch);local r={};for i=0,2 do local x=q["r"..(i*4)];local y=q["r"..(i*4+1)];local z=q["r"..(i*4+2)];r["r"..(i*4)]=x;r["r"..(i*4+1)]=y*A+z*C;r["r"..(i*4+2)]=y*B+z*E;r["r"..(i*4+3)]=0 end;r.r12,r.r13,r.r14,r.r15=0,0,0,1
 local offset=minus(new,V(old[1],A*old[2]+B*old[3],C*old[2]+E*old[3]));local o=plus(origin,apply(q,offset));return {o[1],o[2],o[3],r}
end
local function linkage(q,origin,stator)
 local shift=minus(localvec(q,minus(stator,origin)),V(0,0,-.308));local b=plus(lower,shift);local e=plus(lowerEye,shift)
 local d=minus(b,pivot);local dl=length2(d);local a=length2(minus(pin,pivot));local l=length2(minus(pin,lower));if dl<1e-6 then return {} end
 local u=V(0,d[2]/dl,d[3]/dl);local v=V(0,-u[3],u[2]);local along=(a*a-l*l+dl*dl)/(2*dl);local height=math.sqrt(math.max(0,a*a-along*along));local c=plus(pivot,times(u,along));local p1,p2=plus(c,times(v,height)),minus(c,times(v,height));local p=length2(minus(p1,pin))<length2(minus(p2,pin)) and p1 or p2
 local A,B,C,E=planar(minus(pin,pivot),minus(p,pivot),false);local r=minus(eye,pivot);local top=plus(pivot,V(0,A*r[2]+B*r[3],C*r[2]+E*r[3]));local result={}
 result.rocker=map(q,origin,pivot,pivot,minus(pin,pivot),minus(p,pivot),false)
 result.link=map(q,origin,pin,p,minus(lower,pin),minus(b,p),true)
 result.shock=map(q,origin,lowerEye,e,minus(eye,lowerEye),minus(top,e),true)
 return result
end
local function draw()
 if not active() then
  if base then
   local cache=_G.UIElement3DModelCache or {}
   for _,m in ipairs(models) do local id=ids[m[1]];if id and cache[id] then
    local path=(m[1]:match("^t30_") and "data/mod_assets/euc_extreme_t30/" or "data/mod_assets/euc_extreme_t03/")..m[1]
    if not m[1]:match("^t62_pad_") and cache[id].name~=path then unload_obj(id);if load_obj(id,path,1) then cache[id].name=path end end
   end end
   base=nil
  end
  return
 end
 local w=get_world_state();local a,b=mat(0),mat(1);if not a or not b then return end
 if not base then local ident={r0=1,r1=0,r2=0,r3=0,r4=0,r5=1,r6=0,r7=0,r8=0,r9=0,r10=1,r11=0,r12=0,r13=0,r14=0,r15=1};base={ident,ident};load() end
 local mats={rel(a,base[1]),rel(b,base[2])}
 if w.replay_mode==0 and w.match_frame~=lastFrame then
  lastFrame=w.match_frame
  local wx,wy,wz=get_obj_pos(0);local cx,cy,cz=get_obj_pos(1);local q=mats[2]
  local ax,ay,az=get_obj_pos(14);local bx,by,bz=get_obj_pos(15);local ex,ey,ez=wx-(ax+bx)/2,wy-(ay+by)/2,wz-(az+bz)/2
  local e=math.sqrt(ex*ex+ey*ey+ez*ez);peak=math.max(peak,e)
  rows[#rows+1]=string.format("%d,%.6f,%.6f,%.6f,%.6f,%.6f,%.6f,%.6f,%.6f",lastFrame,e,peak,wx,wy,wz,cx,cy,cz)
  if #rows>300 then table.remove(rows,1) end
  local f=Files.Open("../data/euc_t62_axle_trace.csv",FILES_MODE_WRITE)
  if f then f:writeLine("frame,anchor_error,peak_error,wx,wy,wz,cx,cy,cz");for _,line in ipairs(rows) do f:writeLine(line) end;f:close() end
 end
 local q=mats[2];local cx,cy,cz=get_obj_pos(1);local origin=minus(V(cx,cy,cz),apply(q,V(0,0,.308)));local ax,ay,az=get_obj_pos(14);local bx,by,bz=get_obj_pos(15);local poses=linkage(q,origin,V((ax+bx)/2,(ay+by)/2,(az+bz)/2))
 for _,m in ipairs(models) do
  local x,y,z=get_obj_pos(m[5]);if m[5]==1 then local q=mats[2];if m[1]:match("^axle_") or m[1]:match("^fender_") or m[1]:match("^shock_mount_") or m[1]:match("^link_bottom_") then local ax,ay,az=get_obj_pos(14);local bx,by,bz=get_obj_pos(15);x=(ax+bx)/2+q.r2*.308;y=(ay+by)/2+q.r6*.308;z=(az+bz)/2+q.r10*.308 else x=x-q.r2*.308;y=y-q.r6*.308;z=z-q.r10*.308 end end;local pose=(m[1]:match("^rocker_") and poses.rocker) or (m[1]:match("^link_21_") and poses.link) or (m[1]:match("^shock_17_") and poses.shock);local matrix=m[5]>=10 and mat(m[5]) or mats[m[5]+1];if pose then x,y,z,matrix=pose[1],pose[2],pose[3],pose[4] end;set_color(m[2],m[3],m[4],1);draw_obj_m(ids[m[1]],x,y,z,1,1,1,matrix,false)
 end
 if not reported then reported=true;echo("Extreme T62: "..#models.." model groups loaded. Single-player physical model.");local f=Files.Open("../data/euc_t62_visual_result.txt",FILES_MODE_WRITE);if f then f:writeLine("PASS mesh draw groups="..#models.." frame="..w.match_frame.." replay_mode="..w.replay_mode);f:close() end end
end
add_hook("new_game",H,function()reported=false;lastFrame=-1;rows={};peak=0 end)
add_hook("draw3d",H,function()local ok,e=pcall(draw);if not ok then echo("Extreme T62: "..tostring(e));remove_hooks(H) end end)
