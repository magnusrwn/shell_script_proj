## Demo commands

The following commands show all key functionality of the command line tool

- have an existing file with 3-5 tasks
- make a new file for the create and update demos, however use the other fuller file for the others.

---

### creating a new list with a task (new lists need a task)
Keeping the input as '--name' denistrates the defualt-values that are filled when options and arguments are not provided
`./todo.sh --create --list demo-list-1.txt --name first-task`

### creating another task for that list
`./todo.sh --create --list demo-list-1.txt --name we-can-write-a-task-here --importance low --date 2026-12-25 --tags demo,project,uni --repeat never`

### reading a whole file
Contains the 2 tasks we just created
`./todo.sh --search --list demo-list-1.txt`

### updating that task on that list
Editing an item:
  - Notice the update of status due to the date change
`./todo.sh --update --list demo-list-1.txt --id 2 --name this-name-is-changed --importance high --date 2026-10-05`

  - To see changes
`./todo.sh --search --list demo-list-1.txt`

### searching for that task by name
> (Switching to a more-populated pre-made list)

  - Showing this list
`./todo.sh --search --list demo-list.txt`

  - Search by name example
`./todo.sh --search --list demo-list.txt --name task2`

### searching for that task by status
`./todo.sh --search --list demo-list.txt --status due_tomorrow`

### searching for that task by importance
`./todo.sh --search --list demo-list.txt --importance high`

### sorting the search response
`./todo.sh --search --list demo-list.txt --order_by importance`

### descending the order of the above command
`./todo.sh --search --list demo-list.txt --order_by importance --order descending`

### ticking the item
`./todo.sh --tick --list demo-list.txt --id 2`

### reading it in archive
`./todo.sh --search --archive`

### deleting the item
`./todo.sh --delete --list demo-list.txt --id 1`

### deleting the list
`./todo.sh --delete --list demo-list.txt`