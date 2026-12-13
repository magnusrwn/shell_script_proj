#!/usr/bin/env bash

# welcome. This file is the main runner, here we have helpers for ipnut verification and a coupple for other files (funcs passed down)
# collapse items on the case statement to make things clear, most of the bulk is necessary verification
# see main sections mlabeled with ...=== xyz ===...

# comments are clear, and persist for first 1-2 instances of code use. However, they are not present for every reuse of a function, as an example.

# run --help to get started or read our docs.

# exit when we catch err (return blocks stop code execution)
set -e

# importing logic funcs
source ./delete/main.sh
source ./update/main.sh
source ./create/main.sh
source ./search/main.sh
source ./sync/main.sh
source ./tick/main.sh

# ========== CONSTANTS ==========
DATA_DIR=~/Desktop/shell-data
ARCHIVE_PATH=~/Desktop/shell-data/archive/archive.txt

# ensure the data dir always exists before any command runs (same approach as the archive)
if [[ ! -d "$DATA_DIR" ]]; then
    mkdir "$DATA_DIR"
fi

# ========== GLOBAL HELPER FUNCTIONS ==========
function raise_input_error(){
    # global helper
    echo "run '--help' to see all commands and their options."
}
function calc_status(){
    # global helper: calculates the 'status' field given correct positional args, rather than repeating logic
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
            echo "error. --importance must be one of: low, medium, high."
            raise_input_error
            return 1
        ;;
    esac
}
function verify_date(){
    local keyword=$1
    local -n array_ref=$2
    if [[ ${#keyword} -ne 10 ]] || (( 10#${keyword:8} > 31 )) 2>/dev/null || (( 10#${keyword:5:2} > 12 )) 2>/dev/null || [[ ! $(date -j -f "%Y-%m-%d" "$keyword" "+%Y-%m-%d" 2>/dev/null) == "$keyword" ]]; then
        echo "error. --date must be a real date in YYYY-MM-DD format."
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
            echo "error --repeat must be one of: never, daily, weekly, monthly."
            raise_input_error
            return 1
        ;;
    esac
}
function verify_id(){
    local keyword=$1
    local -n array_ref=$2

    if ! grep -q ^$keyword: ${array_ref["file"]} 2>/dev/null; then
        echo "error. No task with id '$keyword' found."
        echo "check the id exists, and that --list COMES BEFORE --id."
        return 1
    else
        array_ref["id"]=$keyword
    fi
}
function verify_name(){
    local keyword=$1
    local -n arr_ref=$2
    if [[ $keyword == "" ]] || [[ $keyword == "--"* ]]; then
        echo "error. --name needs a value."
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
    # also reject empty values and ':' (the field separator in list files)
    if [[ $keyword == "" ]] || [[ $keyword == "--"* ]] || [[ $keyword == *":"* ]]; then
        echo "error. tags need a valid value (no ':' allowed)."
        raise_input_error
        return 1
    else
        arr_ref["tags"]=$keyword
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
            mkdir -p ~/Desktop/shell-data/archive/
            touch $ARCHIVE_PATH
            
            # say it is empty (cant be searched)
            echo "your archive is empty. Tick off some tasks to fill it, and then try again."
            return 1
        fi
        arr_dir["file"]=$ARCHIVE_PATH
    elif [[ ! -f  $DATA_DIR/$keyword ]] || [[ $keyword != *".txt" ]]; then
        echo "error. no list named '$keyword' found. Ensure --list ends in .txt"
        raise_input_error
        return 1
    # make sure target file not empty
    elif [[ ! -s  $DATA_DIR/$keyword ]]; then
        echo "list '$keyword' is empty. Add tasks."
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
    ["tags"]=""
    ["name"]=""
    ["id"]=""
    ["importance"]=""
    # "importance"
    ["order_by"]=""
    # "ascending", "descending"
    ["order"]=""
)

# ========== MAIN ==========
case $1 in
    --create)
        # note that each case follows a very similar patters of case -> verification -> populate associative array -> run function. 
        
        # keep count of index, starting at 2
        arg_counter=2
        # for all commands after '--...'
        for i in "${@:2}"
        do
            # if the iterated-on word is not an option, then we skip it and ++ to the counter, as we can only draw value from the users input when we hit an option
            if [[ "${i::2}" != "--"* ]]; then
                arg_counter=$((arg_counter + 1))
                continue
            else
                # increment arg counter to stay as the var ahead of i
                arg_counter=$((arg_counter + 1))
                
                # now we have an option that states what the next value is (relative pairing)
                keyword=$(echo ${@:$arg_counter} | cut -d' ' -f1 )
                
                # assign vars to assoc arrs after verifying that the input is valid
                # using assoc arrs gives a great deal more flexibilty and forgiveness in typing the command
                # it also allows for very concrete, easy to read verification
                if [[ $i == "--list" ]];then
                    if [[ $keyword != *".txt" ]]; then
                        echo "error. --list must end in .txt"
                        raise_input_error
                        exit 1
                    else
                        CREATE["file"]=$DATA_DIR/$keyword
                    fi
                fi

                if [[ $i == "--importance" ]];then
                    verify_importance "$keyword" CREATE
                fi

                if [[ $i == "--date" ]];then
                    verify_date "$keyword" CREATE
                fi

                if [[ $i == "--repeat" ]];then
                    verify_repeat "$keyword" CREATE
                fi

                if [[ $i == "--tags" ]];then
                    verify_tags "$keyword" CREATE
                fi

                if [[ $i == "--name" ]]; then
                    verify_name "$keyword" CREATE
                fi
            fi
        done
        # run create
        create_func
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
                    echo "error. archive is read-only, you can not run --delete on it."
                    # hard stop (exit, rather than return, as not in function)
                    exit 1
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
                    echo "error. the archive is read-only, you can not update it"
                    # hard stop (exit as can only return from a function)
                    exit 1
                fi

                if [[ $i == "--id" ]];then
                    verify_id $keyword UPDATE
                fi

                if [[ $i == "--importance" ]];then
                    verify_importance "$keyword" UPDATE
                fi

                if [[ $i == "--date" ]];then
                    verify_date "$keyword" UPDATE
                fi

                if [[ $i == "--repeat" ]];then
                    verify_repeat "$keyword" UPDATE
                fi

                if [[ $i == "--tags" ]];then
                    verify_tags "$keyword" UPDATE
                fi

                if [[ $i == "--name" ]]; then
                    verify_name "$keyword" UPDATE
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
                            echo "error. --status is literal and must be one of: 'overdue', 'due', 'due_tomorrow', 'ok'."
                            raise_input_error
                            exit 1
                        ;;
                    esac
                fi

                if [[ $i == "--tag" ]]; then
                    verify_tags "$keyword" SEARCH
                fi

                if [[ $i == "--name" ]]; then
                    verify_name "$keyword" SEARCH
                fi

                if [[ $i == "--id" ]]; then
                    verify_id $keyword SEARCH
                fi

                if [[ $i == "--importance" ]]; then
                    verify_importance "$keyword" SEARCH
                fi

                if [[ $i == "--order_by" ]]; then
                    case "$keyword" in
                        importance)
                            SEARCH["order_by"]=$keyword
                            ;;
                        *)
                            echo "error. you can only --order_by 'importance'"
                            raise_input_error
                            exit 1
                        ;;
                    esac
                fi

                if [[ $i == "--order" ]]; then
                    case "$keyword" in
                        ascending | descending)
                            SEARCH["order"]=$keyword
                            ;;
                        *)
                            echo "error. --order is literal andmust be 'ascending' or 'descending'."
                            raise_input_error
                            exit 1
                        ;;
                    esac
                fi
            fi
        done
        search_func
    ;;
    --help)
        echo
        echo
        echo
        echo Command: '--create'
        echo   Allowed options:
        echo   - '--list'        Name of your list '(file)'. Ends in .txt. Required
        echo   - '--name'        Name of a task on your list
        echo   - '--importance'  Importance of the task '(high, medium, low)'
        echo   - '--date'        Due date of task '(YYYY-MM-DD)'
        echo   - '--repeat'      Task auto-repeat period '(never, daily, weekly, monthly)'
        echo   - '--tags'        Tags for task. Seperated with commas, with no space.
        echo   - '--status'      Calculated with due date. '(overdue, due, due_tomorrow, ok)' where overdue means the due date has been, due means it is currently the due date, due_tomorrow meaning the task is due tomorrow, and ok meaning that the task is due after tomorrow.
        echo
        echo 
        echo Command: '--update'
        echo   Allowed options:
        echo   - '--id'          Id of the task you intend to update. Required
        echo   - '--list'        Name of your list '(file)'. Ends in '.txt'. Required
        echo   - '--name'        The NEW name of your task
        echo   - '--importance'  The NEW importance of the task '(high, medium, low)'
        echo   - '--date'        The NEW due date of task '(YYYY-MM-DD)'
        echo   - '--repeat'      The NEW auto-repeat period  for the task '(never, daily, weekly, monthly)'
        echo   - '--tags'        The NEW tags for the task. Seperated with commas, with no space.
        echo   - '--status'      Calculated with new due date '(overdue, due, due_tomorrow, ok)' where overdue means the due date has been, due means it is currently the due date, due_tomorrow meaning the task is due tomorrow, and ok meaning that the task is due after tomorrow.
        echo
        echo 
        echo Command: '--delete'
        echo   Allowed options:
        echo   - '--id'          Id of the task you intend to delete
        echo   - '--list'        The list of the item you intend to delete, OR '(when id is blank)' the list '(file)' you intend to delete. Must end in .txt. Required
        echo
        echo 
        echo Command: '--search'
        echo   Allowed options:
        echo   - '--archive'     Adding this means you search the archive of your completed tasks.
        echo   - '--list'        Filtering by the name of your list '(file).' Ends in .txt. Default is all lists.
        echo   - '--name'        Filtering by the name of a task on your list.
        echo   - '--importance'  Filtering by the importance of the task '(high, medium, low).'
        echo   - '--tag'         Filter by a tag on the task.
        echo   - '--status'      Filter by task status, where "overdue" means the due date has been, "due" means it is due today, "due_tomorrow" meaning the task is due tomorrow, and "ok" meaning that the task is due after tomorrow.
        echo   - '--order_by'      Order results by importance. Ascending is the default. The only valid argument is "importance"
        echo   - '--order'       Change the order to descending '(based on importance).' This must be passed last, and after '--order_by'
        echo ===============================================================================================================
        echo '|  NOTE: When searching you must structure the query as: "cmd --search [FILTERS] [SORTING] [ORDER]"           |'
        echo '| For example, "cmd --search --list test.txt --tag work --status due --order_by importance --order descending"|'
        echo ===============================================================================================================
        echo
        echo 
        echo Command: '--tick'
        echo   Allowed options:
        echo   - '--id'            The id of the task you would like to tick as complete. Required
        echo   - '--list'          The list where you would find the desired task. Required
        echo
        echo
    ;;
    --tick)
        # convert the passed command optoisn to an array to count
        cmd_options_array=( "${@:2}" )
        if [[ ${#cmd_options_array[@]} > 4 ]]; then
            echo "error. --tick only takes --list and --id."
            raise_input_error
            exit 1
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
        echo "unknown or missing command"
        raise_input_error
        exit 1
    ;;
esac
