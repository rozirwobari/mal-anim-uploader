# Mass Animation Uploader

A Roblox Studio plugin for uploading multiple animations (`CurveAnimation` / `KeyframeSequence`) at once to your personal account or to a group/community, then saving the results as a `ModuleScript` containing the `assetid` list.

---

## Features

- Mass upload of animations currently selected in Studio.
- Choose upload destination:
  - **Personal account** (your Roblox account)
  - **Group / Community** (if you are a member of that group)
- Automatically detects Studio UserId to load the list of joined communities.
- Shows the number of selected animations (non-animation objects are ignored).
- Per-animation upload log (success/failure) with colors.
- 0.5 second delay between uploads to avoid rate limits.
- Automatically creates a `ModuleScript` in `ServerScriptService` named `UploadedAnimations_YYYYMMDD_HHMMSS` containing a `{ name, assetid }` table.
- Animation names are sanitized (control characters and excessive spaces removed).
- Strings are properly escaped when written to Luau.

---

## How to Use

1. Open **Roblox Studio** and open your place/project.
2. Install the plugin (place this script as a plugin, e.g. in the `Plugins` folder as `.lua` or via `Plugins > Manage Plugins`).
3. Open the **Mass Animation Uploader** plugin panel.
4. Select one or more `CurveAnimation` / `KeyframeSequence` objects in the Explorer.
5. Choose the upload destination from the dropdown:
   - `👤 Personal account`
   - `🏢 Group Name (ID: xxxx)`
6. Click the **Upload Selected** button.
7. Wait for the process to finish. The upload results will:
   - Be displayed in the panel log.
   - Be automatically saved as a `ModuleScript` in `ServerScriptService` with the following format:

```lua
return {
	{
		name = "AnimationName",
		assetid = "rbxassetid://1234567890"
	},
	-- ...
}
```

---

## Script Structure

| Section | Function |
|---|---|
| `sanitizeName` | Cleans animation names of control characters/excessive spaces. |
| `escapeLuauString` | Escapes strings so they are safe to write into Luau source. |
| `getStudioUserId` | Gets the UserId of the user logged into Studio (fallback via `StudioService`). |
| `uploadOne` | Uploads a single animation via `AssetService:CreateAssetAsync`. |
| `UI.new` | Builds the entire plugin panel UI. |
| `loadGroups` | Loads the user's group/community list asynchronously. |
| `rebuildDropdown` | Repopulates the dropdown with Personal + group list. |
| `updateSelectionInfo` | Updates the selected animation count label. |
| `logMsg` | Adds a log line to the panel. |
| Upload handler | Handles mass upload + generates the `ModuleScript`. |

---

## APIs Used

- `AssetService:CreateAssetAsync(anim, Enum.AssetType.Animation, params)`
- `GroupService:GetGroupsAsync(userId)`
- `Selection:Get()` and `Selection.SelectionChanged`
- `StudioService:GetUserId()` (fallback)

---

## Important Notes

- **Rate limit**: The script adds a `0.5` second delay between uploads. Do not reduce it too aggressively.
- **Group permissions**: You must have a role that can upload assets to that group, otherwise the upload will fail.
- **UserId not detectable**: If Studio cannot get the UserId, only the **Personal account** option is available.
- **Non-animation objects**: Objects other than `CurveAnimation` / `KeyframeSequence` are ignored and shown in the selection label.
- **ModuleScript output**: Saved in `ServerScriptService` with a timestamped name so previous results are not overwritten.