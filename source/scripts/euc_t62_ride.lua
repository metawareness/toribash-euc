-- Single command: fresh ride, automatic scan renderer, firmware, and replay clock.
local H="euc_t62_launcher"
remove_hooks(H);for _,i in ipairs({60,61}) do remove_hooks("euc_t"..i.."_launcher");local fn=_G["EUCT"..i.."Finish"];if fn then fn("T62 contoured pads") end end;remove_hooks("euc_t56_launcher");if _G.EUCT56Finish then _G.EUCT56Finish("T62 native stop comparison") end;for _,lab in ipairs({57,58,59}) do remove_hooks("euc_t"..lab.."_stop_lab") end;remove_hooks("euc_t55_launcher");if _G.EUCT55Finish then _G.EUCT55Finish("T62 travel stop comparison") end;remove_hooks("euc_t54_contact");remove_hooks("euc_t53_launcher");remove_hooks("euc_t53_fit_launcher");if _G.EUCT53Finish then _G.EUCT53Finish("T62 continuous ride") end;remove_hooks("euc_t62_fit_launcher");remove_hooks("euc_t51_launcher");if _G.EUCT51Finish then _G.EUCT51Finish("T62 ride") end;remove_hooks("euc_t50_launcher");if _G.EUCT50Finish then _G.EUCT50Finish("T62 pedal contact test") end;remove_hooks("euc_t49_launcher");if _G.EUCT49Finish then _G.EUCT49Finish("T62 requested") end;remove_hooks("euc_t48_launcher");if _G.EUCT48Finish then _G.EUCT48Finish("T62 guide reaction test") end;remove_hooks("euc_t41_launcher");remove_hooks("euc_budget_chassis");if _G.EUCT41Finish then _G.EUCT41Finish("T62 requested") end;remove_hooks("euc_t40_launcher");remove_hooks("euc_t39_launcher");remove_hooks("euc_suspension_bump");remove_hooks("euc_suspension_contact");remove_hooks("euc_suspension_limits");remove_hooks("euc_suspension_compact");remove_hooks("euc_suspension_lab");if _G.EUCT40Finish then _G.EUCT40Finish("return to rigid baseline") end;if _G.EUCT39Finish then _G.EUCT39Finish("return to rigid baseline") end;if _G.EUCT33Finish then _G.EUCT33Finish("T62 requested") end;remove_hooks("euc_t33_launcher");remove_hooks("euc_t32_launcher");if _G.EUCT32Finish then _G.EUCT32Finish("T33 requested") end;remove_hooks("euc_t31_launcher");if _G.EUCT31Finish then _G.EUCT31Finish("T32 requested") end;remove_hooks("euc_t30_launcher");if _G.EUCT30Finish then _G.EUCT30Finish("T31 requested") end;remove_hooks("euc_t29_launcher");if _G.EUCT29Finish then _G.EUCT29Finish("T30 requested") end;remove_hooks("euc_t28_launcher");if _G.EUCT28Finish then _G.EUCT28Finish("T29 requested") end;remove_hooks("euc_t27_launcher");if _G.EUCT27Finish then _G.EUCT27Finish("T28 requested") end;remove_hooks("euc_t26_launcher");remove_hooks("euc_t25_launcher");
if _G.EUCT26Finish then _G.EUCT26Finish("T27 requested") end
remove_hooks("euc_replay_realtime")
if _G.EUCT25Finish then _G.EUCT25Finish("T26 requested") end
if _G.EUCT62Finish then _G.EUCT62Finish("new ride requested") end
local root="data/euc_t25_launcher/"
local w=get_world_state();if not w or w.game_type~=0 or w.replay_mode~=0 then echo("Enter Free Play, then /ls euc_t62_ride.lua");return end
local sid,t,phase=nil,os.clock_real(),0
local oldGameSpeed=get_option("gamespeed");local changedSpeed=false;local speedProbe=0;local probeRate=0
local replaySeen=false;local t0,f0=nil,nil;local lastRate=0;local rows={};local count=0
local function fresh()
 if _G.EUCT62Finish then _G.EUCT62Finish("new ride requested") end
 sid=math.floor(os.time()%1000000000)+math.random(1,1000000000)
 _G.EUCT62Session=sid
 local f=Files.Open("../"..root.."request.txt",FILES_MODE_WRITE);if not f then phase=-1;echo("EUC launcher request failed");return false end
 f:writeLine(tostring(sid));f:close();t=os.clock_real();phase=0;return true
end
if not fresh() then return end
local function classicClock()
 if oldGameSpeed~=nil then set_option("gamespeed",0);changedSpeed=true end
