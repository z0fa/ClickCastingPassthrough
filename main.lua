local __name, __exports = ...

local debugMode = false
local frames = {}

function setupPassthrough(frame, width, height, x, y)
  local f = CreateFrame("Button", nil, frame, "SecureActionButtonTemplate")

  f:SetSize(width, height)
  f:SetPoint("TOPLEFT", frame, "TOPLEFT", x, y)
  f:SetFrameStrata(frame:GetFrameStrata())
  f:SetFrameLevel(frame:GetFrameLevel() + 5)

  f.texture = f:CreateTexture()
  f.texture:SetAllPoints(f)
  f.texture:SetColorTexture(1, 0, 0, 0.5)
  f.texture:SetShown(debugMode)

  f:RegisterForClicks("AnyDown", "AnyUp")
  f:SetAttribute("unit", frame:GetAttribute("unit"))
  f:SetAttribute("type1", "target")
  f:SetAttribute("type2", "togglemenu")

  table.insert(frames, f)
end

function log(msg)
  print("|cffff8000" .. __name .. ": |r" .. tostring(msg))
end

RegisterNewSlashCommand(
  function(msg)
    local arg1 = msg:match("^(%S+)")

    if arg1 == "debug" then
      debugMode = not debugMode

      for _, f in ipairs(frames) do
        f.texture:SetShown(debugMode)
      end

      -- if debugMode and EditModeManagerFrame.editModeActive then
      --   local frames = EditModeManagerFrame.registeredSystemFrames;
      --   for _, f in ipairs(frames) do
      --     f.Selection:Hide()
      --   end
      --   EditModeManagerFrame:SetAlpha(0)
      --   MainActionBar.EndCaps:Hide()
      --   DamageMeter:SetShown(false)
      --   ClickBindingFrame_LoadUI()
      --   ClickBindingFrame:Show()
      --   ClickBindingFrame:ClearAllPoints()
      --   ClickBindingFrame:SetPoint("TOPLEFT", 300, -14)
      --   PlayerSpellsFrame:Hide()
      -- end

      return log("Debug mode is now " .. (debugMode and "ON" or "OFF"))
    end

    log("Available commands:")
    log("/ccp help - Show this help message")
    log("/ccp debug - Toggle debug mode")
  end, "ccp", "ccp"
)

setupPassthrough(PlayerFrame, 119, 13, 89, -30)
setupPassthrough(TargetFrame, 117, 13, 26, -28)
setupPassthrough(FocusFrame, 117, 13, 26, -28)
setupPassthrough(TargetFrame.totFrame, 67, 8, 47, -7)
setupPassthrough(PetFrame, 67, 8, 47, -7)

for i = 1, 4 do
  setupPassthrough(PartyFrame["MemberFrame" .. i], 67, 8, 48, -9)
end

for i = 1, 5 do
  setupPassthrough(_G["CompactPartyFrameMember" .. i], 20, 20, 0, 0)
  setupPassthrough(_G["Boss" .. i .. "TargetFrame"], 20, 20, 60, -35)
end

hooksecurefunc(
  "CompactUnitFrame_OnLoad", function(frame)
    local name = frame:GetName() or "unknown"

    if debugMode then
      log("CompactUnitFrame_OnLoad: " .. name)
    end

    if name:find("CompactRaidGroup") or name:find("CompactRaidFrame") then
      setupPassthrough(frame, 20, 20, 0, 0)
      return
    end

  end
)

