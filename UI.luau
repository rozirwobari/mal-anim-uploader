local Selection    = game:GetService("Selection")
local AssetService = game:GetService("AssetService")
local GroupService = game:GetService("GroupService")
local Players      = game:GetService("Players")

local UI = {}

local function sanitizeName(name)
	return (name:gsub("[%c\n\r\t]", " "):gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", ""))
end

local function escapeLuauString(s)
	return (s:gsub("\\", "\\\\"):gsub('"', '\\"'))
end

local function getStudioUserId()
	local ok, id = pcall(function()
		return Players.LocalPlayer.UserId
	end)
	if ok and id and id > 0 then
		return id
	end
	local StudioService = game:GetService("StudioService")
	local ok2, id2 = pcall(function()
		return StudioService:GetUserId()
	end)
	if ok2 and id2 and id2 > 0 then
		return id2
	end
	return nil
end

local function uploadOne(anim, opts)
	opts = opts or {}
	local params = {
		Name        = sanitizeName(anim.Name),
		Description = opts.description or "Uploaded via MassAnimationUploader",
		CreatorType = opts.groupId and Enum.AssetCreatorType.Group or Enum.AssetCreatorType.User,
	}
	if opts.groupId then
		params.CreatorId = opts.groupId
	end

	local ok, createResult, assetId = pcall(function()
		return AssetService:CreateAssetAsync(anim, Enum.AssetType.Animation, params)
	end)

	if ok and createResult == Enum.CreateAssetResult.Success and typeof(assetId) == "number" then
		return true, assetId
	else
		return false, ok and tostring(createResult) or tostring(createResult)
	end
end

function UI.new(widget, plugin)
	local self = {}
	local uploading = false
	local uploadedList = {}
	local groupList = {}
	local selectedGroupId = nil

	local root = Instance.new("Frame")
	root.Size = UDim2.fromScale(1, 1)
	root.BackgroundColor3 = Color3.fromRGB(45, 45, 48)
	root.BorderSizePixel = 0
	root.Parent = widget

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, 0, 0, 30)
	title.BackgroundColor3 = Color3.fromRGB(35, 35, 38)
	title.BorderSizePixel = 0
	title.Text = "Mass Animation Uploader"
	title.TextColor3 = Color3.new(1, 1, 1)
	title.Font = Enum.Font.GothamBold
	title.TextSize = 14
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Parent = root

	local selLabel = Instance.new("TextLabel")
	selLabel.Size = UDim2.new(1, -20, 0, 22)
	selLabel.Position = UDim2.new(0, 10, 0, 34)
	selLabel.BackgroundTransparency = 1
	selLabel.TextColor3 = Color3.fromRGB(100, 200, 255)
	selLabel.Font = Enum.Font.GothamBold
	selLabel.TextSize = 12
	selLabel.TextXAlignment = Enum.TextXAlignment.Left
	selLabel.Text = "Selected: 0 animation"
	selLabel.Parent = root

	local destHeader = Instance.new("TextLabel")
	destHeader.Size = UDim2.new(1, -20, 0, 16)
	destHeader.Position = UDim2.new(0, 10, 0, 60)
	destHeader.BackgroundTransparency = 1
	destHeader.TextColor3 = Color3.fromRGB(160, 160, 160)
	destHeader.Font = Enum.Font.GothamBold
	destHeader.TextSize = 10
	destHeader.TextXAlignment = Enum.TextXAlignment.Left
	destHeader.Text = "UPLOAD DESTINATION"
	destHeader.Parent = root

	local dropdownBtn = Instance.new("TextButton")
	dropdownBtn.Size = UDim2.new(1, -20, 0, 28)
	dropdownBtn.Position = UDim2.new(0, 10, 0, 78)
	dropdownBtn.BackgroundColor3 = Color3.fromRGB(46, 46, 46)
	dropdownBtn.BorderColor3 = Color3.fromRGB(60, 60, 60)
	dropdownBtn.BorderSizePixel = 1
	dropdownBtn.Text = "Personal account"
	dropdownBtn.TextColor3 = Color3.fromRGB(235, 235, 235)
	dropdownBtn.Font = Enum.Font.Gotham
	dropdownBtn.TextSize = 12
	dropdownBtn.TextXAlignment = Enum.TextXAlignment.Left
	dropdownBtn.AutoButtonColor = false
	dropdownBtn.ZIndex = 5
	dropdownBtn.Parent = root

	local ddPadding = Instance.new("UIPadding")
	ddPadding.PaddingLeft = UDim.new(0, 8)
	ddPadding.Parent = dropdownBtn

	local ddArrow = Instance.new("TextButton")
	ddArrow.Size = UDim2.fromOffset(20, 28)
	ddArrow.Position = UDim2.new(1, -20, 0, 0)
	ddArrow.BackgroundTransparency = 1
	ddArrow.Text = "▼"
	ddArrow.TextColor3 = Color3.fromRGB(160, 160, 160)
	ddArrow.Font = Enum.Font.GothamBold
	ddArrow.TextSize = 10
	ddArrow.AutoButtonColor = false
	ddArrow.ZIndex = 6
	ddArrow.Parent = dropdownBtn

	local dropdownList = Instance.new("ScrollingFrame")
	dropdownList.Size = UDim2.new(1, -20, 0, 200)
	dropdownList.Position = UDim2.new(0, 10, 0, 108)
	dropdownList.BackgroundColor3 = Color3.fromRGB(35, 35, 38)
	dropdownList.BorderColor3 = Color3.fromRGB(60, 60, 60)
	dropdownList.BorderSizePixel = 1
	dropdownList.CanvasSize = UDim2.new(0, 0, 0, 0)
	dropdownList.AutomaticCanvasSize = Enum.AutomaticSize.Y
	dropdownList.ScrollBarThickness = 6
	dropdownList.Visible = false
	dropdownList.ZIndex = 20
	dropdownList.Parent = root

	local ddListLayout = Instance.new("UIListLayout")
	ddListLayout.Padding = UDim.new(0, 2)
	ddListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	ddListLayout.Parent = dropdownList

	local ddListPad = Instance.new("UIPadding")
	ddListPad.PaddingTop = UDim.new(0, 4)
	ddListPad.PaddingBottom = UDim.new(0, 4)
	ddListPad.PaddingLeft = UDim.new(0, 4)
	ddListPad.PaddingRight = UDim.new(0, 4)
	ddListPad.Parent = dropdownList

	local function makeDropdownItem(text, order, onClick)
		local item = Instance.new("TextButton")
		item.Size = UDim2.new(1, -8, 0, 24)
		item.BackgroundColor3 = Color3.fromRGB(46, 46, 46)
		item.BorderSizePixel = 0
		item.Text = text
		item.TextColor3 = Color3.fromRGB(220, 220, 220)
		item.Font = Enum.Font.Gotham
		item.TextSize = 11
		item.TextXAlignment = Enum.TextXAlignment.Left
		item.AutoButtonColor = false
		item.LayoutOrder = order
		item.ZIndex = 21
		item.Parent = dropdownList

		local pad = Instance.new("UIPadding")
		pad.PaddingLeft = UDim.new(0, 6)
		pad.Parent = item

		item.MouseEnter:Connect(function()
			item.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
		end)
		item.MouseLeave:Connect(function()
			item.BackgroundColor3 = Color3.fromRGB(46, 46, 46)
		end)
		item.MouseButton1Click:Connect(function()
			onClick()
			dropdownList.Visible = false
		end)
		return item
	end

	local function rebuildDropdown()
		for _, child in ipairs(dropdownList:GetChildren()) do
			if child:IsA("TextButton") then
				child:Destroy()
			end
		end

		makeDropdownItem("👤 Personal account", 1, function()
			selectedGroupId = nil
			dropdownBtn.Text = "Personal account"
		end)

		local order = 2
		for _, g in ipairs(groupList) do
			local label = string.format("🏢 %s  (ID: %d)", tostring(g.Name), tonumber(g.Id) or 0)
			makeDropdownItem(label, order, function()
				selectedGroupId = g.Id
				dropdownBtn.Text = string.format("%s (ID: %d)", tostring(g.Name), tonumber(g.Id) or 0)
			end)
			order += 1
		end

		print(string.format("[MassAnimUploader] Dropdown rebuilt: %d items (1 personal + %d groups)", order - 1, #groupList))
	end

	local groupStatus = Instance.new("TextLabel")
	groupStatus.Size = UDim2.new(1, -20, 0, 16)
	groupStatus.Position = UDim2.new(0, 10, 0, 108)
	groupStatus.BackgroundTransparency = 1
	groupStatus.TextColor3 = Color3.fromRGB(140, 140, 140)
	groupStatus.Font = Enum.Font.Gotham
	groupStatus.TextSize = 10
	groupStatus.TextXAlignment = Enum.TextXAlignment.Left
	groupStatus.Text = ""
	groupStatus.ZIndex = 3
	groupStatus.Parent = root

	dropdownBtn.MouseButton1Click:Connect(function()
		dropdownList.Visible = not dropdownList.Visible
		if dropdownList.Visible then
			dropdownList.ZIndex = 20
		end
	end)

	local function loadGroups()
		local userId = getStudioUserId()
		if not userId then
			groupStatus.Text = "⚠ Tidak bisa detect UserId. Hanya Personal tersedia."
			groupStatus.TextColor3 = Color3.fromRGB(255, 220, 100)
			return
		end

		groupStatus.Text = "⏳ Memuat daftar community..."
		groupStatus.TextColor3 = Color3.fromRGB(255, 220, 100)

		task.spawn(function()
			local ok, groups = pcall(function()
				return GroupService:GetGroupsAsync(userId)
			end)

			if ok and typeof(groups) == "table" then
				table.sort(groups, function(a, b)
					return (a.Name or "") < (b.Name or "")
				end)
				groupList = groups
				rebuildDropdown()

				if #groups == 0 then
					groupStatus.Text = "ℹ Tidak ada community yang diikuti. Hanya Personal tersedia."
					groupStatus.TextColor3 = Color3.fromRGB(160, 160, 160)
				else
					groupStatus.Text = string.format("✓ %d community dimuat", #groups)
					groupStatus.TextColor3 = Color3.fromRGB(120, 255, 120)
				end
			else
				groupStatus.Text = "❌ Gagal memuat community: " .. tostring(groups)
				groupStatus.TextColor3 = Color3.fromRGB(255, 120, 120)
			end
		end)
	end

	local info = Instance.new("TextLabel")
	info.Size = UDim2.new(1, -20, 0, 30)
	info.Position = UDim2.new(0, 10, 0, 130)
	info.BackgroundTransparency = 1
	info.TextColor3 = Color3.fromRGB(200, 200, 200)
	info.Font = Enum.Font.Gotham
	info.TextSize = 11
	info.TextWrapped = true
	info.TextXAlignment = Enum.TextXAlignment.Left
	info.Text = "Select CurveAnimation, pilih tujuan upload dari dropdown, lalu klik Upload."
	info.Parent = root

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -20, 0, 34)
	btn.Position = UDim2.new(0, 10, 0, 168)
	btn.BackgroundColor3 = Color3.fromRGB(0, 162, 255)
	btn.BorderSizePixel = 0
	btn.Text = "Upload Selected"
	btn.TextColor3 = Color3.new(1, 1, 1)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 13
	btn.Parent = root

	local status = Instance.new("TextLabel")
	status.Size = UDim2.new(1, -20, 0, 20)
	status.Position = UDim2.new(0, 10, 0, 206)
	status.BackgroundTransparency = 1
	status.TextColor3 = Color3.fromRGB(255, 220, 100)
	status.Font = Enum.Font.Gotham
	status.TextSize = 11
	status.TextXAlignment = Enum.TextXAlignment.Left
	status.Text = "Siap."
	status.Parent = root

	local log = Instance.new("ScrollingFrame")
	log.Size = UDim2.new(1, -20, 1, -236)
	log.Position = UDim2.new(0, 10, 0, 230)
	log.BackgroundColor3 = Color3.fromRGB(30, 30, 33)
	log.BorderSizePixel = 0
	log.CanvasSize = UDim2.new(0, 0, 0, 0)
	log.AutomaticCanvasSize = Enum.AutomaticSize.Y
	log.ScrollBarThickness = 6
	log.Parent = root

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 2)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = log

	local logCount = 0
	local function logMsg(text, color)
		logCount += 1
		local lbl = Instance.new("TextBox")
		lbl.Size = UDim2.new(1, -8, 0, 18)
		lbl.BackgroundTransparency = 1
		lbl.TextColor3 = color or Color3.fromRGB(220, 220, 220)
		lbl.Font = Enum.Font.Code
		lbl.TextSize = 11
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Text = text
		lbl.TextEditable = false
		lbl.ClearTextOnFocus = false
		lbl.TextWrapped = true
		lbl.AutomaticSize = Enum.AutomaticSize.Y
		lbl.LayoutOrder = logCount
		lbl.Parent = log
		task.defer(function()
			log.CanvasPosition = Vector2.new(0, log.AbsoluteCanvasSize.Y)
		end)
	end

	local function clearLog()
		for _, child in ipairs(log:GetChildren()) do
			if child:IsA("TextBox") then child:Destroy() end
		end
		logCount = 0
	end

	local function getSelectedAnimations()
		local result = {}
		for _, obj in ipairs(Selection:Get()) do
			if obj:IsA("CurveAnimation") or obj:IsA("KeyframeSequence") then
				table.insert(result, obj)
			end
		end
		return result
	end

	local function updateSelectionInfo()
		local selected = Selection:Get()
		local animCount, otherCount = 0, 0
		for _, obj in ipairs(selected) do
			if obj:IsA("CurveAnimation") or obj:IsA("KeyframeSequence") then
				animCount += 1
			else
				otherCount += 1
			end
		end

		if #selected == 0 then
			selLabel.Text = "Selected: 0 animation"
			selLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
		elseif animCount == 0 then
			selLabel.Text = string.format("Selected: 0 animation (%d obj lain diabaikan)", otherCount)
			selLabel.TextColor3 = Color3.fromRGB(255, 150, 100)
		else
			selLabel.Text = string.format("Selected: %d animation%s",
				animCount,
				otherCount > 0 and string.format(" (+%d diabaikan)", otherCount) or ""
			)
			selLabel.TextColor3 = Color3.fromRGB(100, 255, 120)
		end

		local enabled = animCount > 0 and not uploading
		btn.AutoButtonColor = enabled
		btn.BackgroundColor3 = enabled and Color3.fromRGB(0, 162, 255)
			or uploading and Color3.fromRGB(100, 100, 100)
			or Color3.fromRGB(80, 80, 80)
		if not uploading then
			btn.Text = animCount > 0 and string.format("Upload %d Selected", animCount) or "Upload Selected"
		end
	end

	Selection.SelectionChanged:Connect(updateSelectionInfo)
	updateSelectionInfo()

	loadGroups()

	btn.MouseButton1Click:Connect(function()
		if uploading then return end

		local anims = getSelectedAnimations()
		if #anims == 0 then
			status.Text = "❌ Tidak ada animasi yang di-select!"
			return
		end

		local groupId = selectedGroupId
		local destText
		if groupId then
			local gName = "Group " .. groupId
			for _, g in ipairs(groupList) do
				if g.Id == groupId then gName = g.Name break end
			end
			destText = string.format("%s (ID: %d)", gName, groupId)
		else
			destText = "Personal account"
		end

		uploading = true
		uploadedList = {}
		btn.Text = "Mengupload..."
		btn.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
		btn.AutoButtonColor = false
		clearLog()

		local total = #anims
		logMsg(string.format("▶ Upload %d animation → %s", total, destText), Color3.fromRGB(100, 200, 255))

		task.spawn(function()
			local ok, err = pcall(function()
				for i, anim in ipairs(anims) do
					local name = sanitizeName(anim.Name)
					status.Text = string.format("[%d/%d] %s", i, total, name)

					local success, result = uploadOne(anim, { groupId = groupId })

					if success then
						local idStr = "rbxassetid://" .. tostring(result)
						table.insert(uploadedList, { name = name, assetid = idStr })
						logMsg(string.format("✓ %s → %d", name, result), Color3.fromRGB(120, 255, 120))
					else
						logMsg(string.format("✗ %s → %s", name, tostring(result)), Color3.fromRGB(255, 120, 120))
					end
					task.wait(0.5)
				end
			end)

			if not ok then
				logMsg("ERROR: " .. tostring(err), Color3.fromRGB(255, 80, 80))
			end

			local lines = { "return {" }
			for _, entry in ipairs(uploadedList) do
				table.insert(lines, "\t{")
				table.insert(lines, string.format('\t\tname = "%s",', escapeLuauString(entry.name)))
				table.insert(lines, string.format('\t\tassetid = "%s"', entry.assetid))
				table.insert(lines, "\t},")
			end
			table.insert(lines, "}")
			local content = table.concat(lines, "\n")

			local scriptName = "UploadedAnimations_" .. os.date("%Y%m%d_%H%M%S")
			local newScript = Instance.new("ModuleScript")
			newScript.Name = scriptName
			newScript.Source = content
			newScript.Parent = game:GetService("ServerScriptService")

			logMsg(string.format("💾 Disimpan: ServerScriptService.%s", scriptName), Color3.fromRGB(255, 220, 100))
			status.Text = string.format("Selesai. %d/%d berhasil.", #uploadedList, total)

			uploading = false
			btn.Text = "Upload Selected"
			btn.BackgroundColor3 = Color3.fromRGB(0, 162, 255)
			btn.AutoButtonColor = true
			updateSelectionInfo()
		end)
	end)

	function self:mount()
		return self
	end

	return self
end

return UI