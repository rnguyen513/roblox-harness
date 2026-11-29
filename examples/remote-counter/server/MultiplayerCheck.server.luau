if not game:GetService("RunService"):IsStudio() then return end
local test = game:GetService("StudioTestService")
if test:GetTestArgs() ~= "RemoteCounterMultiplayer" then return end
local expected = require(game.ReplicatedStorage.Shared.Settings).Increment
local deadline = os.clock() + 60
while os.clock() < deadline do
    local players = game.Players:GetPlayers()
    if #players == 2 then
        local ready = true
        for _, player in players do
            if player:GetAttribute("Count") ~= expected or not player.Character then
                ready = false
            end
        end
        if ready then
            print("[RemoteCounter] MULTIPLAYER_PASS", #players, expected)
            test:EndTest({ passed = true, players = #players, countEach = expected })
            return
        end
    end
    task.wait(0.2)
end
test:EndTest({ passed = false, error = "Both clients must send their remote event", players = #game.Players:GetPlayers() })
