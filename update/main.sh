source ./update/validate.sh

function update(){
    # FORMAT: -l <list_name> -t <item_id>
    if [[ ! $1 == "-l" ]] || [[ ! $3 == "-t" ]]; then
        echo bad input. Make sure you input in format: -l list_name -t item_id
        return 1
    fi

    local FILE_PATH="$DATA_DIR/$2"
    local TODO_TASK_ID="$4"
    # make sure it exists
    if [[ ! -f  $FILE_PATH ]]; then
        echo no file exists at "$FILE_PATH".
        return 1
    fi

    # found the task in the file
    grep -q ^$TODO_TASK_ID: "$FILE_PATH"
    if [[ $? -ne 0 ]]; then
        echo could not find item of id $TODO_TASK_ID in $2
        return 1
    fi
    # say that it is found, ask for input ofthe whole object again
    echo found task $4. Please input your desired overwrite. To see the inputs of a todo item, enter 'type'

    while true
    do
        read -p "please enter your updated todo item: " NEW_OBJECT
        if [[ $NEW_OBJECT == "exit" ]]; then
            echo exiting...
            return 0
        elif [[ $NEW_OBJECT == "type" ]]; then
            echo
            echo === Todo item format ===
            echo "item_name:    string, not null, no spaces (use '-' or '_' as spaces)"
            echo 'importance:   string, literal["high", "medium", "low"]'
            echo 'due_date:     string ("YYYY-MM-DD")'
            echo 'repeat:       string, literal["never", "daily", "weekly", "monthly"]'
            echo tags:          string, seperated by ','
            echo
            echo input your changes in the following format and order:
            echo item_name:importance:due_date:repeat:tags
            echo
            echo for example: task_1:low:2026-12-25:never:christmas, holiday, gifts, family
            echo
        else
            # convert to an array, splitting on colon
            IFS=':' read -r -a FIELDS <<< "$NEW_OBJECT"

            # check if all fields add up to 5
            if (( ${#FIELDS[@]} != 5 )); then
                echo "need exactly 5 fields separated by ':'. Enter 'type' to see the format"
                continue
            fi
            
            # validate each item in array
            for i in {1..5}; do
                # pass each field to the validator deligator
                if ! validate_delegator "${FIELDS[$((i-1))]}" "$i"; then
                    echo "please ensure that format and order is followed. Enter 'type' to see the format again or 'exit' to quit"
                    # if bad, exit before write
                    continue 2
                fi
            done

            # we know the old task exists, we know its id. Therefore,
            local NEW_LINE=$TODO_TASK_ID:$NEW_OBJECT

            # line number to switch
            local N=$(grep -n "^$TODO_TASK_ID:" "$FILE_PATH" | head -1 | cut -d":" -f1)

            # make a temp file, use awk, and swap
            # you cant change directly as doing awk "..." x.txt > x.txt empties the first file before the move starts.
            # awk would then read the empty file and it would not work
            TMP=$(mktemp)
            # see if the current line number (NR) is equal to n (our line number).
            # when it does swap in the new line
            # copy output to a temp file
            # copy that temp file to origional file
            awk -v n="$N" -v line="$NEW_LINE" 'NR == n { $0 = line } 1' "$FILE_PATH" > "$TMP" \
            && mv "$TMP" "$FILE_PATH"
            local rc=$? # exit code of last

            if [[ $rc -eq 0 ]]; then
                echo succesfully edited task $TODO_TASK_ID
                #exit
                return 0
            else
                rm -f "$TMP"
                echo failed to amend task. Type 'exit' to quit the amendement process
                echo reseting...
            fi
        fi
    done
}