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
COUNT=0


# Function
function get_dm_value(){
        [ $DEBUG == 1 ] && echo -e "dm_param: ${GREEN} ${@}.LowerLayers? ${RESET}"

        local ret=$( ubus-cli -a "$@"".LowerLayers?" )
        [ $DEBUG == 1 ] && echo -e "ret:"
        [ $DEBUG == 1 ] && echo -e "${RED}$ret${RESET}"

        local val
        val=$( echo $ret | awk -F"=" '{ target=$2; gsub(/"/, "", target); print target }' )
        [ $DEBUG == 1 ] && echo -e "val:"
        [ $DEBUG == 1 ] && echo -e "${RED}$val${RESET}"

        DM_VAL=${val}
}




# Main

[ -z "$DM_VAL" ] && DM_VAL="Logical.Interface.1"
COUNT=0
while true; do
        echo -e "($COUNT) $DM_VAL"
        get_dm_value $DM_VAL

        # while condition
        [ -z $DM_VAL ] && break

        #
        COUNT=$((COUNT+1))
done
