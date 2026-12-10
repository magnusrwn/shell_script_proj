function create() {
    # Auto-create file if it doesn't exist
    if [[ ! -f ${CREATE["file"]} ]]; then
        touch ${CREATE["file"]}
    fi

    # ensure task name is handed before further
    if [[ ${CREATE["name"]} == "" ]]; then
        raise_input_error
        echo new file created
        echo ensure you have passed a name to your new task
        return 1
    fi
    # Generate next ID
    local NEW_ID
    if [[ ! -s ${CREATE["file"]} ]]; then
        NEW_ID=1
    else
        NEW_ID=$(tail -n 1 ${CREATE["file"]} | cut -d':' -f1)
        NEW_ID=$((NEW_ID + 1))
    fi

    # make status
    local TODAY=$(date +%Y-%m-%d)
    local TOMORROW=$(date -v+1d "+%Y-%m-%d")
    if [[ ${CREATE["date"]} < $TODAY ]];then
        CREATE["status"]="overdue"
    elif [[ ${CREATE["date"]} == $TODAY ]]; then
        CREATE["status"]="due"
    elif [[ ${CREATE["date"]} == $TOMORROW ]]; then
        CREATE["status"]="due_tomorrow"
    else # greater than tomorrow
        CREATE["status"]="ok"
    fi

    # create new object
    local NEW_OBJECT="$NEW_ID:${CREATE["file"]}:${CREATE["name"]}:${CREATE["importance"]}:${CREATE["date"]}:${CREATE["repeat"]}:${CREATE["tags"]}:${CREATE["status"]}"

    # Write new task to file
    echo $NEW_OBJECT >> ${CREATE["file"]}
    if [[ $? -eq 0 ]]; then
        echo added task
        echo
        echo details:
        echo created in ${CREATE["file"]}
        echo
        return 0
    else
        raise_input_error
        echo "Failed to add task."
        return 1
    fi
}