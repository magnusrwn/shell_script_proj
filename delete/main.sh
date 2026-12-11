function delete_func(){
    # file known to exist if here
    # task known to exist if here
    TMP=$(mktemp)
    # if the command is passed with both id and address, then find the item
    if [[ ${DELETE["id"]} ]] && [[ ${DELETE["file"]} ]]; then
        grep -v ^${DELETE["id"]} ${DELETE["file"]} > $TMP
        cat $TMP > ${DELETE["file"]}
        echo successfully removed task ${DELETE["id"]} from ${DELETE["file"]}
        return 0
    
    # else if the command is just a file, then delete the whole file
    elif [[ -z ${DELETE["id"]} ]] && [[ ${DELETE["file"]} ]]; then
        rm ${DELETE["file"]}
        echo removed list ${DELETE["file"]}
        return 0
    
    else
        echo please input a task with a file, or a file
        echo $raise_input_error
        return 1
    fi
}