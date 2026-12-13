local wasProximityDisabledFromOverride = false
disableProximityCycle = false
pr_lib.addCommand('setvoiceintent', {
    help = 'Define o modo de entrada de voz',
    params = {{ name = 'intent', type = 'string', help = 'speech ou music' }},
}, function(args)
	if GetConvarInt('voice_allowSetIntent', 1) == 1 then
		local intent = args.intent
		if intent == 'speech' then
			MumbleSetAudioInputIntent(joaat('speech'))
		elseif intent == 'music' then
			MumbleSetAudioInputIntent(joaat('music'))
		end
		PMAStateSet('voiceIntent', intent)
	end
end)
pr_lib.addCommand('vol', {
    help = 'Define o volume do radio e telefone',
    params = {{ name = 'volume', type = 'number', help = 'Volume de 1 a 100' }},
}, function(args)
    setVolume(args.volume)
end)

exports('setAllowProximityCycleState', function(state)
	type_check({ state, "boolean" })
	disableProximityCycle = state
end)

function setProximityState(proximityRange, isCustom)
	local voiceModeData = Cfg.voiceModes[mode]
	if PMAMegaphone then PMAMegaphone.setBaseRange(proximityRange)
	else MumbleSetTalkerProximity(proximityRange + 0.0) end
	PMAStateSet('proximity', {
		index = mode,
		distance = proximityRange,
		mode = isCustom and "Custom" or voiceModeData[2],
	}, true)
	sendUIMessage({
		-- JS expects this value to be - 1, "custom" voice is on the last index
		voiceMode = isCustom and #Cfg.voiceModes or mode - 1
	})
end

exports("overrideProximityRange", function(range, disableCycle)
	type_check({ range, "number" })
	setProximityState(range, true)
	if disableCycle then
		disableProximityCycle = true
		wasProximityDisabledFromOverride = true
	end
end)

exports("clearProximityOverride", function()
	local voiceModeData = Cfg.voiceModes[mode]
	setProximityState(voiceModeData[1], false)
	if wasProximityDisabledFromOverride then
		disableProximityCycle = false
	end
end)

pr_lib.addCommand('cycleproximity', { help = 'Alternar alcance de voz' }, function()
	-- Proximity is either disabled, or manually overwritten.
	if GetConvarInt('voice_enableProximityCycle', 1) ~= 1 or disableProximityCycle then return end
	local newMode = mode + 1

	-- If we're within the range of our voice modes, allow the increase, otherwise reset to the first state
	if newMode <= #Cfg.voiceModes then
		mode = newMode
	else
		mode = 1
	end

	setProximityState(Cfg.voiceModes[mode][1], false)
	TriggerEvent('pma-voice:setTalkingMode', mode)
end)
if gameVersion == 'fivem' then
	RegisterKeyMapping('cycleproximity', 'Cycle Proximity', 'keyboard', GetConvar('voice_defaultCycle', 'F11'))
end

-- hacky workaround to the fact that you can't bind secondary key mappings to PTT
if gameVersion == 'fivem' then
	local isSecondaryPttPressed = false

	pr_lib.addCommand("+secondary_ptt", {}, function()
		isSecondaryPttPressed = true
		CreateThread(function()
			while isSecondaryPttPressed do
				SetControlNormal(0, 249, 1.0)
				SetControlNormal(1, 249, 1.0)
				SetControlNormal(2, 249, 1.0)

				Wait(0)
			end
		end)
	end)

	pr_lib.addCommand("-secondary_ptt", {}, function()
		isSecondaryPttPressed = false
	end)

	RegisterKeyMapping('+secondary_ptt', 'A keybind that lets you have a secondary PTT', 'PAD_ANALOGBUTTOn', GetConvar('voice_defaultSecondary', 'LUP_INDEX'))
end
