#!/usr/bin/env bash

# welcome. This file is the main runner, here we have helpers for ipnut verification and a coupple for other files (funcs passed down)
# collapse items on the case statement to make things clear, most of the bulk is necessary verification
# see main sections mlabeled with ...=== xyz ===...

# comments are clear, and persist for first 1-2 instances of code use. However, they are not present for every reuse of a function, as an example.

# run --help to get started or read our docs.

# exit when we catch err (return blocks stop code execution)
set -e

source ./delete/main.sh
source ./update/main.sh
source ./create/main.sh
source ./search/main.sh
source ./sync/main.sh
source ./tick/main.sh

# ========== CONSTANTS ==========
DATA_DIR=~/Desktop/shell-data
ARCHIVE_PATH=~/Desktop/shell-data/archive/archive.txt

# ========== GLOBAL HELPER FUNCTIONS ==========
function raise_input_error(){
    echo ensure you follow options with correct values
    echo run '--help' to see commands
}
function calc_status(){
    local TODAY=$(date +%Y-%m-%d)
    local TOMORROW=$(date -v+1d +%Y-%m-%d)
    if [[ $1 < $TODAY ]]; then
        echo overdue
    elif [[ $1 == "$TODAY" ]]; then
        echo due
    elif [[ $1 == "$TOMORROW" ]]; then
        echo due_tomorrow
    else
        echo ok
    fi
}

