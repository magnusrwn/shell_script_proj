
function search_todo() {


    if [[ "$3" == "-all" ]]; then                                     #verifying for all 3 arguments
        if [ "$#" -ne 3 ]; then
            echo "Error: enter 3 arguments"
            return 1
        fi
    else
        if [ "$#" -ne 4 ]; then                                       #if not, ask for 4 arguments (wasnt fully sure on this? i think this is what you specified?)
            echo "Error: enter 4 arguments."
            return 1
        fi
    fi


    if [ "$1" != "-l" ]; then                                         # validating -l as first argument 
        echo "Error: Expected -l followed by a list file."
        return 1
    fi

    local list_file="$2"                                              # variables, simillair to version 1
    local search_field="$3"   
    local keyword="$4"         


    case "$search_field" in                                           # case statment, validation for variables containing relevent flags
        -id|-name|-tag|-all
            ;;
        *
            echo "Error: Invalid search field."
            echo "Use -id, -name, -tag or -all."
            return 1
            ;;
    esac


    if [ ! -f "$list_file" ]; then                                    # if the file doesnt exist, return error 
        echo "Error: List does not exist."
        return 1
    fi


    if [[ "$search_field" != "-all" && -z "$keyword" ]]; then         # has a search been provided if not, error 
        echo "Error: Enter a search value."
        return 1
    fi

    local found=0                                                     # local variables to tell us if there is something found and its a match 
    local match=0             


    while IFS=':' read -r id name importance due_date repeat tags     # while loop to read file, splitting at ":", avoid backslash
    do
        match=0


        case "$search_field" in                                       # searching for each field, returning a match (not 100% on the logic and/or syntax here, double check) --------------------------------------------

            -id)
                if [[ "$id" == "$keyword" ]]; then
                    match=1
                fi
                ;;

            -name)
                if [[ "${name,,}" == *"${keyword,,}"* ]]; then
                    match=1
                fi
                ;;

            -tag)
                if [[ "${tags,,}" == *"${keyword,,}"* ]]; then
                    match=1
                fi
                ;;

            -all)
                match=1
                ;;

        esac


        if [ "$match" -eq 1 ]; then                                                     # checking match and print the to do, returning as found 
            echo "[$id] $name | $importance | $due_date | $repeat | $tags"

            found=1            
        fi

    done < "$list_file"


    if [ "$found" -eq 0 ]; then                                                         # statment for if nothing has been found 
        if [[ "$search_field" == "-all" ]]; then
            echo "No todos found in this list"
        else
            echo "No matches for '$keyword' using $search_field"
            echo "Check input is valid"
        fi
        return 1
    fi

    return 0
}
