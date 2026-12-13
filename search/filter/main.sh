function filter_search() {
    # task status
    if [[ -n ${SEARCH["status"]} ]]; then
        # make a disposable temp that only concerns the filtering, replacing the old temp file
        TMP_TMP=$(mktemp)

        # search lines and remove those which are not matching this status
        while IFS=':' read -r id file name importance due_date repeat tags status
        do
            # write to temporary file when the read tasks 'status' hits filter criteria
            if [[ "$status" == ${SEARCH['status']} ]]; then
                echo "$id:$file:$name:$importance:$due_date:$repeat:$tags:$status" >> $TMP_TMP
            fi
        done < "$TMP"
 
        cat $TMP_TMP > $TMP && rm $TMP_TMP
    fi

    # tag
    if [[ -n ${SEARCH["tags"]} ]]; then
        # make a disposable temp to replace the old temp
        TMP_TMP=$(mktemp)

        # search lines and remove those which do not have the tag
        while IFS=':' read -r id file name importance due_date repeat tags status
        do
            if [[ $tags == *${SEARCH["tags"]}* ]]; then
                echo "$id:$file:$name:$importance:$due_date:$repeat:$tags:$status" >> $TMP_TMP
            fi
        done < "$TMP"
        # move the filtered data to the origional temp, and clean up behind
        cat $TMP_TMP > $TMP && rm $TMP_TMP
    fi

    # name
    if [[ -n ${SEARCH["name"]} ]]; then
        # make a disposable temp to replace the old temp
        TMP_TMP=$(mktemp)

        # search lines and remove those which do not have the tag
        while IFS=':' read -r id file name importance due_date repeat tags status
        do
            if [[ $name == ${SEARCH["name"]} ]]; then
                echo "$id:$file:$name:$importance:$due_date:$repeat:$tags:$status" >> $TMP_TMP
            fi
        done < "$TMP"
        # move the filtered data to the origional temp, and clean up behind
        cat $TMP_TMP > $TMP && rm $TMP_TMP
    fi

    # id
    if [[ -n ${SEARCH["id"]} ]]; then
        # make a disposable temp to replace the old temp
        TMP_TMP=$(mktemp)
        # search lines and remove those which do not have the tag
        while IFS=':' read -r id file name importance due_date repeat tags status
        do
            # when hit, write to the temp
            if [[ $id == ${SEARCH["id"]} ]]; then
                echo "$id:$file:$name:$importance:$due_date:$repeat:$tags:$status" >> $TMP_TMP
            fi
        done < "$TMP"
        # move the filtered data to the origional temp, and clean up behind
        cat $TMP_TMP > $TMP && rm $TMP_TMP
    fi

    # importance
    if [[ -n ${SEARCH["importance"]} ]]; then
        # make a disposable temp to replace the old temp
        TMP_TMP=$(mktemp)
        # search lines and remove those which do not match the importance
        while IFS=':' read -r id file name importance due_date repeat tags status
        do
            if [[ $importance == "${SEARCH["importance"]}" ]]; then
                echo "$id:$file:$name:$importance:$due_date:$repeat:$tags:$status" >> $TMP_TMP
            fi
        done < "$TMP"
        # move the filtered data to the origional temp, and clean up behind
        cat $TMP_TMP > $TMP && rm $TMP_TMP
    fi
}