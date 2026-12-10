## This code will sort to do list according to priority 
## High Priority -> low priority 
## -t specifies the delimiter separating the fields) (sort -t':')
## -k specifies which field to sort by i.e. k1-6 (sort -t':' -k3) (k3 = priority position in task)

## In order to sort byu priority which is neither a numerical sort nor an alphabetical one we need to use 'an associative array'

echo "You would like to view your to do list descending from high priority to low priority"

## DELCARING THE ASSOCIATIVE ARRAY (NAME MUST BE DIFFERENT TO INDEXED ARRAY)

declare -a PRIORITY_ASSOCIATIVE 

PRIORITY_ASSOCIATIVE[low]="3"
PRIORITY_ASSOCIATIVE[medium]="2"
PRIORITY_ASSOCIATIVE[high]="1"

${PRIORITY_ASSOCIATIVE[${FIELDS[2]}]}


sort -t: -k 3n,3 tasks.txt

