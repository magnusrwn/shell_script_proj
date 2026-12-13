function delete_func(){
    # file known to exist if here
    # task known to exist if here
    TMP=$(mktemp)
    # if the command is passed with both id and address, then find the item
    if [[ ${DELETE["id"]} ]] && [[ ${DELETE["file"]} ]]; then
        # '|| true': grep exits 1 when no lines are left (if file has one item), which set -e would treat as a crash
        grep -v "^${DELETE["id"]}:" ${DELETE["file"]} > $TMP || true
        cat $TMP > ${DELETE["file"]}
        echo "removed task ${DELETE["id"]} from $(basename "${DELETE["file"]}")."
        return 0
    
    # else if the command is just a file, then delete the whole file
    elif [[ -z ${DELETE["id"]} ]] && [[ ${DELETE["file"]} ]]; then
        rm ${DELETE["file"]}
        echo "deleted $(basename "${DELETE["file"]}")."
        return 0

    else
        echo "error. To delete a list pass --list. To delete a task pass --list and --id."
        raise_input_error
        return 1
    fi
}