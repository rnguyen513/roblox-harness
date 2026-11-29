-- Run in a Studio Client. This exercises the same state machine bound to fire controls.
assert(game:GetService("RunService"):IsStudio())
local H=require(game.Players.LocalPlayer.PlayerScripts.EpicBossBattleClient.TouchHold)
local checks=0
local function check(condition) assert(condition);checks+=1 end
local events={};local hold=H.new(function(value) table.insert(events,value) end)
local fire={UserInputType=Enum.UserInputType.Touch};local jump={UserInputType=Enum.UserInputType.Touch}
hold:Begin(fire);check(hold.input==fire and events[1]==true)
hold:Begin(jump);hold:End(jump);check(hold.input==fire and #events==1)
hold:End(fire);check(hold.input==nil and events[2]==false)
hold:Begin(fire);hold:Cancel();check(hold.input==nil and #events==4)
hold:Cancel();check(#events==4)
hold:Begin({UserInputType=Enum.UserInputType.Keyboard});check(hold.input==nil)
hold:Begin({UserInputType=Enum.UserInputType.MouseButton1})
hold:End({UserInputType=Enum.UserInputType.MouseButton1});check(hold.input==nil and #events==6)
return {passed=true,checks=checks}
