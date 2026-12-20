--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local MatchConfig = require(ReplicatedStorage.Shared.Config.MatchConfig)
local NetworkConfig = require(ReplicatedStorage.Shared.Config.NetworkConfig)
local PlayerConfig = require(ReplicatedStorage.Shared.Config.PlayerConfig)
local SlideConfig = require(ReplicatedStorage.Shared.Config.SlideConfig)
local WeaponConfig = require(ReplicatedStorage.Shared.Config.WeaponConfig)

local HealthBar = require(script.Parent.UI.HUD.HealthBar)
local SlideIndicator = require(script.Parent.UI.HUD.SlideIndicator)
local AmmoPanel = require(script.Parent.UI.HUD.AmmoPanel)
local CoverHealth = require(script.Parent.UI.HUD.CoverHealth)
local MatchTimer = require(script.Parent.UI.HUD.MatchTimer)
local Crosshair = require(script.Parent.UI.HUD.Crosshair)
local LoadingScreen = require(script.Parent.UI.Screens.LoadingScreen)
local ResultScreen = require(script.Parent.UI.Screens.ResultScreen)
local WeaponController = require(script.Parent.Controllers.WeaponController)

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui") :: PlayerGui
local latestSnapshot: any = nil
local countdownEndsAt: number? = nil

local hudGui = Instance.new("ScreenGui")
hudGui.Name = "BreakcoverHUD"
hudGui.ResetOnSpawn = false
hudGui.IgnoreGuiInset = true
hudGui.Enabled = false
hudGui.Parent = playerGui

HealthBar.Init(hudGui)
SlideIndicator.Init(hudGui)
AmmoPanel.Init(hudGui)
CoverHealth.Init(hudGui)
MatchTimer.Init(hudGui)
Crosshair.Init(hudGui)
LoadingScreen.Init(playerGui)
ResultScreen.Init(playerGui)
LoadingScreen.Show("Đang kết nối máy chủ...")

local function winnerText(winnerUserId: number?): string
	if not winnerUserId then
		return "HÒA"
	end
	return if winnerUserId == localPlayer.UserId then "CHIẾN THẮNG" else "THẤT BẠI"
end

local function reasonText(reason: string?): string
	local labels = {
		Elimination = "Hạ đối thủ",
		DoubleKO = "Cả hai cùng bị hạ",
		Capture = "Chiếm vùng trung tâm",
		Health = "Nhiều HP hơn khi hết giờ",
		TimeoutDraw = "Bằng HP khi hết giờ",
		Forfeit = "Đối thủ rời trận",
	}
	return labels[reason or ""] or "Hiệp đã kết thúc"
end

local function applyPhasePresentation(snapshot: any)
	local match = snapshot.match
	local phase = match.phase
	hudGui.Enabled = phase == "Countdown" or phase == "RoundActive" or phase == "RoundResult"
	if phase == "Waiting" then
		ResultScreen.Hide()
		LoadingScreen.Show("Đang chờ đủ người chơi và bản đồ hợp lệ...")
	elseif phase == "Countdown" then
		ResultScreen.Hide()
		LoadingScreen.Show("CHUẨN BỊ")
	elseif phase == "RoundActive" then
		LoadingScreen.Hide()
		ResultScreen.Hide()
	elseif phase == "RoundResult" then
		LoadingScreen.Hide()
		local round = match.currentRound
		ResultScreen.Show(
			winnerText(if round then round.winnerUserId else nil),
			reasonText(if round then round.resultReason else nil)
		)
	elseif phase == "MatchResult" then
		LoadingScreen.Hide()
		ResultScreen.Show(winnerText(match.winnerUserId), "Trận đấu đã kết thúc")
	end
end

WeaponController.Init(function(snapshot)
	latestSnapshot = snapshot
	applyPhasePresentation(snapshot)
end, function(feedback)
	if feedback.kind == "Hit" then
		Crosshair.ShowHit(feedback.targetType)
	elseif feedback.kind == "Rejected" then
		local messages = {
			empty_magazine = "Hết đạn — nhấn R",
			weapon_not_ready = "Vũ khí chưa sẵn sàng",
			fire_rate_limited = "Bắn quá nhanh",
			not_match_participant = "Bạn đang ở chế độ quan sát",
			stale_or_inactive_round = "Hiệp chưa bắt đầu",
			global_rate_limited = "Thao tác quá nhanh",
			rate_limited = "Thao tác quá nhanh",
			reload_unavailable = "Không thể thay đạn",
			equip_unavailable = "Không thể đổi súng",
		}
		AmmoPanel.ShowTransientHint(messages[feedback.reason] or "Hành động không hợp lệ")
	end
end)

