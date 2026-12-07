source ./delete/main.sh

function sync_recurring(){
    # read all lists
    for f in $DATA_DIR/*; do
        
        # read all todos in all lists
        # assume all meet data format ctiteria
        while IFS=':' read -r id name importance due_date repeat tags; do
            # date format: 'YYYY-MM-DD' thus automatically comparabe as in IDO format
            local today=$(date '+%Y-%m-%d')
            if $due_date < $today; then
                # check if recurring
                # TODO: check syntax ('-ne')
                # TODO: cehck if 'none' needs to be quotes
                if [[ $repeat != none ]]; then
                    if [[ $repeat == "daily" ]]; then
                        # delete it from the file
                        delete -l $f -t $id
                        
                        # CREATE a new one for todays date

                    else
                        local new_date=$due_date
                        while $new_date < $today; do
                            # case for the rows update type (add new_date depending on which)
                            case $repeat in
                                weekly)
                                    $new_date # + a week
                                ;;
                                
                                monthly)
                                    $new_date # + a month
                                ;;
                                *)
                                    echo safety: bad data row, deleting...
                                    delete -l $f -t $id
                                    return 0
                                ;;
                            esac
                        done
                        # assume new date var good and in line with repeat
                        # CREATE a new one for 'new_date' with same vars
                    fi
                else
                # delete the old task
                    delete -l $f -t $id
                fi
            fi
        done
    done
    retrun 0
}