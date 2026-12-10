# function validate_date(){
#     # length always 10
#     # '10#...' makes '09' parse as 9. If not here it would say invalid
#     # '2>/dev/null' hides potential mini errs (likely caused by blank spaces)
#     if [[ ${#1} -ne 10 ]] || (( 10#${1:8} > 31 )) || (( 10#${1:5:2} > 12 )) || [[ ! $(date -j -f "%Y-%m-%d" "$1" "+%Y-%m-%d" 2>/dev/null) == "$1" ]]; then
#         return 1
#     else
#         return 0
#     fi
# }

# function validate_name(){
#     # condition then raise
#     if [[ "${#1}" -gt 20 ]] || [[ -z $1 ]]; then
#         return 1
#     else
#         return 0
#     fi
# }

# function validate_priority(){
#     if [[ "$1" =~ ^(high|medium|low)$ ]]; then
#         return 0
#     else
#         return 1
#     fi
# }

# function validate_repeat(){
#     if [[ "$1" =~ ^(never|daily|weekly|monthly)$ ]]; then
#         return 0
#     else
#         return 1
#     fi
# }

# function validate_tags(){
#     local MAX_TAGS=5

#     if (( $(grep -o "," <<< "$1" | wc -l) >= MAX_TAGS )); then
#         return 1
#     else
#         return 0
#     fi
# }

# function validate_delegator(){
#     case $2 in
#         1)
#             validate_name "${1}"
#         ;;

#         2)
#             validate_priority "${1}"
#         ;;

#         3)
#             validate_date "${1}"
#         ;;

#         4)
#             validate_repeat "${1}"
#         ;;
#         5)
#             validate_tags "${1}"
#         ;;
#         *)
#             echo safety. Iteratoin ended for update of an item
#             return 1
#         ;;
#     esac
# }