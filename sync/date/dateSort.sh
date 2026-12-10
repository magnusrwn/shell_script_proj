## Using sort command to sort list by date
## format: 3:Bash assignment:high:2026-12-12:never:uni,work
#!/bin/bash

echo "You would like to sort tasks by due date; from closest due date to furthest away due date."
echo
sort -r -t: -k4,4 tasks.txt

# build the date sorting