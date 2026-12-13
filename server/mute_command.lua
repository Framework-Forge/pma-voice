local function canMute(source)
    return source == 0 or pr_lib.ace.isPlayerAceAllowed(source, 'command.muteply')
end

pr_lib.addCommand('muteply', {
    help = 'Alternar o mudo de um jogador', access = 'admin', restricted = true, ace = 'command.muteply',
    canAccess = canMute, suggestionAccess = canMute,
    params = {
        { name = 'target', type = 'playerId' },
        { name = 'duration', type = 'number', optional = true },
    },
}, function(source, args)
    if canMute(source) then
        TriggerEvent('pma-voice:internal:muteCommand', source, args.target, args.duration or 900)
    end
end)
