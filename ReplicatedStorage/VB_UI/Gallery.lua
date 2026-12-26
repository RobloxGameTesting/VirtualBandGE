local window
return function(data)
	if window then
		window.toggle()
	else
		window = data.window({
			name = "VB_UI_Gallery",
			title = "GUI KIT",
			icon = "layers",
			coins = function(): number return 12450 end,
			build = function(state)
				local nav, v = state.nav({
					{ "buttons", "Buttons", "bolt" },
					{ "inputs", "Inputs", "sliders" },
					{ "data", "Cards", "grid" },
					{ "type", "Text", "note" },
				}, function(expected) state.show(expected) end)
				function state.show(p)
					data.clear(v)
					local scroll = data.scroll(v, {
						pad = { 4, 4, 14, 12 },
					}, 12)
					if p == "buttons" then
						for i, kind in ipairs({
							"primary",
							"normal",
							"quiet",
							"good",
							"danger",
						}) do
							local box = data.box(scroll, { LayoutOrder = i })
							data.list(box, 10, true, { Wraps = true })
							data.button(box, {
								text = kind:upper(),
								kind = kind,
								on = function()
									data.toast("Pressed " .. kind, kind == "danger" and "bad" or "good")
								end,
							})
							data.button(box, {
								text = "With icon",
								icon = "guitar",
								kind = kind,
								size = UDim2.fromOffset(170, data.rowH()),
							})
							data.iconButton(box, "heart", "Like", nil, { kind = kind })
							data.button(box, {
								text = "Off",
								kind = kind,
								disabled = true,
								size = UDim2.fromOffset(100, data.rowH()),
							})
						end
						data.button(scroll, {
							text = "Open a dialog",
							icon = "info",
							size = UDim2.fromOffset(220, data.rowH()),
							props = { LayoutOrder = 9 },
							on = function()
								data.dialog({
									title = "Delete this kit?",
									text = "You can not get it back.",
									buttons = {
										{ "Keep it", "normal" },
										{ "Delete", "danger", function()
												data.toast("Deleted", "bad")
											end },
									},
								})
							end,
						})
					elseif p == "inputs" then
						local v2 = { on = true, off = false, n = 4, s = 60, seg = "b", col = 1 }
						data.toggle(scroll, {
							label = "Stage lights",
							note = "Light beams and shows in the halls.",
							icon = "light",
							get = function() return v2.on end,
							set = function(on) v2.on = on end,
						})
						data.toggle(scroll, {
							label = "Reduce motion",
							get = function() return v2.off end,
							set = function(off) v2.off = off end,
						})
						data.stepper(scroll, {
							label = "Bars",
							min = 1,
							max = 16,
							get = function() return v2.n end,
							set = function(value) v2.n = value end,
						})
						data.slider(scroll, {
							label = "My instrument",
							min = 0,
							max = 150,
							step = 5,
							fmt = "%d %%",
							get = function() return v2.s end,
							set = function(value) v2.s = value end,
						})
						data.segment(scroll, {
							{ "a", "Small" },
							{ "b", "Medium" },
							{ "c", "Large" },
						}, function() end)("b")
						local v3 = {}
						for i, accent in ipairs(data.config.ACCENTS) do
							v3[i] = { i, accent[2], accent[1] }
						end
						data.swatches(scroll, v3, function(p2) data.setAccent(p2) end)(data.sheet.current)
						data.input(scroll, { hint = "Search songs", icon = "search" })
						data.tabs(scroll, {
							{ "1", "Guitars", "guitar" },
							{ "2", "Drums", "drums" },
							{ "3", "Pedals", "sliders" },
						}, function() end)("1", true)
					elseif p == "data" then
						local box = data.box(scroll, {})
						data.grid(box, { 180, 150 })
						for i, label in ipairs({ "Common", "Uncommon", "Rare", "Limited", "Legendary" }) do
							local card = data.card(box, {
								on = function(instance)
									data.selectCard(instance, not instance:GetAttribute("Selected"))
								end,
								label = label,
								props = { LayoutOrder = i },
							})
							data.pad(card, 12)
							data.text(card, label .. " guitar", "strong")
							data.badge(card, label:upper(), label, "star", {
								Position = UDim2.fromOffset(0, 28),
							})
							data.coins(card, i * 1250, "strong", {
								AnchorPoint = Vector2.new(0, 1),
								Position = UDim2.fromScale(0, 1),
							})
						end
						local box2 = data.box(scroll, { LayoutOrder = 2 })
						data.list(box2, 8, true, { Wraps = true })
						data.badge(box2, "OWNED", "good", "check")
						data.badge(box2, "LOCKED", "muted", "lock")
						data.badge(box2, "NEW", "accent", "sparkle")
						data.badge(box2, "ERROR", "bad", "warn")
						data.badge(box2, "IN PROGRESS", "info", "clock")
						data.progress(scroll, 0.62, { LayoutOrder = 3 })
						local empty = data.empty(scroll, "search", "No songs found", "Try another word.")
						empty.LayoutOrder = 4
					else
						for i, v2 in ipairs({ "huge", "title", "number", "heading", "strong", "body", "caption" }) do
							data.text(scroll, v2 .. "  Virtual Band 123  ที่นี่ กู้ ปั๊ม น้ำ", v2, { LayoutOrder = i })
						end
						data.para(
							scroll,
							"A longer text wraps over the width of its parent and uses the quiet colour. It must stay easy to read on a phone.",
							"body",
							{ LayoutOrder = 9 }
						)
					end
				end

				nav("buttons")
				state.show("buttons")
			end,
		})
		window.open()
	end
	return window
end