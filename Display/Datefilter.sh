## This script filters tasks by due date (this week, today, due in next 7 days)

##Filter by tasks due this week (command = date +%Y-%m-%d) in terminal to get current date (+ makes it an argument)
## To get todays date + 7 days (i.e. this week) use = date -d "+1 week" +%Y-%m-%d
## To get this week use = date -d "monday this week +6 days" +%Y-%m-%d 

TODAY=$(date +%Y-%m-%d)
week_start=$(date -d "monday this week" +%Y-%m-%d)
week_end=$(date -d "monday this week +6 days" +%Y-%m-%d)
TODAY_PLUS7=$(date -d "+1 week" +%Y-%m-%d)

tasksdue_this_week () {

echo "Tasks due this week"

while IFS= read -r line; do ## reads from the file

IFS= ':' read -r -a FIELDS <<< "$line" ## splits each individual line into an array

    if [[ "${FIELDS[3]}" >= "$week_start" && "${FIELDS[3]}" <= $week_end ]]; then ## accesses the due date field
    printf '%s\n' "$line"
    fi
done < tasks.txt

}

tasksdue_today () {

echo "Tasks due today"

while IFS= read -r line; do ## reads from the file

IFS=':' read -r -a FIELDS <<< "$line" ## splits each individual line into an array

    if [[ "${FIELDS[3]}" == "$TODAY" ]]; then ## accesses the due date field
    printf '%s\n' "$line"
    fi
done < tasks.txt

}

tasksdue_next7_days () {

echo "Tasks due in the next 7 days"

while IFS= read -r line; do ## reads from the file

IFS=':' read -r -a FIELDS <<< "$line" ## splits each individual line into an array

    if [[ "${FIELDS[3]}" >= "$TODAY" && "${FIELDS[3]}" <= "$TODAY_PLUS7" ]]; then ## accesses the due date field
    printf '%s\n' "$line"
    fi
done < tasks.txt

}

echo "Please select how you would like to filter by date"
echo "1. Tasks due this week"
echo "2. Tasks due today"
echo "3. Tasks due in the next 7 days"

read -p "Please enter a number 1-3: " date_filter

case $date_filter in
    1) 
    
        tasksdue_this_week
        ;;
    2) 
    
        tasksdue_today
        ;;
    3) 
    
        tasksdue_next7_days
        ;;
    *) 
    
        echo "You must enter a valid number."
esac