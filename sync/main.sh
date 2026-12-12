function get_highest_id(){
    # takes file as input
    echo $(cut -d':' -f1 $1| sort -n | tail -1)
}

function get_valid_date(){
    local START_DATE=$1
    local JUMP=$2
    local TODAY=$(date +"%Y-%m-%d")
    while [[ "$START_DATE" < "$TODAY" ]]
    do
        case $JUMP in
        # note that (i believe based off stack overflow messages) the below date vars will only work on macOS (different syntax used for other devices)
        # -j means skip the part where it gets current time/date
        # -f for ipnut format
        # <var> for the start date (as it is named) (these are relative time ops)
        # +%... for output format
        daily)
            START_DATE=$(date -j -v+1d -f "%Y-%m-%d" "$START_DATE" +%Y-%m-%d)
        ;;
        weekly)
            START_DATE=$(date -j -v+1w -f"%Y-%m-%d" "$START_DATE" +%Y-%m-%d)
        ;;
        monthly)
            START_DATE=$(date -j -v+1m -f"%Y-%m-%d" "$START_DATE" +%Y-%m-%d)
        ;;
        *)
            # '>&2' to make sure it does not get passed back to where it was called as the functions return, but raises error
            echo "sync error" >&2
            return 1
        ;;
        esac
    done
    # return
    echo $START_DATE
}

function sync_func(){
    # if there no lists in the data dir, error silently, echo, then return
    if [[ -z $(ls "$DATA_DIR"/*.txt 2>/dev/null) ]]; then
        echo "no lists found. To create a new list run: --create --list <name>.txt --name <task>... etc"
        return 1
    fi

    for f in "$DATA_DIR"/*.txt
    do
        # get the highest id here
        local HIGH_ID=$(get_highest_id $f)

        # make a tmep file to place updates
        local TMP=$(mktemp)

        # read contents of file
        while IFS=':' read -r id file name importance date repeat tags status
        do
            # regular row to rewrite with updated status
            # never repeat this task. If it is set to something other than 'never'
            # that is caught next and passed on to a new task
            local ROW="$id:$file:$name:$importance:$date:never:$tags:"
            
            # new day means calc a new status
            local S=$(calc_status $date)
            # set s to get the correct line ending
            ROW+=$S

            # check if row has recuring task
            if [[ $S == "overdue" ]] && [[ $repeat != "never" ]]; then
                # add one to the highest id (to put in row)
                HIGH_ID=$((HIGH_ID + 1))
                local VALID_DATE=$(get_valid_date $date $repeat)
                local VALID_S=$(calc_status $VALID_DATE)

                # keep repeating this new task (pass $repeat)
                local NEW_ROW="$HIGH_ID:$file:$name:$importance:$VALID_DATE:$repeat:$tags:$VALID_S"
                echo "$NEW_ROW" >> "$TMP"
            fi

            # append existing row regaurdless
            echo "$ROW" >> "$TMP"
        done < $f

        # write temp to $f
        cat $TMP > $f
    done
}
