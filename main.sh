#!/usr/bin/env bash

source ./delete/main.sh
source ./update/main.sh
source ./create/main.sh
source ./search/main.sh

# helper function to save re-writing err
function raise_input_error(){
    echo ensure you follow options with correct values
    echo run '--help' to see commands
    return 1
}

# constants
DATA_DIR=~/Desktop/shell-data
ARCHIVE_DIR=~/Desktop/archive-shell-data
declare -A SEARCH=(
    # default to all files being read
    # validate by: checking ending in .txt if not equal to DATA_DIR, 
    ["file"]="$DATA_DIR/"

    # archive?
    ["archive"]=false
    
    # specifies daterange based on status
    # filter by task status (overdue, ok, due, due_tomorrow)
    ["task_status"]=""
    
    # select files in given scope with only these tags in them
    # defaul is blank, as this can run every time
    ["tag"]=""
    ["name"]=""
    ["id"]=""


    # order by
    # Literal["due_date", "importance"]
    ["order_by"]=""
    
    # order shown
    # Literal["ascending", "descending"]
    ["order"]=""
)

# main delegator
case $1 in
    --create)
        # change to command only
        create "${@:2}"
    ;;
    
    --delete)
        # good?
        delete "${@:2}"
    ;;

    --update)
    # change to command only
        update "${@:2}"
    ;;

    --search)
        # run sync

        # keep count of index, starting at 2
        arg_counter=2
        # for all commands after 'search'
        for i in "${@:2}"
        do
            if [[ "${i::2}" != "--"* ]]; then
                arg_counter=$((arg_counter + 1))
                continue
            
            # case of '--archive' which has no value following it
            elif [[ $i == "--archive" ]]; then
                # check syntax
                SEARCH["archive"]=true
            
            else
                # increment arg counter to stay as the var ahead of i
                arg_counter=$((arg_counter + 1))
                
                # now we have an option that states what the next value is
                # put it throgh the if's to build the search
                keyword=$(echo ${@:$arg_counter} | cut -d' ' -f1 )
                
                # set file
                if [[ $i == "--file" ]]; then
                    # check that the file passed exists and ends in .txt
                    if [[ ! -f $DATA_DIR/$keyword ]]; then
                        raise_input_error
                    else
                        # we know file exists
                        SEARCH["file"]=$DATA_DIR/$keyword
                    fi
                fi

                # set task_status
                if [[ $i == "--status" ]]; then
                    # ensure keyword is one of these
                    case "$keyword" in
                        overdue | ok | due | due_tomorrow)
                            SEARCH["task_status"]=$keyword
                            ;;
                        *)
                            raise_input_error
                        ;;
                    esac
                fi

                # set tag
                if [[ $i == "--tag" ]]; then
                    # if it is empty, raie err. (usually empty when value not passed)
                    if [[ $keyword == "" ]]; then
                        raise_input_error
                    else
                        SEARCH["tag"]=$keyword
                    fi
                fi

                # set name
                if [[ $i == "--name" ]]; then
                    # if it is empty, raie err. (usually empty when value not passed)
                    if [[ $keyword == "" ]]; then
                        raise_input_error
                    else
                        SEARCH["name"]=$keyword
                    fi
                fi

                # set name
                if [[ $i == "--id" ]]; then
                    # if it is empty, raie err. (usually empty when value not passed)
                    if [[ $keyword == "" ]]; then
                        raise_input_error
                    else
                        SEARCH["id"]=$keyword
                    fi
                fi

                # set order-by
                if [[ $i == "--order-by" ]]; then
                    # ensure keyword is one of these
                    case "$keyword" in
                        due_date | importance)
                            SEARCH["order_by"]=$keyword
                            ;;
                        *)
                            raise_input_error
                        ;;
                    esac
                fi

                # set order
                if [[ $i == "--order" ]]; then
                    # ensure keyword is one of these
                    case "$keyword" in
                        ascending | descending)
                            SEARCH["order"]=$keyword
                            ;;
                        *)
                            raise_input_error
                        ;;
                    esac
                fi
            fi
        done
        # NOW ALL VARS FROM COMMAND ARE SET FOR SEARCH. FUNCTION CAN BEGIN
        
        # =====
        search_func
        # =====
    ;;

    *)
        echo error reading input. Run '--help' to see all commands
    ;;
esac
