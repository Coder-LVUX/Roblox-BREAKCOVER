--!strict
-- Khởi chạy Client và dựng giao diện HUD

local Players = game:GetService("Players")

local HealthBar = require(script.Parent.UI.HUD.HealthBar)
local SlideIndicator = require(script.Parent.UI.HUD.SlideIndicator)
local AmmoPanel = require(script.Parent.UI.HUD.AmmoPanel)
local CoverHealth = require(script.Parent.UI.HUD.CoverHealth)
local MatchTimer = require(script.Parent.UI.HUD.MatchTimer)
local Crosshair = require(script.Parent.UI.HUD.Crosshair)

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui") :: PlayerGui

local hudGui = Instance.new("ScreenGui")
hudGui.Name = "BreakcoverHUD"
hudGui.ResetOnSpawn = false
hudGui.IgnoreGuiInset = true
hudGui.Parent = playerGui

HealthBar.Init(hudGui)
SlideIndicator.Init(hudGui)
AmmoPanel.Init(hudGui)
CoverHealth.Init(hudGui)
MatchTimer.Init(hudGui)
Crosshair.Init(hudGui)

print("[BREAKCOVER] Client HUD initialized")