local remoteFolder = ReplicatedStorage:WaitForChild(NetworkConfig.RemoteFolderName)
local roundEvent = remoteFolder:WaitForChild("RoundEvent") :: RemoteEvent
roundEvent.OnClientEvent:Connect(function(payload)
	if type(payload) ~= "table" or type(payload.event) ~= "string" then
		return
	end
	if payload.event == "Countdown" then
		countdownEndsAt = payload.serverTime + payload.data.duration
	elseif payload.event == "Waiting" then
		countdownEndsAt = nil
		LoadingScreen.Show("Đang chờ bản đồ hoặc nhân vật sẵn sàng...")
	elseif payload.event == "Started" then
		countdownEndsAt = nil
		LoadingScreen.Hide()
	elseif payload.event == "Ended" then
		ResultScreen.Show(winnerText(payload.data.winnerUserId), reasonText(payload.data.reason))
	elseif payload.event == "MatchEnded" then
		ResultScreen.Show(winnerText(payload.data.winnerUserId), "Trận đấu đã kết thúc")
	end
end)

RunService.RenderStepped:Connect(function()
	local snapshot = latestSnapshot
	if not snapshot then
		return
	end
	local now = Workspace:GetServerTimeNow()
	local match = snapshot.match
	local round = match.currentRound
	local playerState = snapshot.players[localPlayer.UserId]
	if playerState then
		HealthBar.Update(playerState.health, PlayerConfig.MaximumHealth)
		SlideIndicator.Update(
			playerState.slide.charges,
			SlideConfig.MaximumCharges,
			if playerState.slide.nextChargeAt then math.max(0, playerState.slide.nextChargeAt - now) else nil
		)
		local loadout = snapshot.weapons[localPlayer.UserId]
		local weaponState = if loadout then loadout.weapons[playerState.activeWeaponId] else nil
		if weaponState then
			local reserve = if weaponState.reserve == nil then math.huge else weaponState.reserve
			local reloadProgress: number? = nil
			if weaponState.status == "Reloading" and weaponState.reloadEndsAt then
				local definition = WeaponConfig.Weapons[playerState.activeWeaponId]
				reloadProgress = 1 - math.max(0, weaponState.reloadEndsAt - now) / definition.ReloadDuration
			end
			AmmoPanel.Update(playerState.activeWeaponId, weaponState.magazine, reserve, reloadProgress)
		end
	end

	local firstUserId = match.playerUserIds[1]
	local secondUserId = match.playerUserIds[2]
	local remaining = if round and round.endsAt then math.max(0, round.endsAt - now) else MatchConfig.RoundDuration
	local captureOpen = round ~= nil
		and round.startedAt ~= nil
		and now - round.startedAt >= MatchConfig.Capture.OpenAtElapsed
	local captureProgress = if round and round.captureStartedAt then math.max(0, now - round.captureStartedAt) else 0
	MatchTimer.Update(
		if firstUserId then match.scores[firstUserId] or 0 else 0,
		if secondUserId then match.scores[secondUserId] or 0 else 0,
		remaining,
		captureOpen,
		if round and round.captureOwnerUserId then tostring(round.captureOwnerUserId) else nil,
		captureProgress
	)

	if match.phase == "Countdown" and countdownEndsAt then
		LoadingScreen.Show(`HIỆP BẮT ĐẦU SAU {math.max(0, math.ceil(countdownEndsAt - now))}`)
	elseif match.phase == "Countdown" and round and round.countdownEndsAt then
		LoadingScreen.Show(`HIỆP BẮT ĐẦU SAU {math.max(0, math.ceil(round.countdownEndsAt - now))}`)
	end
end)

print("[BREAKCOVER] Client presentation initialized")
