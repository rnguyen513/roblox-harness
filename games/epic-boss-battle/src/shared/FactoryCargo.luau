local Cargo={}
function Cargo.Build(parent,kind,M)
 local model=M.Model(parent,"ProductionCargo");model:SetAttribute("Resource",kind)
 local pellet=M.Glow(model,"FusionPellet",Vector3.one*.85,CFrame.new(),Color3.fromRGB(105,245,255));pellet.Shape=Enum.PartType.Ball;pellet.CanQuery=false;pellet.CanTouch=false;model.PrimaryPart=pellet
 return model
end
return Cargo
