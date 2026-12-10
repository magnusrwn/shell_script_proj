source ./search/sort/main.sh
source ./search/order/main.sh
source ./search/filter/main.sh

function search_func() {
    # make a temp file to store all the search output
    TMP=$(mktemp)

    # archinve path
    # if [[  ]]

    # handling all logic for all todos from all files
    if [[ ${SEARCH["file"]} == "$DATA_DIR/" ]]; then
        # efficiently checking if dir is empty
        if ! compgen -G $DATA_DIR/ >/dev/null; then
            echo "no todo lists found!"
            return 1
        fi

        # read the files and put output to temp
        for f in $(ls $DATA_DIR/*.txt) ;
        do
            while IFS=':' read -r id name importance due_date repeat tags
            do
                echo "$id:$f:$name:$importance:$due_date:$repeat:$tags:$status" >> $TMP
            done < "$f"
        done
    fi

    # handling all logic for all todos from one file
    # we know the file already exists if assigned
    if [[ ${SEARCH["file"]} != "$DATA_DIR/" ]]; then
        while IFS=':' read -r id name importance due_date repeat tags
        do
            echo "$id:$f:$name:$importance:$due_date:$repeat:$tags:$status" >> $TMP
        done < "${SEARCH['file']}"
    fi

    # filter vars in the temp file
    filter_search

    # handle sorting of vars
    sort_search

    # handle the order
    order_search

    # statment for if nothing has been found
    if [[ ! -s "$TMP" ]]; then
        echo "No matches found"
        raise_input_error
    fi
    
    # while loop to read file, splitting at ":", avoid backslash
    while IFS=':' read -r id file name importance due_date repeat tags status
    do
        echo "[$id] $f | $name | $importance | $due_date | $repeat | $tags | $status"
    done < "$TMP"

    # clean the temp file
    rm $TMP
    return 0
}