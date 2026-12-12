function create_func() {
    # Auto-create file if it doesn't exist
    if [[ ! -f ${CREATE["file"]} ]]; then
        touch ${CREATE["file"]}
    fi

    # ensure task name is handed before further
    if [[ ${CREATE["name"]} == "" ]]; then
        echo "error. New tasks need a name. Use --name <name>."
        echo "(the list '$(basename "${CREATE["file"]}")' has been created but remains empty.)"
        raise_input_error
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

    # get make status
    local DATE_STATUS=$(calc_status ${CREATE["date"]})
    CREATE["status"]=$DATE_STATUS

    # create new object
    local NEW_OBJECT="$NEW_ID:${CREATE["file"]}:${CREATE["name"]}:${CREATE["importance"]}:${CREATE["date"]}:${CREATE["repeat"]}:${CREATE["tags"]}:${CREATE["status"]}"

    # Write new task to file
    echo $NEW_OBJECT >> ${CREATE["file"]}
    if [[ $? -eq 0 ]]; then
        # 'basename gets the file name from the path'
        echo "added '${CREATE["name"]}' to $(basename "${CREATE["file"]}")."
        return 0
    else
        echo "error. failed to add task."
        return 1
    fi
}