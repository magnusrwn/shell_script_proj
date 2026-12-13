# import the order/filter/sort functions
source ./search/sort/main.sh
source ./search/order/main.sh
source ./search/filter/main.sh

function search_func() {
    # make a temp file to store all the search output
    TMP=$(mktemp)

    # if the passed is not .txt, then assume all files are to be searched
    if [[ ${SEARCH["file"]} != *".txt" ]]; then
        # we already know the data dir exists, so no need to verify that (todo.sh:27-29)
        # read the files and put output to temp
        # keep cmd silent
        for f in $(ls $DATA_DIR/*.txt 2>/dev/null) ;
        do
            while IFS=':' read -r id file name importance due_date repeat tags status
            do
                echo "$id:$file:$name:$importance:$due_date:$repeat:$tags:$status" >> $TMP
            done < "$f"
        done
    fi

    # handling all logic for all todos from one file
    # we know the file already exists if assigned
    if [[ ${SEARCH["file"]} == *".txt" ]]; then
        while IFS=':' read -r id file name importance due_date repeat tags status
        do
            echo "$id:$file:$name:$importance:$due_date:$repeat:$tags:$status" >> $TMP
        done < "${SEARCH['file']}"
    fi

    # filter vars in the temp file
    filter_search

    # handle sorting and order (only when --order_by is passed)
    if [[ ${SEARCH["order_by"]} == "importance" ]]; then
        sort_search
        order_search
    fi

    # statment for if nothing has been found
    if [[ ! -s "$TMP" ]]; then
        echo "no matching tasks found."
        return 1
    fi
    
    # while loop to read file, splitting at ":", avoid backslash
    while IFS=':' read -r id file name importance date repeat tags status
    do
        # since --tick borrows some logic, make sure that when writing files to the archive (this is what happens when a task it ticked)
        # it remains in data format, and not the printed format (which is seen ln:59)
        if [[ $1 == "tick_format" ]];then
            echo "$id:$file:$name:$importance:$date:$repeat:$tags:$status"
        else
            echo "[$id] | $name | $importance | $date | $repeat | [$tags] | $status"
        fi
    done < "$TMP"

    # clean the temp file
    rm $TMP
    return 0
}
