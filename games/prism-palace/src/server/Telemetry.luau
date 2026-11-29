-- Native Roblox analytics only; Studio fixtures never emit production events.
local Analytics=game:GetService("AnalyticsService")
local Run=game:GetService("RunService")
local T={}
local function emit(callback)
 if Run:IsStudio() then return end
 task.spawn(function()
  local ok,err=pcall(callback)
  if not ok then warn("[Prism analytics] "..tostring(err)) end
 end)
end
function T.Onboarding(player,step,name)
 emit(function() Analytics:LogOnboardingFunnelStepEvent(player,step,name) end)
end
function T.Event(player,name,value,category)
 emit(function()
  Analytics:LogCustomEvent(player,name,value,{[Enum.AnalyticsCustomFieldKeys.CustomField01.Name]=category or "palace"})
 end)
end
return T
