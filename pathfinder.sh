#!/usr/bin/env bash

shopt -s globstar dotglob
shopt -s extglob
#-----------------------------------
# Usage Section

#<usage>
#//Usage: pathfinder [ {-d|--debug} ] [ {-h|--help} | {-s|--show} ] <pattern>
#//
#//Description: Finds paths ending with <pattern> in your $HOME directory and
#//gives a list of choices. A chosen path will be copied to a file called
#//~/pf.out.
#//
#//Set an alias to change to that path, such as:
#//  alias pfcd='cd $( pathfinder --show )'
#//
#//Examples: pathfinder foo; pathfinder --debug bar
#//
#//Options:
#//	-d --debug	Enable debug mode
#//	-h --help	Display this help message
#//	-s --show	Show the contents of the output file
##</usage>

#<created>
# Created: 2026-06-23T09:18:52-04:00
# Tristan M. Chase <tristan.m.chase@gmail.com>
#</created>

#<depends>
# Depends on:
#  list
#  of
#  dependencies
#</depends>

#-----------------------------------
# TODO Section

#<todo>
# TODO
# * Insert script
# * Clean up stray ;'s
# * Modify command substitution to "$(this_style)"
# * Rename function_name() to function __function_name__ /\w+\(\)
# * Rename $variables to "${_variables}" /\$\w+/s+1 @v vEl,{n
# * Check that _variable="variable definition" (make sure it's in quotes)
# * Update usage, description, and options section
# * Update dependencies section

# DONE

#</todo>

#-----------------------------------
# License Section

#<license>
# Put license here
#</license>

#-----------------------------------
# Runtime Section

#<main>
# Initialize variables
#_temp="file.$$"
_share_dir=${HOME}/.local/share/$(basename -s .sh $0)
_out_file=${HOME}/.pf.out && touch "${_out_file}"

# List of temp files to clean up on exit (put last)
#_tempfiles=("${_temp}")

# Put main script here
function __main_script__ {

	# Make sure there is a <pattern> to find; If <pattern> is missing, print usage and exit 2
	__needs_arg__

	# Capture the results in an array (weed out .cache if necessary)
	_chooser_array=( $(printf "%b\n" $HOME/**/ | grep "${_arg}"/$) )

	# If <pattern> is not found, warn user and exit 1
	__arg_not_found__

	# If <pattern> is found, output the results to __chooser__
	_chooser_message="Choose directory"
	__chooser__
	cd "${_chosen_item}" && pwd
	printf "%b\n" "${_chosen_item}" > "${_out_file}"

} #end __main_script__
#</main>

#-----------------------------------
# Local functions

#<functions>
function __arg_not_found__ {
if [[ -z "${_chooser_array:-}" ]]; then
	printf "%b\n" "\"${_arg}\" not found." 1>&2
	exit 1
fi
}

function __chooser__ {
	# Set $_chooser_array and $_chooser_message before calling this function
	_chooser_count="${#_chooser_array[@]}"
	_chooser_array_keys=(${!_chooser_array[@]})
	if [[ "${_chooser_count}" -gt 1 ]]; then
		for _key in "${_chooser_array_keys[@]}"; do
			printf "%q %q\n" $((_key + 1)) "${_chooser_array[$_key]}"
		done | more -e
		printf "%b" "${_chooser_message}"
		printf " (enter number 1-"${_chooser_count}", anything else quits): "
		read _chooser_number
		case "${_chooser_number}" in
			(''|*[!0-9]*)	 return 3 ;; # not a number
			(*) 		if [[ "${_chooser_number}" -lt 1 ]] || [[ "${_chooser_number}" -gt "${_chooser_count}" ]]; then
				return 4
				fi ;; # not in range
		esac
	else
		_chooser_number="0"
	fi
	_chosen_item="$(printf "%b\n" "${_chooser_array[@]:$_chooser_number-1:1}")"
} # end __chooser__

function __local_cleanup__ {
	:
}

function __needs_arg__ {
if [[ -z "${_arg}" ]]; then
	__usage__
fi
}

function __script_name__ {
	_script_name=$(basename -s .sh "$0")
	printf "%b\n" "${_script_name}"
}


function __show_file__ {
	cat "${_out_file}"
	exit 0
}

#</functions>

#-----------------------------------
# Source helper functions
for _helper_file in functions colors git-prompt; do
	if [[ ! -e ${HOME}/."${_helper_file}".sh ]]; then
		printf "%b\n" "Downloading missing script file "${_helper_file}".sh..."
		sleep 1
		wget -nv -P ${HOME} https://raw.githubusercontent.com/tristanchase/dotfiles/main/"${_helper_file}".sh
		mv ${HOME}/"${_helper_file}".sh ${HOME}/."${_helper_file}".sh
	fi
done

source ${HOME}/.functions.sh

#-----------------------------------
# Get some basic options
# TODO Make this more robust
#<options>
shopt -s extglob
case "${1:-}" in
	(-d|--debug) __debugger__ ;;
	(-h|--help) __usage__ ;;
	(-s|--show) __show_file__ ;;
	(-*|--*)  printf "%b\n" "$(basename -s .sh "$0"): Option \""${1:-}"\" not recognized."  1>&2 ; __usage__  1>&2 ;;
	('') printf "%b\n" "$(basename -s .sh "$0"): Argument required." 1>&2 ; __usage__  1>&2 ;;
	(*) _arg="${1:-}"
esac
#</options>

#-----------------------------------
# Bash settings
# Same as set -euE -o pipefail
#<settings>
#set -o errexit
#set -o nounset
#set -o errtrace
#set -o pipefail
IFS=$'\n\t'
#</settings>

#-----------------------------------
# Main Script Wrapper
if [[ "${BASH_SOURCE[0]}" = "${0}" ]]; then
	trap __traperr__ ERR
	trap __ctrl_c__ INT
	trap __cleanup__ EXIT

	__main_script__


fi

exit 0