end
local function ismod(g)return g and (g.mod or ""):match("euc_t62_ride%.tbm$") end
local function readFile(path)local f=io.open(path,"r",true);if not f then return nil end;local s=f:read("*a");f:close();return s end
local function record(frame,rate,request,actual)
 rows[#rows+1]=string.format("%d,%.4f,%.4f,%.4f,%.4f,%s,%s,%s",frame,rate,rate*.006,request,actual,tostring(get_option("gamespeed")),tostring(get_option("framerate")),tostring(get_replay_cache()))
 if #rows>120 then table.remove(rows,1)end
 local f=Files.Open("../data/euc_t62_replay_speed.csv",FILES_MODE_WRITE);if f then f:writeLine("frame,frames_per_second,physical_speed_ratio,requested_speed,reported_speed,game_speed,render_fps_setting,replay_cache");for _,r in ipairs(rows)do f:writeLine(r)end;f:close()end
end
local function tick()
 local w,g=get_world_state(),get_game_rules();if not w or not g then return end
 if phase==0 then
  if ismod(g) and w.replay_mode==0 and w.match_frame==0 then
   classicClock();set_grip_info(0,11,1);set_grip_info(0,12,1);set_ghost(1);run_cmd("ls euc_t62_twosided.lua");phase=1
  elseif os.clock_real()-t>15 then phase=-1;echo("EUC load timed out") end
  return
 end
 if phase==1 then
  local ready=readFile(root..sid.."/ready.txt")
  if ready and ready:match("READY") and ismod(g) and w.match_frame==0 and w.replay_mode==0 then
   phase=3;t=os.clock_real();run_cmd("ls euc_t62_firmware.lua")
  elseif os.clock_real()-t>25 then phase=-1;echo("EUC firmware service not ready") end
  return
 end
 if phase==3 then if _G.EUCT62Step then phase=2 elseif os.clock_real()-t>3 then phase=-1;echo("EUC startup failed. Read the preceding error; /ls euc_t62_ride.lua retries once.");local f=Files.Open("../"..root..sid.."/stop.txt",FILES_MODE_WRITE);if f then f:writeLine("game startup failed");f:close()end end;return end
 if phase==2 and ismod(g) and w.replay_mode==0 and not _G.EUCT62Step then phase=-1;echo("EUC startup stopped. /ls euc_t62_ride.lua retries once.");return end
 if phase==2 and not ismod(g) and changedSpeed then set_option("gamespeed",oldGameSpeed);changedSpeed=false end
 if phase~=2 or not ismod(g) or w.replay_mode==0 then replaySeen=false;t0=nil;f0=nil;return end
 local speed=get_replay_speed();local now=os.clock_real();local frame=w.match_frame
 if not replaySeen then replaySeen=true;t0=nil;f0=nil;count=0;rows={};speedProbe=0;probeRate=0;classicClock();if speed and speed>0 then set_replay_speed(1,true)end;return end
 if not speed or speed<=0 or w.game_paused~=0 then t0=nil;f0=nil;return end
 if not t0 or frame<f0 then t0,f0=now,frame;return end
 if now-t0<.5 then return end
 local delta=frame-f0;local elapsed=now-t0;t0,f0=now,frame;if delta<2 then return end
 local rate=delta/elapsed;lastRate=rate*.006;count=count+1
  local request=speed
 -- Evaluate native game-clock modes first: no frame seeking and no physics changes.
 if speedProbe==0 and count>=2 and lastRate<.8 and oldGameSpeed~=nil then
  probeRate=lastRate;speedProbe=1;set_option("gamespeed",2);set_replay_speed(1,true);request=1
 elseif speedProbe==1 then
  speedProbe=2;if lastRate<probeRate then classicClock() end
 elseif math.abs(lastRate-1)>.07 then
  request=math.max(.05,math.min(8,speed*(1/lastRate)^.65));set_replay_speed(request,true)
 end
 record(frame,rate,request,get_replay_speed() or 0)
end
add_hook("post_draw3d",H,function()local ok,e=pcall(tick);if not ok then phase=-1;echo("EUC launcher: "..tostring(e));remove_hooks(H)end end)
add_hook("new_game",H,function()local w,g=get_world_state(),get_game_rules();if phase==2 and ismod(g) and w and w.replay_mode==0 then fresh() end end)
add_hook("key_down",H,function(k,code)if (phase==0 or phase==1 or phase==3 or (phase==-1 and ismod(get_game_rules()) and get_world_state().replay_mode==0)) and (k==32 or code==44 or k==110 or k==78) then return 1 end end)
add_hook("key_up",H,function(k,code)if (phase==0 or phase==1 or phase==3 or (phase==-1 and ismod(get_game_rules()) and get_world_state().replay_mode==0)) and (k==32 or code==44 or k==110 or k==78) then return 1 end end)
if ismod(get_game_rules()) then start_new_game() else run_cmd("lm euc_t62_ride.tbm") end
echo("T62: continuous flat-ground tire, V8 rider, native suspension stops, firmware.")
