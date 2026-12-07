function create() {
 
   # FORMAT: -l <list_name>
   if [[ $1 != "-l" ]] || [[ $# -ne 2 ]]; then
       echo "bad input. Format: -l list_name"
       return 1
   fi
   local FILE_PATH="$DATA_DIR/$2"
 
   # Create file if it doesn't exist
   if [[ ! -f "$FILE_PATH" ]]; then
       touch "$FILE_PATH"
   fi
   echo "Please enter a task."
   echo "Enter 'type' to see the format or 'leave' to quit."
   while true
   do
       read -p "Enter a task to complete: " NEW_OBJECT
       if [[ "$NEW_OBJECT" == "leave" ]]; then
           echo "Leaving..."
           return 0
       elif [[ "$NEW_OBJECT" == "type" ]]; then
           echo
           echo "=== Todo Item Format ==="
           echo "item_name:importance:due_date:repeat:tags"
           echo "importance: high, medium, low"
           echo "due_date: YYYY-MM-DD"
           echo "repeat: never, daily, weekly, monthly"
           echo "tags: separated by commas"
           echo
           echo "For example:"
           echo "Finish_assignment:high:2026-12-13:Never:Uni"
           echo
       else
           # Split input into fields
           IFS=':' read -r -a FIELDS <<< "$NEW_OBJECT"
 
           # Validate all fields
           for i in {1..5}
           do
               if ! validate_delegator "${FIELDS[$((i-1))]}" "$i"; then
                  echo "Validation failed. Enter 'type' to see the format."
                  continue 2
               fi
           done
 
           # Generate next ID
           local NEW_ID
           if [[ ! -s "$FILE_PATH" ]]; then
              NEW_ID=1
           else
              NEW_ID=$(tail -n 1 "$FILE_PATH" | cut -d':' -f1)
              NEW_ID=$((NEW_ID + 1))
           fi
 
           # Write new task to file
           echo "$NEW_ID:$NEW_OBJECT" >> "$FILE_PATH"
           if [[ $? -eq 0 ]]; then
               echo "Added task $NEW_ID"
               return 0
           else
               echo "Failed to add task."
           fi
       fi
   done
}