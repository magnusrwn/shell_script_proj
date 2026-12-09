function delete(){
    # assume shape passed in:
    # -l  <file_name> -t <task_id>
    
    local FILE_PATH="$DATA_DIR/$2"
    if [[ -f "$FILE_PATH" && $1 == "-l" ]]; then
        if [[ $# == 4 && $3 == "-t" ]]; then
            local TODO_TASK_ID=$4
            if grep -q ^$TODO_TASK_ID $FILE_PATH; then
                grep -v ^$TODO_TASK_ID $FILE_PATH > $DATA_DIR/temp.txt
                mv $DATA_DIR/temp.txt $FILE_PATH
                echo successfully removed task $TODO_TASK_ID from $2
            else
                echo could not locate task $TODO_TASK_ID in $2
                echo please make sure you are slection by id. This is to ensure accuracy
            fi
        
        elif [[ $# == 2 ]]; then
            rm "$FILE_PATH"
            if [[ $? -eq 0 ]]; then
                echo deleted $2.
            else
                echo failed to delete $FILE_PATH
            fi
        else
            echo please ipnut a valid command. Run '--help' to see a list of valid commands
        fi
    else
        echo no file exists at "$FILE_PATH"
    fi
}