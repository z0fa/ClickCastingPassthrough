local __name, __exports = ...

local module = {}
module.isRetail = WOW_PROJECT_ID == WOW_PROJECT_MAINLINE

local devMode = C_AddOns.GetAddOnMetadata(__name, "Version") == "@project-version@"
local debugMode = false
local frames = {}

local highlightLayout = {
  ["TopRightCorner"] = { atlas = "%s-NineSlice-Corner", mirrorLayout = true, x = 8, y = 8 },
  ["TopLeftCorner"] = { atlas = "%s-NineSlice-Corner", mirrorLayout = true, x = -8, y = 8 },
  ["BottomLeftCorner"] = { atlas = "%s-NineSlice-Corner", mirrorLayout = true, x = -8, y = -8 },
  ["BottomRightCorner"] = { atlas = "%s-NineSlice-Corner", mirrorLayout = true, x = 8, y = -8 },
  ["TopEdge"] = { atlas = "_%s-NineSlice-EdgeTop" },
  ["BottomEdge"] = { atlas = "_%s-NineSlice-EdgeBottom" },
  ["LeftEdge"] = { atlas = "!%s-NineSlice-EdgeLeft" },
  ["RightEdge"] = { atlas = "!%s-NineSlice-EdgeRight" },
  ["Center"] = { atlas = "%s-NineSlice-Center", x = -8, y = 8, x1 = 8, y1 = -8 },
}

function module.setupPassthrough(frame, width, height, x, y)
  local f = CreateFrame("Button", nil, frame, "SecureActionButtonTemplate")

  f:SetSize(width, height)
  f:SetPoint("TOPLEFT", frame, "TOPLEFT", x, y)
  f:SetFrameStrata(frame:GetFrameStrata())
  f:SetFrameLevel(frame:GetFrameLevel() + 5)

  f.highlight = module.createHighlight(f)
  f.highlight:SetShown(debugMode)

  f:RegisterForClicks("AnyDown", "AnyUp")
  f:SetAttribute("unit", frame:GetAttribute("unit"))
  f:SetAttribute("type1", "target")
  f:SetAttribute("type2", "togglemenu")

  table.insert(frames, f)
end

function module.createHighlight(parent)
  local h = CreateFrame("Frame", nil, parent, "NineSliceCodeTemplate")
  h:SetAllPoints(parent)
  NineSliceUtil.ApplyLayout(h, highlightLayout, "editmode-actionbar-highlight")
  h:SetVertexColor(1, 0.25, 0, 1)
  return h
end

function module.log(msg)
  print("|cffff8000" .. __name .. ": |r" .. tostring(msg))
end

RegisterNewSlashCommand(
  function(msg)
    local arg1 = msg:match("^(%S+)")

    if arg1 == "debug" then
      debugMode = not debugMode

      for _, f in ipairs(frames) do
        f.highlight:SetShown(debugMode)
      end

      if devMode and debugMode and EditModeManagerFrame.editModeActive then
        local frames = EditModeManagerFrame.registeredSystemFrames;
        for _, f in ipairs(frames) do
          f.Selection:Hide()
        end
        EditModeManagerFrame:SetAlpha(0)
        MainActionBar.EndCaps:Hide()
        DamageMeter:SetShown(false)
        ClickBindingFrame_LoadUI()
        ClickBindingFrame:Show()
        ClickBindingFrame:ClearAllPoints()
        ClickBindingFrame:SetPoint("TOPLEFT", 300, -14)
        PlayerSpellsFrame:Hide()
      end

      return module.log("Debug mode is now " .. (debugMode and "ON" or "OFF"))
    end

    module.log("Available commands:")
    module.log("/ccp help - Show this help message")
    module.log("/ccp debug - Toggle debug mode")
  end, "ccp", "ccp"
)

if module.isRetail then
  module.setupPassthrough(PlayerFrame, 119, 13, 89, -25)
  module.setupPassthrough(TargetFrame, 117, 13, 26, -24)
  module.setupPassthrough(FocusFrame, 117, 13, 26, -25)
  module.setupPassthrough(CompactArenaFrameMember1, 20, 20, 0, 0)
  module.setupPassthrough(CompactArenaFrameMember2, 20, 20, 0, 0)
  module.setupPassthrough(CompactArenaFrameMember3, 20, 20, 0, 0)
else
  module.setupPassthrough(PlayerFrame, 119, 13, 89, -30)
  module.setupPassthrough(TargetFrame, 117, 13, 26, -28)
  module.setupPassthrough(FocusFrame, 117, 13, 26, -28)
end


module.setupPassthrough(TargetFrame.totFrame, 67, 8, 47, -7)
module.setupPassthrough(PetFrame, 67, 8, 47, -7)

for i = 1, 4 do
  module.setupPassthrough(PartyFrame["MemberFrame" .. i], 67, 8, 48, -9)
end

for i = 1, 5 do
  module.setupPassthrough(_G["CompactPartyFrameMember" .. i], 20, 20, 0, 0)
  module.setupPassthrough(_G["Boss" .. i .. "TargetFrame"], 20, 20, 60, -35)
end

hooksecurefunc(
  "CompactUnitFrame_OnLoad", function(frame)
    local name = frame:GetName() or "unknown"

    if debugMode then
      module.log("CompactUnitFrame_OnLoad: " .. name)
    end

    if name:find("CompactRaidGroup") or name:find("CompactRaidFrame") then
      module.setupPassthrough(frame, 20, 20, 0, 0)
      return
    end

  end
)

