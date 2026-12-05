function search_todo() {
    local list_file="$1"                                                     # Asking for file (if we are doing separate lists?)
    local keyword="$2"                                                       # Asking for the keyword for the search

    if [ ! -f "$list_file" ]; then
        echo "Error: List does not exist."                                   # Does the file exist?
        return 1
    fi

                                                                             
    if [ -z "$keyword" ]; then
        read -r -p "enter a keyword search: " keyword                        #if statment to enter a keyword search, if one is already provded skip statement (i think)
    fi

    if [ -z "$keyword" ]; then
        echo "error: enter a new search"
        return 1
    fi

    local found=0                                                            #varaible to know wether shearch has been succesfull or not 0/1

    while IFS=':' read -r id name importance due_date repeat tags            # reading the file with parameter -r ifs ":"
    do
        if [[ "${name,,}" == *"${keyword,,}"* ]] ||                          # is the keyword searched in the name or tags #allows for some different, partial matches(can be anywhere within name or tags using *) and capitilization 
           [[ "${tags,,}" == *"${keyword,,}"* ]]; then

            echo "[$id] $name | $importance | $due_date | $repeat | $tags"   # prints all relevent searches 

            found=1                                                          # search successful 
        fi

    done < "$list_file"                                                      #statement end 
}