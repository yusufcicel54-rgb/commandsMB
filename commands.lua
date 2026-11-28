-- mb cloud command pack | masterbacon

return function(api)
	local lp, plrs, cam, lt, rs, uis, tps = api.lp, api.plrs, api.cam, api.lt, api.rs, api.uis, api.tps
	local findPlr = api.findPlr
	local cmds = {}
	local loops = {}

	local function stopLoop(k)
		if loops[k] then loops[k]:Disconnect() loops[k] = nil end
	end

	local function reg(names, fn)
		for _, n in ipairs(names) do cmds[n] = fn end
	end

	-- time & atmosphere
	reg({"noon", "oglen"}, function() lt.ClockTime = 12 end)
	reg({"morning", "sabah", "dawn"}, function() lt.ClockTime = 6.5 end)
	reg({"sunset", "aksam", "dusk"}, function() lt.ClockTime = 18.2 end)
	reg({"midnight", "geceyarisi"}, function() lt.ClockTime = 0 end)
	reg({"time", "clock", "saat"}, function(a) if tonumber(a[2]) then lt.ClockTime = tonumber(a[2]) end end)
	reg({"fog", "sis"}, function(a) lt.FogEnd = tonumber(a[2]) or 100 end)
	reg({"blur", "bulanik"}, function(a)
		local b = lt:FindFirstChild("MB_CustomBlur") or Instance.new("BlurEffect", lt)
		b.Name = "MB_CustomBlur"
		b.Size = tonumber(a[2]) or 14
	end)
	reg({"unblur", "noblur"}, function()
		if lt:FindFirstChild("MB_CustomBlur") then lt.MB_CustomBlur:Destroy() end
	end)
	reg({"grayscale", "bw", "noir"}, function()
		local cc = lt:FindFirstChild("MB_CC") or Instance.new("ColorCorrectionEffect", lt)
		cc.Name = "MB_CC"
		cc.Saturation = -1
	end)
	reg({"ungrayscale", "normalcolor", "nocc"}, function()
		if lt:FindFirstChild("MB_CC") then lt.MB_CC:Destroy() end
	end)
	reg({"disco", "party"}, function()
		stopLoop("disco")
		loops["disco"] = rs.RenderStepped:Connect(function()
			lt.Ambient = Color3.fromHSV((os.clock() * 0.5) % 1, 0.8, 1)
		end)
	end)
	reg({"undisco", "nodisco"}, function() stopLoop("disco") lt.Ambient = Color3.fromRGB(127, 127, 127) end)

	-- physics & movement
	reg({"lowgrav", "moon", "ay"}, function() workspace.Gravity = 40 end)
	reg({"highgrav", "heavy"}, function() workspace.Gravity = 400 end)
	reg({"zerograv", "space"}, function() workspace.Gravity = 5 end)
	reg({"normalgrav", "earth", "normgrav"}, function() workspace.Gravity = 196.2 end)
	reg({"tpwalk", "speedwalk"}, function(a)
		stopLoop("tpwalk")
		local spd = tonumber(a[2]) or 2
		loops["tpwalk"] = rs.Heartbeat:Connect(function()
			local chr = lp.Character
			local hum = chr and chr:FindFirstChildOfClass("Humanoid")
			if chr and hum and hum.MoveDirection.Magnitude > 0 then
				chr:TranslateBy(hum.MoveDirection * spd)
			end
		end)
	end)
	reg({"untpwalk", "notpwalk"}, function() stopLoop("tpwalk") end)
	reg({"trip", "fall", "ragdoll"}, function()
		local h = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
		if h then h:ChangeState(Enum.HumanoidStateType.FallingDown) end
	end)
	reg({"flingme", "yeet"}, function()
		local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
		if hrp then hrp.AssemblyLinearVelocity = Vector3.new(math.random(-200, 200), 300, math.random(-200, 200)) end
	end)
	reg({"dash", "boost", "forward"}, function(a)
		local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
		if hrp then hrp.CFrame = hrp.CFrame * CFrame.new(0, 0, -(tonumber(a[2]) or 25)) end
	end)
	reg({"up", "sky"}, function(a)
		local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
		if hrp then hrp.CFrame = hrp.CFrame * CFrame.new(0, tonumber(a[2]) or 50, 0) end
	end)
	reg({"down", "underground"}, function(a)
		local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
		if hrp then hrp.CFrame = hrp.CFrame * CFrame.new(0, -(tonumber(a[2]) or 20), 0) end
	end)

	-- character & body mods
	reg({"headless", "nohead"}, function()
		local hd = lp.Character and lp.Character:FindFirstChild("Head")
		if hd then hd.Transparency = 1 if hd:FindFirstChild("face") then hd.face.Transparency = 1 end end
	end)
	reg({"unheadless", "head"}, function()
		local hd = lp.Character and lp.Character:FindFirstChild("Head")
		if hd then hd.Transparency = 0 if hd:FindFirstChild("face") then hd.face.Transparency = 0 end end
	end)
	reg({"naked", "strip", "nohats"}, function()
		if lp.Character then
			for _, v in ipairs(lp.Character:GetChildren()) do
				if v:IsA("Shirt") or v:IsA("Pants") or v:IsA("Accessory") then v:Destroy() end
			end
		end
	end)
	reg({"noarms", "armless"}, function()
		if lp.Character then
			for _, v in ipairs(lp.Character:GetChildren()) do
				if v.Name:find("Arm") or v.Name:find("Hand") then v:Destroy() end
			end
		end
	end)
	reg({"nolegs", "legless"}, function()
		if lp.Character then
			for _, v in ipairs(lp.Character:GetChildren()) do
				if v.Name:find("Leg") or v.Name:find("Foot") then v:Destroy() end
			end
		end
	end)
	reg({"lay", "sleep", "yat"}, function()
		local h = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
		local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
		if h and hrp then h.PlatformStand = true hrp.CFrame = hrp.CFrame * CFrame.Angles(math.pi/2, 0, 0) end
	end)
	reg({"stand", "wake"}, function()
		local h = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
		if h then h.PlatformStand = false end
	end)

	-- camera
	reg({"maxzoom", "zoom"}, function(a) lp.CameraMaxZoomDistance = tonumber(a[2]) or 1000 end)
	reg({"minzoom"}, function(a) lp.CameraMinZoomDistance = tonumber(a[2]) or 0.5 end)
	reg({"firstperson", "fp"}, function() lp.CameraMode = Enum.CameraMode.LockFirstPerson end)
	reg({"thirdperson", "tpview"}, function() lp.CameraMode = Enum.CameraMode.Classic end)
	reg({"unlockcam", "camfix"}, function()
		lp.CameraMode = Enum.CameraMode.Classic
		lp.CameraMaxZoomDistance = 128
		local h = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
		if h then cam.CameraSubject = h end
	end)

	-- troll & target
	reg({"carpet", "rug"}, function(a)
		stopLoop("carpet")
		local t = a[2] and findPlr(a[2])
		if t then
			loops["carpet"] = rs.Heartbeat:Connect(function()
				local mH = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
				local tH = t.Character and t.Character:FindFirstChild("HumanoidRootPart")
				if mH and tH then mH.CFrame = tH.CFrame * CFrame.new(0, -2.5, 0) * CFrame.Angles(math.pi/2, 0, 0) end
			end)
		end
	end)
	reg({"uncarpet", "unrug"}, function() stopLoop("carpet") end)
	reg({"backpack", "bp"}, function(a)
		stopLoop("bp")
		local t = a[2] and findPlr(a[2])
		if t then
			loops["bp"] = rs.Heartbeat:Connect(function()
				local mH = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
				local tH = t.Character and t.Character:FindFirstChild("HumanoidRootPart")
				if mH and tH then mH.CFrame = tH.CFrame * CFrame.new(0, 0.5, 1.3) end
			end)
		end
	end)
	reg({"unbackpack", "unbp"}, function() stopLoop("bp") end)
	reg({"annoy", "stalk"}, function(a)
		stopLoop("annoy")
		local t = a[2] and findPlr(a[2])
		if t then
			loops["annoy"] = rs.Heartbeat:Connect(function()
				local mH = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
				local tH = t.Character and t.Character:FindFirstChild("HumanoidRootPart")
				if mH and tH then mH.CFrame = tH.CFrame * CFrame.new(math.random(-3, 3), math.random(0, 2), math.random(-3, 3)) end
			end)
		end
	end)
	reg({"unannoy", "unstalk"}, function() stopLoop("annoy") end)

	-- utilities & clipboard
	reg({"copyid", "placeid"}, function() if setclipboard then setclipboard(tostring(game.PlaceId)) end end)
	reg({"copyjob", "jobid"}, function() if setclipboard then setclipboard(tostring(game.JobId)) end end)
	reg({"copyjoin", "joinscript"}, function()
		if setclipboard then
			setclipboard(string.format('game:GetService("TeleportService"):TeleportToPlaceInstance(%d, "%s")', game.PlaceId, game.JobId))
		end
	end)
	reg({"delchar", "break"}, function() if lp.Character then lp.Character:BreakJoints() end end)
	reg({"stopall", "unall"}, function()
		for k in pairs(loops) do stopLoop(k) end
	end)

	return cmds
end
