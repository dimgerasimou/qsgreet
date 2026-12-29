# SPDX-License-Identifier: GPL-3.0-or-later

function __qsgreet_after
    test (string join ' ' (commandline -opc)) = "$argv"
end

complete -c qsgreet -f
complete -c qsgreet -n '__qsgreet_after qsgreet' -a lock -d 'lock the session'
complete -c qsgreet -n '__qsgreet_after qsgreet' -a preview -d 'look at a screen'
complete -c qsgreet -n '__qsgreet_after qsgreet' -a check -d 'list mistakes in the settings'
complete -c qsgreet -n '__qsgreet_after qsgreet' -a options -d 'list every option'
complete -c qsgreet -n '__qsgreet_after qsgreet preview' -a 'greeter lock'
complete -c qsgreet -n '__qsgreet_after qsgreet options' -a 'greeter lock theme'
