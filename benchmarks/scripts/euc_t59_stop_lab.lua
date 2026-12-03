-- Native hinge stop comparison; chassis-local measurements, no scripted suspension forces.
local H="euc_t59_stop_lab";remove_hooks(H);remove_hooks("euc_t58_stop_lab");remove_hooks("euc_t57_stop_lab")
for i=25,56 do remove_hooks("euc_t"..i.."_launcher") end
for i=48,56 do local f=_G["EUCT"..i.."Finish"];if f then f("T59 native stop lab")end end
local rows,last,start={},-1,os.clock_real()
local labels={"B0","B5_88","B9_86","B12_84","B12_88","B15_82"}
local function active()local g=get_game_rules();return g and (g.mod or ""):match("euc_t59_stop_lab%.tbm$")end
local function v(x,y,z)return{x,y,z}end
local function sub(a,b)return v(a[1]-b[1],a[2]-b[2],a[3]-b[3])end
local function dot(a,b)return a[1]*b[1]+a[2]*b[2]+a[3]*b[3]end
local function pos(i)return v(get_obj_pos(i))end
local function axes(i)
 local t=get_obj_rot(i);assert(t,"no rotation")
 if type(t.r10)=="number" then return v(t.r0,t.r4,t.r8),v(t.r1,t.r5,t.r9),v(t.r2,t.r6,t.r10)end
 local o=type(t[0])=="number" and 0 or 1
 return v(t[o],t[o+4],t[o+8]),v(t[o+1],t[o+5],t[o+9]),v(t[o+2],t[o+6],t[o+10])
end
local function angle(a,b)return math.deg(math.acos(math.max(-1,math.min(1,dot(a,b)))))end
local function save()
 local f=Files.Open("../data/euc_t59_stop_lab.csv",FILES_MODE_WRITE)
 if f then
  local h="frame,load_N"
  for _,n in ipairs(labels)do for _,k in ipairs({"compression_mm","lateral_mm","foreaft_mm","shell_stator_deg","link_lower_deg","link_upper_deg"})do h=h..","..n.."_"..k end end
  f:writeLine(h);for _,r in ipairs(rows)do f:writeLine(r)end;f:close()
 end
end
local function finish(reason)
 if active() then for i=0,23 do pcall(set_obj_force,i,0,0,0)end end
 save();remove_hooks(H);echo("T59 stop lab: "..reason)
end
local function tick()
 local w=get_world_state()
 if not active() then if os.clock_real()-start>15 then finish("load timeout")end;return end
 if not w or w.game_type~=0 or w.replay_mode~=0 then finish("left test");return end
 if not players_accept_input() or w.match_frame==last then return end
 last=w.match_frame
 if last>=400 then finish("complete");return end
 local load=last<60 and 100 or (last<120 and 500 or (last<150 and 0 or (last<210 and -100 or (last<270 and -500 or (last<300 and 0 or 500)))))
 local row={string.format("%d,%.2f",last,load)}
 for i=0,5 do
  local n=i*4;local x,y,z=axes(n+1);local _,sy,sz=axes(n)
  local _,ly,lz=axes(n+2);local _,uy,uz=axes(n+3)
  local d=sub(pos(n+1),pos(n))
  local compression=(.486-dot(d,z))/1.4*1000
  row[#row+1]=string.format("%.6f,%.6f,%.6f,%.6f,%.6f,%.6f",compression,dot(d,x)/1.4*1000,dot(d,y)/1.4*1000,angle(z,sz),math.deg(math.atan2(dot(ly,sz),dot(ly,sy))),math.deg(math.atan2(dot(uy,z),dot(uy,y))))
  local f=load*.001*1.4
  set_obj_force(n,-z[1]*f,-z[2]*f,-z[3]*f);set_obj_force(n+1,z[1]*f,z[2]*f,z[3]*f)
 end
 rows[#rows+1]=table.concat(row,",")
 if last%10==0 then save()end
 step_game(true,true)
end
add_hook("post_draw3d",H,function()local ok,e=pcall(tick);if not ok then finish(tostring(e))end end)
run_cmd("lm euc_t59_stop_lab.tbm")
echo("T59: six native hinge rigs; chassis-local travel; 400 automatic frames.")
