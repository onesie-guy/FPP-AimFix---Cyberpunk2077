--[[
    Hello there!
    If you're reading this then you made the conscious decision to read my code!
    This is a really basic script that just checks values inside of CTO and enables or disables my mod based on that.
    I had to search through CTO's code for a little bit before deciding there was wayyy to much to read and felt this was the easiest way.
]]

--Variables
registerForEvent("onUpdate", function() --Runs Every frame
    local FppAimFix = GetMod("FPP-AimFix") --Grabs my main mod's file
    if FppAimFix == nil then return end --Makes sure the mod exists in the directory
    
    local CTO = GetMod("CompleteThirdPersonOverhaul") --Grabs the CTO mod
    if CTO then --Makes sure the mod exists
    
        if CTO.cfg.autoArmaFogo == true and CTO.cfg.autoArma == true then
            FppAimFix.EnableMod = false
            FppAimFix.GunOnly = CTO.cfg.autoArma--Enables/disables my mod based on whether the CTO mod has tpp weapons (autoArma) enabled and only disabled it if the mod is gun only (autoArmaFogo).

        else
            FppAimFix.EnableMod = CTO.cfg.autoArma --Enables/disables my mod based on whether the CTO mod has tpp weapons (autoArma) enabled.
            FppAimFix.GunOnly = false

        end
       
    end
    
end)
