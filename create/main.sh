function create() {
    # TODO:
    # check create list code
    # create new todo tasks
        # check length of args passed to channel logic


   # FORMATS:
   # -l <list_name> -t <update-code>
   # -l <list_name>

    # validate input
    if [[ $1 != "-l" ]] || [[ $# -lt 2 ]] || [[ $# -gt 3 ]] || [[ $2 != *".txt" ]]; then
        echo "bad input. Please follow either of the following"
        echo "to create a task: -l <list_name> -t"
        echo "to create a new list: -l <list_name>"
        echo
        echo note that you new list is a file, and should end in '.txt'
        echo
        return 1
    fi

    # we know file path has been given, we know
    local FILE_PATH="$DATA_DIR/$2"

    # Auto-create file if it doesn't exist
    if [[ ! -f "$FILE_PATH" ]]; then
        touch "$FILE_PATH"
    fi

    if [[ $3 == "-t" ]]; then
        while true
        do
            echo "Enter 'type' to see the task format or 'exit' to quit."
            read -p "Enter a task to complete: " NEW_OBJECT
            if [[ "$NEW_OBJECT" == "exit" ]]; then
                echo "exiting..."
                return 0
            elif [[ "$NEW_OBJECT" == "type" ]]; then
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
                echo "for example: finish_assignment:high:2026-12-13:never:uni, work"
                echo
            else
                # Split input into fields
                IFS=':' read -r -a FIELDS <<< "$NEW_OBJECT"

                # check if all fields add up to 5
                if (( ${#FIELDS[@]} != 5 )); then
                    echo "need exactly 5 fields separated by ':'. Enter 'type' to see the format"
                    continue
                fi

                # Validate all fields
                for i in {1..5}
                do
                    if ! validate_delegator "${FIELDS[$((i-1))]}" "$i"; then
                        echo "please ensure that format and order is followed. Enter 'type' to see the format again or 'exit' to quit"                    continue 2
                    fi
                done

                # Generate next ID
                local NEW_ID
                if [[ ! -s "$FILE_PATH" ]]; then
                    NEW_ID=1
                else
                    NEW_ID=$(tail -n 1 "$FILE_PATH" | cut -d':' -f1)
                    NEW_ID=$((NEW_ID + 1))
                fi

                # Write new task to file
                echo "$NEW_ID:$NEW_OBJECT" >> "$FILE_PATH"
                if [[ $? -eq 0 ]]; then
                    echo "Added task $NEW_ID"
                    return 0
                else
                    echo "Failed to add task."
                fi
            fi
        done
    fi
}