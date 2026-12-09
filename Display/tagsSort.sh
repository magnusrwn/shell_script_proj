

echo "You would like to sort tasks by due date; from closest due date to furthest away due date."
echo
sort -r -t: -k4,4 tasks.txt