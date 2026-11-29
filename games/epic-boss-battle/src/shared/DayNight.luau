-- Every client uses the same server epoch; this cycle grants no offline income.
local C=require(script.Parent.Config)
local Lighting=game:GetService("Lighting")
local D={}
function D.Apply(elapsed)
 local hour=(17.2+elapsed/C.DayNightSeconds*24)%24
 local daylight=math.clamp((math.sin((hour-6)/24*math.pi*2)+.15)/.6,0,1)
 -- Keep the battlefield moody; tower searchlights track the boss independently.
 Lighting.GlobalShadows=true
 Lighting.ClockTime=hour;Lighting.Brightness=1.1+1.2*daylight;Lighting.ExposureCompensation=.05+.15*daylight
 Lighting.Ambient=Color3.fromRGB(42,56,88):Lerp(Color3.fromRGB(132,143,163),daylight)
 Lighting.OutdoorAmbient=Color3.fromRGB(60,74,102):Lerp(Color3.fromRGB(150,161,180),daylight)
 local atmosphere=Lighting:FindFirstChildOfClass("Atmosphere")
 if atmosphere then atmosphere.Density=.24-.02*daylight;atmosphere.Haze=1.8 end
 local grade=Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
 if grade then grade.Contrast=.025+.035*daylight end
 local sky=Lighting:FindFirstChildOfClass("Sky");if sky then sky.StarCount=3000 end
 return hour
end
return D
