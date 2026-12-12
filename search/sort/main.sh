function sort_search(){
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
    # sort by vars in the 4th col, specifying for numeric comparison, then write the new order to the sorted vertsion of the temp file
    sort -t ':' -k4,4n "$TMP_CONVERTED_IMPORTANCE" > "$TMP_SORTED_CONVERTED_IMPORTANCE"

    # clean instnatly
    rm $TMP_CONVERTED_IMPORTANCE

    # revert temp sorted importance with a regular write + switch
    TMP_TMP=$(mktemp)
    while IFS=':' read -r id file name importance due_date repeat tags status
    do
        # convert back to importance string using the maps then append to temp file
        echo "$id:$file:$name:${REVERT_MAP[$importance]}:$due_date:$repeat:$tags:$status" >> $TMP_TMP
    done < "$TMP_SORTED_CONVERTED_IMPORTANCE"

    # clean instantly
    rm $TMP_SORTED_CONVERTED_IMPORTANCE

    # send the sort to the main (working) temp
    cat $TMP_TMP > $TMP && rm $TMP_TMP
}
