#!/bin/sh

# Always reset at the end of a colored segment
RED="\033[31m"
GREEN="\033[32m"
YELLOW="\033[33m"
BLUE="\033[34m"
BOLD="\033[1m"
UNDER="\033[4m"
RESET="\033[0m"

# Gobal variable
DEBUG=0
DM_VAL="$1"

# Function
function get_dm_value(){

        [ $DEBUG == 1 ] && echo -e "dm_param: ${GREEN} ${@}.LowerLayers? ${RESET}"

	# parse member "LowerLayers"
	local ret=""

        ret=$( ubus-cli -a "$@"".LowerLayers?" )
        [ $DEBUG == 1 ] && echo -e "ret:"
        [ $DEBUG == 1 ] && echo -e "${RED}$ret${RESET}"

        local val
        val=$( echo $ret | awk -F"=" '{ target=$2; gsub(/"/, "", target); print target }' )
        [ $DEBUG == 1 ] && echo -e "val:"
        [ $DEBUG == 1 ] && echo -e "${RED}$val${RESET}"
	
        dm_val=${val}
}

function show_list(){

	local dm_val=$1
	local prefix=$2
	local is_first=1

	while true; do
		
		# show root member
		[ $is_first == 1 ] && \
			echo -e "${GREEN}$prefix$dm_val${RESET}" && \
			is_first=0

		# get value of member "LowerLayers" in dm object path
	        get_dm_value $dm_val

        	# check if DM_VAL empty
	        [ -z $dm_val ] && break

		# check if dm_val with multiple members
		prefix=${prefix}"  "
		
		if [ "${dm_val#*,}" != "$dm_val" ]; then
  			#echo "multiple"
			for v in ${dm_val//,/ }
			do
				show_list "$v" "$prefix"
			done	
			break
		else
			#echo "single"
        		echo -e "$prefix$dm_val"
			continue
		fi
	done
}

# Main

# todo: help message

[ -z "$DM_VAL" ] && DM_VAL="Logical.Interface.1"
show_list $DM_VAL
