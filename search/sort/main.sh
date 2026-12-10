function sort_search(){
    if [[ ${SEARCH["order_by"]} == "importance" ]]; then
        declare -A CONVERT_MAP=( ["low"]=1 ["medium"]=2 ["high"]=3 )
        declare -A REVERT_MAP=( [1]="low" [2]="medium" [3]="high" )

        # convert the importance to numbers so they become sortable
        TMP_CONVERTED_IMPORTANCE=$(mktemp)
        while IFS=':' read -r id file name importance due_date repeat tags status
        do
            echo "$id:$file:$name:${CONVERT_MAP[$importance]}:$due_date:$repeat:$tags:$status" >> $TMP_CONVERTED_IMPORTANCE
        done < "$TMP"

        # temp for sorted number conversion
        TMP_SORTED_CONVERTED_IMPORTANCE=$(mktemp)
        sort -t ':' -k4 "$TMP_CONVERTED_IMPORTANCE" > "$TMP_SORTED_CONVERTED_IMPORTANCE"

        # clean instnatly
        rm $TMP_CONVERTED_IMPORTANCE

        # revert temp sorted importance with a regular write + switch
        TMP_TMP=$(mktemp)
        while IFS=':' read -r id file name importance due_date repeat tags status
        do
            echo "$id:$file:$name:${REVERT_MAP[$importance]}:$due_date:$repeat:$tags:$status" >> $TMP_TMP
        done < "$TMP_SORTED_CONVERTED_IMPORTANCE"

        # clean instantly
        rm $TMP_SORTED_CONVERTED_IMPORTANCE

        # make main (working) temp
        cat $TMP_TMP > $TMP && rm $TMP_TMP
    elif [[ ${SEARCH["order_by"]} == "due_date" ]]; then
        # sort via date... (earliest soonest)
        
        # quickly make:YYYY-MM-DD: go to -:YYYY-MM-DD-: and then back to regular
        # and sorts ascending
        # TODO: ensure thsi writes to TMP ok
        sed 's/:/-:/' $TMP | sort -t'-' -k4,4 -k5,5 -k6,6 | sed 's/-:/:/'
    fi
}