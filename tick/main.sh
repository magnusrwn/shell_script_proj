function tick_func(){
    # read 'DELETE'
    # inputs are both valid

    # run search for the item to get the var of the row: quietly
    # populate search with file and id
    SEARCH["file"]=${DELETE["file"]}
    SEARCH["id"]=${DELETE["id"]}
    ROW=$(search_func "tick_format") # in propepr format
    
    # remove the status from the row
    # get the row -> reverse it -> keep everything from col 2 onwawrds (cutting col 1) -> re-reverse the row
    CHOPPED_ROW=$(echo $ROW | rev | cut -d ':' -f 2- | rev)
    # update the status to be complete now that the task is ticked
    ARCHIVE_ROW="$CHOPPED_ROW:complete"
    

    # append it to other file, changing status to complete
    # ensure archive exists
    if [[ ! -f "$ARCHIVE_PATH" ]]; then
        mkdir -p ~/Desktop/shell-data/archive/
        touch $ARCHIVE_PATH
    fi
    echo $ARCHIVE_ROW >> $ARCHIVE_PATH

    # run delete to remove the row:quietly
    # DELETE is already populated
    delete_func &>/dev/null

    echo ticked task: "${DELETE['id']}"
}