# ========== VERIFICATION HELPERS ==========
function verify_importance(){
    local keyword=$1
    local -n array_ref=$2 # make an alias to the associative arrays (so you can assign) (same for all verification helpers)
    case "$1" in
        low|medium|high)
            array_ref["importance"]=$1
        ;;
        *)
            echo ensure you set the importance level of your task!
            raise_input_error
            return 1
        ;;
    esac
}
function verify_date(){
    local keyword=$1
    local -n array_ref=$2
    if [[ ${#keyword} -ne 10 ]] || (( 10#${keyword:8} > 31 )) || (( 10#${keyword:5:2} > 12 )) || [[ ! $(date -j -f "%Y-%m-%d" "$keyword" "+%Y-%m-%d" 2>/dev/null) == "$keyword" ]]; then
        echo bad date
        raise_input_error
        return 1
    else
        array_ref["date"]=$keyword
    fi
}
function verify_repeat(){
    local keyword=$1
    local -n array_ref=$2
    case "$keyword" in
        daily|weekly|monthly|never)
            array_ref["repeat"]=$keyword
        ;;
        *)
            raise_input_error
            return 1
        ;;
    esac
}
function verify_id(){
    local keyword=$1
    local -n array_ref=$2

    grep -q ^$keyword: ${array_ref["file"]}
    if [[ $? -ne 0 ]]; then
        echo could not find id $keyword in ${array_ref["file"]}
        echo make row with the specified id exists and that you have passed '--file' BEFORE '--id'
        return 1
    else
        echo found todo $keyword
        echo
        array_ref["id"]=$keyword
    fi
}
function verify_name(){
    local keyword=$1
    local -n arr_ref=$2
    if [[ $keyword == "" ]] || [[ $keyword == "--"* ]]; then
        raise_input_error
        return 1
    else
        arr_ref["name"]=$keyword
    fi
}
function verify_tags(){
    local keyword=$1
    local -n arr_ref=$2
    # ensureing the following is not another option
    if [[ $keyword == "--"* ]]; then
        raise_input_error
        return 1
    else
        arr_ref["tag"]=$keyword
    fi
}
function verify_listfile_exist(){
    local keyword=$1
    local -n arr_dir=$2
    local command_string=$3
    # check if archive is in command
    if [[ $command_string == *"--archive"* ]]; then
        # check if file exists at path, if not make it
        if [[ ! -f "$ARCHIVE_PATH" ]]; then
            mkdir ~/Desktop/shell-data/archive/
            touch $ARCHIVE_PATH
            
            # say it is empty (cant be searched)
            echo your archive is empty. Complete some tasks to fill it
            raise_input_error
            return 1
        fi
        arr_dir["file"]=$ARCHIVE_PATH
    elif [[ ! -f  $DATA_DIR/$keyword ]] || [[ $keyword != *".txt" ]]; then
        echo no list named $keyword exists.
        raise_input_error
        return 1
    # make sure target file not empty
    elif [[ ! -s  $DATA_DIR/$keyword ]]; then
        echo todo list is empty.
        raise_input_error
        return 1
    else
        arr_dir["file"]=$DATA_DIR/$keyword
    fi
}

# ========== ASSOC ARRAYS ==========
declare -A CREATE=(
    ["file"]="$DATA_DIR/"
    ["name"]=""
    ["importance"]="low"
    ["date"]=$(date +%Y-%m-%d)
    ["repeat"]="never"
    ["tags"]=""
    ["status"]="ok"
)
declare -A UPDATE=(
    ["id"]="" # need here for update function, thoguh not accessable/ in use for create
    ["file"]="$DATA_DIR/"
    ["name"]=""
    ["importance"]=""
    ["date"]=""
    ["repeat"]=
    ["tags"]=""
    ["status"]=""
)
declare -A DELETE=(
    ["id"]=""
    ["file"]="$DATA_DIR/"
)
declare -A SEARCH=(
    ["file"]="$DATA_DIR/"
    # "overdue", "ok", "due", "due_tomorrow"
    ["status"]=""
    # select files in given scope with only these x in them...
    ["tag"]=""
    ["name"]=""
    ["id"]=""
    # "due_date", "importance"
    ["order_by"]=""
    # "ascending", "descending"
    ["order"]=""
)

# ========== MAIN ==========
case $1 in
    --create)
        # keep count of index, starting at 2
        arg_counter=2
        # for all commands after '--...'
        for i in "${@:2}"
        do
            if [[ "${i::2}" != "--"* ]]; then
                arg_counter=$((arg_counter + 1))
                continue
            else
                # increment arg counter to stay as the var ahead of i
                arg_counter=$((arg_counter + 1))
                
                # now we have an option that states what the next value is
                keyword=$(echo ${@:$arg_counter} | cut -d' ' -f1 )
                
                # assign vars to assoc arrs after verification
                if [[ $i == "--list" ]];then
                    if [[ $keyword != *".txt" ]]; then
                        echo ensure your file ends in ".txt"
                        raise_input_error
                        return 1
                    else
                        CREATE["file"]=$DATA_DIR/$keyword
                    fi
                fi

                if [[ $i == "--importance" ]];then
                    verify_importance "$keyword" CREATE
                fi

                if [[ $i == "--date" ]];then
                    verify_date $keyword CREATE
                fi

                if [[ $i == "--repeat" ]];then
                    verify_repeat $keyword CREATE
                fi

                if [[ $i == "--tags" ]];then
                    verify_tags $keyword CREATE
                fi

                if [[ $i == "--name" ]]; then
                    verify_name $keyword CREATE
                fi
            fi
        done
        # run create
        create
    ;;
    
    --delete)
        # keep count of index, starting at 2
        arg_counter=2
        for i in "${@:2}"
        do
            if [[ "${i::2}" != "--"* ]]; then
                arg_counter=$((arg_counter + 1))
                continue
            else
                # increment arg counter to stay as the var ahead of i
                arg_counter=$((arg_counter + 1))
                
                # now we have an option that states what the next value is
                keyword=$(echo ${@:$arg_counter} | cut -d' ' -f1 )

                if [[ $i == "--list" ]];then
                    verify_listfile_exist $keyword DELETE "${*:2}"
                fi
                
                if [[ $i == "--archive" ]]; then
                    echo archive is read-only
                    raise_input_error
                    return 1
                fi

                if [[ $i == "--id" ]];then
                    verify_id $keyword DELETE
                fi
            fi
        done
        # run delete
        delete_func
    ;;

    --update)
        # keep count of index, starting at 2
        arg_counter=2
        for i in "${@:2}"
        do
            if [[ "${i::2}" != "--"* ]]; then
                arg_counter=$((arg_counter + 1))
                continue
            else
                # increment arg counter to stay as the var ahead of i
                arg_counter=$((arg_counter + 1))
                
                # now we have an option that states what the next value is
                keyword=$(echo ${@:$arg_counter} | cut -d' ' -f1 )
                
                # verify vars (just like pervious)
                if [[ $i == "--list" ]];then
                    verify_listfile_exist $keyword UPDATE "${*:2}"
                fi

                if [[ $i == "--archive" ]]; then
                    echo archive is read-only
                    raise_input_error
                    return 1
                fi

                if [[ $i == "--id" ]];then
                    verify_id $keyword UPDATE
                fi

                if [[ $i == "--importance" ]];then
                    verify_importance "$keyword" UPDATE
                fi

                if [[ $i == "--date" ]];then
                    verify_date $keyword UPDATE
                fi

                if [[ $i == "--repeat" ]];then
                    verify_repeat $keyword UPDATE
                fi

                if [[ $i == "--tags" ]];then
                    verify_tags $keyword UPDATE
                fi

                if [[ $i == "--name" ]]; then
                    verify_name $keyword UPDATE
                fi
            fi
        done
        update
    ;;

    --search)
        # run sync
        sync_func

        # keep count of index, starting at 2
        arg_counter=2
        for i in "${@:2}"
        do
            if [[ "${i::2}" != "--"* ]]; then
                arg_counter=$((arg_counter + 1))
                continue         
            else
                # increment arg counter to stay as the var ahead of i
                arg_counter=$((arg_counter + 1))
                
                # now we have an option that states what value is next
                keyword=$(echo ${@:$arg_counter} | cut -d' ' -f1 )
                
                # set vars to assoc arrs
                if [[ $i == "--list" ]]; then
                    # check if --archive is in there -- if it is then 
                    verify_listfile_exist $keyword SEARCH "${*:2}"
                fi

                if [[ $i == "--archive" ]]; then
                    # check if --archive is in there -- if it is then 
                    verify_listfile_exist "" SEARCH "${*:2}"
                fi


                if [[ $i == "--status" ]]; then
                    case "$keyword" in
                        overdue | ok | due | due_tomorrow)
                            SEARCH["status"]=$keyword
                            ;;
                        *)
                            raise_input_error
                            return 1
                        ;;
                    esac
                fi

                if [[ $i == "--tag" ]]; then
                    verify_tags $keyword SEARCH
                fi

                if [[ $i == "--name" ]]; then
                    verify_name $keyword SEARCH
                fi

                if [[ $i == "--id" ]]; then
                    verify_id $keyword SEARCH
                fi

                if [[ $i == "--order_by" ]]; then
                    case "$keyword" in
                        due_date | importance)
                            SEARCH["order_by"]=$keyword
                            ;;
                        *)
                            raise_input_error
                            return 1
                        ;;
                    esac
                fi

                if [[ $i == "--order" ]]; then
                    case "$keyword" in
                        ascending | descending)
                            SEARCH["order"]=$keyword
                            ;;
                        *)
                            raise_input_error
                            return 1
                        ;;
                    esac
                fi
            fi
        done
        search_func
    ;;
    --help)
        echo helper cmd
    ;;
    --tick)
        # convert the passed command optoisn to an array to count
        cmd_options_array=( "${@:2}" )
        if [[ ${#cmd_options_array[@]} > 4 ]]; then
            echo when ticking an item input must be of max len 4
            raise_input_error
            return 1
        fi

        arg_counter=2
        # iterate each to populat the assoc arr
        for i in "${@:2}"
        do
            if [[ "${i::2}" != "--"* ]]; then
                arg_counter=$((arg_counter + 1))
                continue         
            else
                arg_counter=$((arg_counter + 1))
                keyword=$(echo ${@:$arg_counter} | cut -d' ' -f1 )

                if [[ $i == "--list" ]]; then
                    verify_listfile_exist $keyword DELETE "${@:2}"
                fi

                if [[ $i == "--id" ]]; then
                    verify_id $keyword DELETE
                fi
            fi
        done
        tick_func
    ;;
    *)
        echo error reading input. Run '--help' to see all commands
        return 1
    ;;
esac
