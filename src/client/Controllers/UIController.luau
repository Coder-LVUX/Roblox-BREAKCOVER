--!strict

local Players = game:GetService("Players")

local UIRoot = script.Parent.Parent:WaitForChild("UI")
local ScreensFolder = UIRoot:WaitForChild("Screens")
local HUDFolder = UIRoot:WaitForChild("HUD")

local HomeScreen = require(ScreensFolder:WaitForChild("HomeScreen"))
local LoadoutScreen = require(ScreensFolder:WaitForChild("LoadoutScreen"))
local SettingsScreen = require(ScreensFolder:WaitForChild("SettingsScreen"))
local LobbyScreen = require(ScreensFolder:WaitForChild("LobbyScreen"))

local CaptureProgress = require(HUDFolder:WaitForChild("CaptureProgress"))
local RoundBanner = require(HUDFolder:WaitForChild("RoundBanner"))
local Scoreboard = require(HUDFolder:WaitForChild("Scoreboard"))

export type UIState = "Home" | "Loadout" | "Settings" | "Lobby" | "Loading" | "InMatch" | "Result"

export type UIControllerCallbacks = {
	OnToggleReady: (() -> ())?,
	OnSelectMap: ((mapId: string) -> ())?,
	OnSelectWeapon: ((weaponId: string, category: "Primary" | "Secondary") -> ())?,
	OnSettingsChanged: ((settings: SettingsScreen.UserSettingsData) -> ())?,
}

local UIController = {}
UIController.__index = UIController

export type UIControllerInstance = typeof(setmetatable(
	{} :: {
		_currentState: UIState,
		_home: HomeScreen.HomeScreenInstance,
		_loadout: LoadoutScreen.LoadoutScreenInstance,
		_settings: SettingsScreen.SettingsScreenInstance,
		_lobby: LobbyScreen.LobbyScreenInstance,
		_captureProgress: CaptureProgress.CaptureProgressInstance,
		_roundBanner: RoundBanner.RoundBannerInstance,
		_scoreboard: Scoreboard.ScoreboardInstance,
		_callbacks: UIControllerCallbacks,
		_initialized: boolean,
	},
	UIController
))

function UIController.new(callbacks: UIControllerCallbacks?): UIControllerInstance
	local cb: UIControllerCallbacks = callbacks or {}
	local self = setmetatable({
		_currentState = "Home" :: UIState,
		_callbacks = cb,
		_initialized = false,
		_home = nil :: any,
		_loadout = nil :: any,
		_settings = nil :: any,
		_lobby = nil :: any,
		_captureProgress = CaptureProgress.new(),
		_roundBanner = RoundBanner.new(),
		_scoreboard = Scoreboard.new(),
	}, UIController)

	self._home = HomeScreen.new({
		OnPlayClicked = function()
			self:SetState("Lobby")
		end,
		OnLoadoutClicked = function()
			self:SetState("Loadout")
		end,
		OnSettingsClicked = function()
			self:SetState("Settings")
		end,
	})

	self._loadout = LoadoutScreen.new({
		OnSelectWeapon = cb.OnSelectWeapon,
		OnBack = function()
			self:SetState("Home")
		end,
	})

	self._settings = SettingsScreen.new({
		OnSettingsChanged = cb.OnSettingsChanged,
		OnBack = function()
			self:SetState("Home")
		end,
	})

	self._lobby = LobbyScreen.new({
		OnToggleReady = cb.OnToggleReady,
		OnSelectMap = cb.OnSelectMap,
	})

	return self
end

function UIController:Init()
	if self._initialized then
		return
	end

	local localPlayer = Players.LocalPlayer
	local playerGui = localPlayer:WaitForChild("PlayerGui") :: PlayerGui

	self._home:Init(playerGui, localPlayer.DisplayName)
	self._loadout:Init(playerGui)
	self._settings:Init(playerGui)
	self._lobby:Init(playerGui)

	self._captureProgress:Init(playerGui)
	self._roundBanner:Init(playerGui)
	self._scoreboard:Init(playerGui)

	self._initialized = true
	self:SetState("Home")
end

function UIController:SetState(newState: UIState)
	self._currentState = newState

	self._home:Hide()
	self._loadout:Hide()
	self._settings:Hide()
	self._lobby:Hide()

	if newState ~= "InMatch" then
		self._roundBanner:Hide()
		self._captureProgress:Update(0, "Locked", false)
	end

	if newState == "Home" then
		self._home:Show()
	elseif newState == "Loadout" then
		self._loadout:Show()
	elseif newState == "Settings" then
		self._settings:Show()
	elseif newState == "Lobby" then
		self._lobby:Show()
	end
end

function UIController:GetState(): UIState
	return self._currentState
end

function UIController:GetLobby(): LobbyScreen.LobbyScreenInstance
	return self._lobby
end

function UIController:GetCaptureProgress(): CaptureProgress.CaptureProgressInstance
	return self._captureProgress
end

function UIController:GetRoundBanner(): RoundBanner.RoundBannerInstance
	return self._roundBanner
end

function UIController:GetScoreboard(): Scoreboard.ScoreboardInstance
	return self._scoreboard
end

function UIController:Destroy()
	self._home:Destroy()
	self._loadout:Destroy()
	self._settings:Destroy()
	self._lobby:Destroy()
	self._captureProgress:Destroy()
	self._roundBanner:Destroy()
	self._scoreboard:Destroy()
	self._initialized = false
end

return UIController
