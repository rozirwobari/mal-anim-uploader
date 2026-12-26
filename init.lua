local toolbar = plugin:CreateToolbar("[MAL] Anim Uploader")
local button = toolbar:CreateButton(
	"[MAL] Anim Uploader",
	"Upload CurveAnimation yang di-select & simpan hasil ke ModuleScript",
	"rbxassetid://14978048121"
)

local UI = require(script.UI) or require(script.Parent.UI)
local widget = nil
local uploader = nil

button.Click:Connect(function()
	if not widget then
		widget = plugin:CreateDockWidgetPluginGui(
			"MassAnimUploader",
			DockWidgetPluginGuiInfo.new(
				Enum.InitialDockState.Right,
				false, false,
				320, 420,
				280, 300
			)
		)
		widget.Title = "[MAL] Anim Uploader"
		uploader = UI.new(widget, plugin)
		uploader:mount()
	end
	widget.Enabled = not widget.Enabled
end)