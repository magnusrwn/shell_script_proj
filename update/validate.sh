function validate_date(){
    # length always 10
    if [ 
        [ ${#1} -ne 10 ] ||
        [ ${1:8} -gt 31 ] ||
        [ ${1:5:2} -gt 12 ] ||
    ]; then
        exit 1
    else
        exit 0
    fi
    
}

function validate_name(){
    # condition then raise
    if [[ "${#1}" -gt 20]]; then
        exit 1
    else
        exit 0
    fi
}

function validate_priority(){
    local ALLOWED_PRIORITIES="highmediumlow"
    if [[ "$1" != *"$ALLOWED_PRIORITIES"* ]]; then
        exit 1
    else
        exit 0
    fi
}

function validate_repeat(){
    local ALLOWED_REPEATS="neverdailyweeklymonthly"
    if [[ "$1" != *"$ALLOWED_REPEATS"* ]]; then
        exit 1
    else
        exit 0
    fi
}

function validate_tags(){
    local MAX_TAGS=5

    if [[ grep -o ":" <<< "$1" | wc -l  -gt 5 ]]; then
        echo xyz
    fi
}

function validate_delegator(){
    case $2 in
        1)
            validate_name "${1}"
        ;;

        2)
            validate_priority "${1}"
        ;;

        3)
            validate_date "${1}"
        ;;

        4)
            validate_repeat "${1}"
        ;;
        5)
            validate_tags "${1}"
        ;;
        *)
            echo safety. Iteratoin ended for update of an item
        ;;
    esac
}