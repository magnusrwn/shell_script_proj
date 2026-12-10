function update(){
    # get line number to switch (we know it exists in this file from previous validation)
    local SWITCH_LINE_NUMBER=$(grep -n "^${UPDATE["id"]}:" "${UPDATE["file"]}" | head -1 | cut -d":" -f1)
    
    # GET OLD ROW
    local OLD_ROW=$(head -$SWITCH_LINE_NUMBER ${UPDATE["file"]}|tail -1)
    echo TEMP: old row = $OLD_ROW
    IFS=':' read -r -a OLD_ROW_ARRAY <<< "$OLD_ROW"
    
    # iterate new VALUES
    local index=0
    local NEW_ROW=""
    # Iterating associative arrays does NOT work in order. To get arround, leverage index
    local ORDER_KEY_ARRAY=("id" "file" "name" "importance" "date" "repeat" "tags" "status")
    for i in "${ORDER_KEY_ARRAY[@]}"
    do
        # date special case
        if [[ $i == "date" ]]; then
            if [[ -z ${UPDATE["date"]} ]]; then
                NEW_ROW+="${OLD_ROW_ARRAY[$index]}:"
            else
                NEW_ROW+="${UPDATE["date"]}:"

                # new date means calc a new status, then save it t UPDATE
                local TODAY=$(date +%Y-%m-%d)
                local TOMORROW=$(date -v+1d "+%Y-%m-%d")
                if [[ ${UPDATE["date"]} < $TODAY ]];then
                    UPDATE["status"]="overdue"
                elif [[ ${UPDATE["date"]} == $TODAY ]]; then
                    UPDATE["status"]="due"
                elif [[ ${UPDATE["date"]} == $TOMORROW ]]; then
                    UPDATE["status"]="due_tomorrow"
                else # greater than tomorrow
                    UPDATE["status"]="ok"
                fi
            fi
        # i = the correct key, in correct order
        elif [[ -z ${UPDATE[$i]} ]]; then
            NEW_ROW+="${OLD_ROW_ARRAY[$index]}:"
        else
            NEW_ROW+="${UPDATE[$i]}:"
        fi
        # iterate index
        index=$((index+1))
    done

    # cut the trailing ':' off
    NEW_ROW=${NEW_ROW::-1}

    TMP=$(mktemp)

    # see if the current line number (NR) is equal to n (our line number).
    # when it does swap in the new line
    # copy output to a temp file
    # copy that temp file to origional file
    awk -v n="$SWITCH_LINE_NUMBER" -v line="$NEW_ROW" 'NR == n { $0 = line } 1' "${UPDATE["file"]}" > "$TMP" && cat "$TMP" > "${UPDATE["file"]}"

    # check exit code of last
    local rc=$?
    if [[ $rc -eq 0 ]]; then
        rm "$TMP"
        echo succesfully edited task ${UPDATE["id"]}
        return 0
    else
        rm "$TMP"
        echo failed to amend task
        return 1
    fi

}