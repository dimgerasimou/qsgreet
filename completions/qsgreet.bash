# SPDX-License-Identifier: GPL-3.0-or-later

_qsgreet()
{
	local words=
	case $COMP_CWORD:${COMP_WORDS[1]} in
	1:*) words='lock preview check options' ;;
	2:preview) words='greeter lock' ;;
	2:options) words='greeter lock theme' ;;
	esac
	COMPREPLY=($(compgen -W "$words" -- "${COMP_WORDS[COMP_CWORD]}"))
}
complete -F _qsgreet qsgreet
