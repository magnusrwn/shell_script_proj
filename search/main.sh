function search() {
    # mock command(s):
    # -l <file_name> -all
    # -l <file_name> -tag[or others] <keyword>
    # -l <file_name> -tag[or others] <keyword> -sort priority -reverse
    
    # -l <file_name> -tag[or others] <keyword> -filter priority -reverse
        # note that for filtering, each will need unique validation (e.g. -filter high-priority

    # verification of >= 3 arguments
    if [ "$#" -lt 3 ]; then
        echo "Error: 3 arguments required"
        return 1
    fi

    # validating -l as first argument
    if [ "$1" != "-l" ]; then
        echo "Error: Expected -l followed by a list file."
        return 1
    fi

    # variables, simillair to version 1
    local list_file="$DATA_DIR/$2"
    local search_field="$3"


    # if the file doesnt exist, return error
    if [ ! -f "$list_file" ]; then
        echo "Error: List does not exist."
        return 1
    fi

    # checking if the file is empty
    if [ ! -s "$list_file" ]; then
        echo "No todos found in this list"
        return 1
    fi


    # handling all logic for -all
    if [[ "$search_field" == "-all" ]]; then

        # verifying for all 3 arguments
        if [ "$#" -ne 3 ]; then
            echo "Error: enter 3 arguments"
            return 1
        fi

        while IFS=':' read -r id name importance due_date repeat tags
        do
            echo "[$id] $name | $importance | $due_date | $repeat | $tags"

        done < "$list_file"

        return 0
    fi


    # if not -all, ask for 4 arguments
    if [ "$#" -ne 4 ]; then
        echo "Error: enter 4 arguments."
        return 1
    fi

    local keyword="$4"

    # case statment, validation for variables containing relevent flags
    case "$search_field" in
        -id|-name|-tag)
            ;;
        *)
            echo "Error: Invalid search field."
            echo "Use -id, -name, -tag or -all."
            return 1
            ;;
    esac


    # has a search been provided if not, error
    if [ -z "$keyword" ]; then
        echo "Error: Enter a search value."
        return 1
    fi


    # local variables to tell us if there is something found and its a match
    local found=0
    local match=0
    
    # while loop to read file, splitting at ":", avoid backslash
    while IFS=':' read -r id name importance due_date repeat tags
    do
        match=0
        
        # normalise seach field to lowercase
        keyword_lower=$(echo $keyword | tr '[:upper:]' '[:lower:]')


        # searching for each field, returning a match
        case "$search_field" in
            -id)
                if [[ "$id" == "$keyword_lower" ]]; then
                    match=1
                fi
                ;;

            -name)
                if [[ "$name" == "$keyword_lower" ]]; then
                    match=1
                fi
                ;;

            -tag)
                if [[ "$tags" == *"$keyword_lower"* ]]; then
                    match=1
                fi
                ;;

        esac

        # checking match and print the to do, returning as found
        if [ "$match" -eq 1 ]; then
            echo "[$id] $name | $importance | $due_date | $repeat | $tags"

            found=1
        fi

    done < "$list_file"

    # statment for if nothing has been found
    if [ "$found" -eq 0 ]; then
        echo "No matches for '$keyword' using $search_field"
        echo "Check input is valid"
        return 1
    fi

    return 0
}