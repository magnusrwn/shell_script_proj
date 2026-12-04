function update(){
    # FORMAT: -l <list_name> -t <item_id>

    local FILE_PATH="$DATA_DIR/$2"
    local TODO_TASK_ID="$4"
    # make sure it exists
    if [[ ! -f  $FILE_PATH ]]; then
        echo no file exists at "$FILE_PATH". Exit code $?
    fi

    # found the task in the file
    grep -q $TODO_TASK_ID $FILE_PATH
    if [[ ! $? -eq 0 ]]; then
        echo could not find item of id $TODO_TASK_ID in $2
    fi
    # say that it is found, ask for input ofthe whole object again
    echo found task $4. Please input your desired overwrite. To see the inputs of a todo item, enter "type"

    local LOOP=1
    while [ $LOOP == 1 ]
    do
        read -p "pleae enter your updated todo item: " NEW_OBJECT
        if [[ $NEW_OBJECT == "exit" ]]; then
            echo exiting...
            LOOP=0
        elif [[ $NEW_OBJECT == "type" ]]; then
            echo \n
            echo === Todo item format ===
            echo item_name: string, not null
            echo 'importance: string, literal["high", "medium", "low"]'
            echo 'due_date: string ("YYYY-MM-DD")'
            echo repeat: string, literal["never", "daily", "weekly", "monthly"]
            echo tags: string, seperated by ','
            echo \n
            echo input your changes in the following format and order:
            echo item_name:importance:due_data:repeat:tags
            echo \n
            echo for example: task_1:low:2026-12-25:never:christmas, holiday, gifts, family
            echo \n
            echo \n
        else
            for i in {1..5}; do
                validate_delegator "$(cut -d':' -f$i <<< {$NEW_OBJECT})" $i
                if [[ $? -ne 0 ]]; then
                    echo please ensure that format and order is followed. Enter 'type' to see the format again
            done

            # assume good, write
            # if you can find the line of the task, then fin, give, and replace with the now-validated 'NEW_OBJECT'
            N=$(grep -n "^$TODO_TASK_ID:" "$FILE_PATH" | cut -d":" -f1)
            if [ -n "$N" ]; then
            # TODO... get old obkect entirely then slice and put rows together
                sed -i "${N}s/.*/${NEW_OBJECT}/" "$FILE_PATH"
            fi

            if [[ $? -eq 0 ]]; then
                echo succesfully edited task $TODO_TASK_ID
                #exit
                LOOP=0
            else
                echo failed to amend task. Type 'exit' to quite the amendement process
                echo reseting...
            fi
        fi
    done
}