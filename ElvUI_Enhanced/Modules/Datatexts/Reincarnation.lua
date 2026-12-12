local E, L, V, P, G = unpack(ElvUI)
local DT = E:GetModule("DataTexts")
local EE = E:GetModule("ElvUI_Enhanced")

if E.myclass ~= "SHAMAN" then
	return
end

local floor = math.floor
local format, join = string.format, string.join

local GetItemCount = GetItemCount
local GetItemInfo = GetItemInfo
local GetSpellCooldown = GetSpellCooldown
local GetTime = GetTime
local IsInInstance = IsInInstance
local IsSpellKnown = IsSpellKnown

local READY = READY
local SPELL_FAILED_NOT_KNOWN = SPELL_FAILED_NOT_KNOWN
local TIME_REMAINING = TIME_REMAINING

local REINCARNATION_ID = 20608
local ANKH_ID = 17030

local iconString = "|T%s:20:20:0:0:64:64:4:55:4:55|t"
local tex = [[Interface\Icons\Spell_Nature_Reincarnation]]
local displayString = ""

-- Returns "m:ss" while on cooldown, or nil when ready
local function GetCooldownText()
	local start, duration = GetSpellCooldown(REINCARNATION_ID)
	if start and start > 0 and duration and duration > 0 then
		local remaining = duration - (GetTime() - start)
		if remaining < 0 then
			remaining = 0
		end

		return format("%d:%02d", floor(remaining / 60), floor(remaining % 60))
	end
end

local function Update(self)
	if not IsSpellKnown(REINCARNATION_ID, false) then
		self.text:SetFormattedText(displayString, format(iconString, tex), SPELL_FAILED_NOT_KNOWN)
		return
	end

	self.text:SetFormattedText(displayString, format(iconString, tex), GetCooldownText() or (READY .. "!"))
end

local function OnEvent(self)
	Update(self)
end

local function OnUpdate(self, elapsed)
	self.timeSinceLastUpdate = (self.timeSinceLastUpdate or 0) + elapsed
	if self.timeSinceLastUpdate < 0.5 then
		return
	end
	self.timeSinceLastUpdate = 0

	Update(self)
end

local function OnClick()
	if not IsSpellKnown(REINCARNATION_ID, false) then
		return
	end

	local _, instanceType = IsInInstance()
	local channel = (instanceType == "raid" and "RAID") or (instanceType == "party" and "PARTY")
	if not channel then
		return
	end

	local cooldown = GetCooldownText()
	local message = L["Reincarnation"] .. " - " .. (cooldown and (TIME_REMAINING .. " " .. cooldown) or (READY .. "!"))

	SendChatMessage(message, channel, nil, nil)
end

local function OnEnter()
	DT.tooltip:ClearLines()

	DT.tooltip:AddLine(L["Reincarnation"])
	DT.tooltip:AddLine(" ")

	local name, _, _, _, _, _, _, _, _, texture = GetItemInfo(ANKH_ID)
	local count = GetItemCount(ANKH_ID)

	if name then
		DT.tooltip:AddDoubleLine(join("", format(iconString, texture), " ", name), count, 1, 1, 1)
	end

	DT.tooltip:Show()
end

-- Core calls this on assignment and whenever the value color changes
local function ApplySettings(_, hex)
	displayString = join("", "%s ", hex, "%s|r")
end

DT:RegisterDatatext(
	"Reincarnation",
	"ElvUI Enhanced",
	{ "PLAYER_ENTERING_WORLD", "SPELL_UPDATE_COOLDOWN" },
	OnEvent,
	OnUpdate,
	OnClick,
	OnEnter,
	nil,
	EE:ColorizeSettingName(L["Reincarnation"]),
	nil,
	ApplySettings
)
