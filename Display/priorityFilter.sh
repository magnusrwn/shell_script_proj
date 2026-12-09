## filter by priority

echo "Which level of priority would you like to search for? "
while true; do
    read priority
    priority="${priority,,}" # ignores case sensitivity
    if [[ "$priority" = *"low"* ]] #must be high, medium, or low
        then 
        echo "You would like to search for low priority tasks"
        break
    elif [[ "$priority" = *"medium"* ]]
        then 
        echo "You would like to search for medium priority tasks"
        break
    elif [[ "$priority" = *"high"* ]]
        then 
        echo "You would like to search for high priority tasks"
        break
    else 
        echo "Please enter a valid priority (low, medium, or high)"
    fi
done

while IFS= read -r line; do ## reads from the file

IFS= ':' read -r -a FIELDS <<< "$line" ## splits and individual line into an array

    if [[ "${FIELDS[2]}" == "$priority" ]]; then ## accesses the priority field
    printf '%s\n' "$line"
    fi
done < tasks.txt
