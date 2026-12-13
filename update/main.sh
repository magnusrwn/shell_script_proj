function update(){
    # get line number to switch (we know it exists in this file from previous validation)
    local SWITCH_LINE_NUMBER=$(grep -n "^${UPDATE["id"]}:" "${UPDATE["file"]}" | head -1 | cut -d":" -f1)
    
    # GET OLD ROW
    local OLD_ROW=$(head -$SWITCH_LINE_NUMBER ${UPDATE["file"]}|tail -1)
    IFS=':' read -r -a OLD_ROW_ARRAY <<< "$OLD_ROW"
    
    # iterate new VALUES
    local index=0
    local NEW_ROW=""
    # Iterating associative arrays does NOT work/go in order. To get arround, leverage index (defined above) combined with an array of keys
    local ORDER_KEY_ARRAY=("id" "file" "name" "importance" "date" "repeat" "tags" "status")
    for i in "${ORDER_KEY_ARRAY[@]}"
    do
        # date special case as status will need re-calcing
        if [[ $i == "date" ]]; then
            # check if date has been passed for update (if not then add the old date)
            if [[ -z ${UPDATE["date"]} ]]; then
                NEW_ROW+="${OLD_ROW_ARRAY[$index]}:"
            else
                NEW_ROW+="${UPDATE["date"]}:"

                # get status
                local DATE_STATUS=$(calc_status ${UPDATE["date"]})
                UPDATE["status"]=$DATE_STATUS
            fi
        # i = the correct key, in correct order
        # check the fields passed for update.
        elif [[ -z ${UPDATE[$i]} ]]; then
            # If they have not been passed, write the old var...
            NEW_ROW+="${OLD_ROW_ARRAY[$index]}:"
        else
            # ...if they exist then change them
            NEW_ROW+="${UPDATE[$i]}:"
        fi
        # iterate index
        index=$((index+1))
    done

    # cut the trailing ':' off
    NEW_ROW=${NEW_ROW::-1}

    TMP=$(mktemp)

    # see if the current line number (NR, which is awk's iteration (subshell)) is equal to n (our line number).
    # -v marks the passed in vars. The line number to match and the new row are passed as n and line
    # 'NR == n { $0 = line } 1' is the actual subshell proram. NR is the built in line reader, and so when the line is equal to the intended line we assign the var $0 (the line) the value of the new line. "${UPDATE["file"]}" is being read from.
    # the 1 is a condition makes the output of the program (above) write to the temporary file each time, alays (as here 1 evaluated as true, always)
    # copy that temp file to origional file
    awk -v n="$SWITCH_LINE_NUMBER" -v line="$NEW_ROW" 'NR == n { $0 = line } 1' "${UPDATE["file"]}" > "$TMP" && cat "$TMP" > "${UPDATE["file"]}"

    # check exit code of last
    local rc=$?
    if [[ $rc -eq 0 ]]; then
        # clean always
        rm "$TMP"
        echo "updated task ${UPDATE["id"]}."
        return 0
    else
        # clean always
        rm "$TMP"
        echo "error. Failed to update task ${UPDATE["id"]}."
        return 1
    fi

}