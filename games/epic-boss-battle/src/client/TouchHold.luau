-- A second finger releasing movement/jump must not cancel the firing finger.
local Input=game:GetService("UserInputService")
local H={}
function H.new(changed)
 local self={input=nil}
 function self:Cancel() if self.input then self.input=nil;changed(false) end end
 function self:Begin(input)
  if self.input then return end
  if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then self.input=input;changed(true) end
 end
 function self:End(input)
  if input==self.input or (self.input and self.input.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseButton1) then self:Cancel() end
 end
 return self
end
function H.Bind(button,changed)
 local hold=H.new(changed)
 button.InputBegan:Connect(function(input) hold:Begin(input) end)
 Input.InputEnded:Connect(function(input) hold:End(input) end)
 Input.WindowFocusReleased:Connect(function() hold:Cancel() end)
 button:GetPropertyChangedSignal("Visible"):Connect(function() if not button.Visible then hold:Cancel() end end)
 button.AncestryChanged:Connect(function(_,parent) if not parent then hold:Cancel() end end)
 return hold
end
return H
