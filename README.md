# Welcome to the project.
> Note: this `README.md` has a copy of man.1 at the bottom incase reader does not have **groff**. This matches the documentation format requested in the information file
# Project notes
`--create`
  Allowed:
  - `--list`        Name of your list (file). Ends in .txt. Required
  - `--name`        Name of a task on your list
  - `--importance`  Importance of the task (high, medium, low)
  - `--date`        Due date of task (YYYY-MM-DD)
  - `--repeat`      Task auto-repeat period (none, daily, weekly, monthly)
  - `--tags`        Tags for task. Seperated with commas, with no space.
  - `--status`      Calculated with due date. (overdue, due, due_tomorrow, ok) where overdue means the due date has been, die means it is currently the due date, due_tomorrow meaning the task is due tomorrow, and ok meaning that the task is due after tomorrow.

`--update`
  Allowed:
  - `--id`          Id of the task you intend to update. Required
  - `--list`        Name of your list (file). Ends in '.txt'. Required
  - `--name`        The NEW name of your task
  - `--importance`  The NEW importance of the task (high, medium, low)
  - `--date`        The NEW due date of task (YYYY-MM-DD)
  - `--repeat`      The NEW auto-repeat period  for the task(none, daily, weekly, monthly)
  - `--tags`        The NEW tags for the task. Seperated with commas, with no space.
  - `--status`      Calculated with new due date. (overdue, due, due_tomorrow, ok) where overdue means the due date has been, die means it is currently the due date, due_tomorrow meaning the task is due tomorrow, and ok meaning that the task is due after tomorrow.

`--delete`
  Allowed:
  - `--id`          Id of the task you intend to delete
  - `--list`        The list of the item you intend to delete, OR (when id is blank) the list (file) you intend to delete. Must end in .txt. Required

`--search`
  Allowed:
  - `--archive`     Adding this means you search the archive of your comepleted tasks.
  - `--list`        Filtering by the name of your list (file). Ends in .txt. Default is all lists.
  - `--name`        Filtering by the name of a task on your list.
  - `--importance`  Filtering by the impotance of the task (high, medium, low).
  - `--tag`         Filter by a tag on the task.
  - `--status`      Filter by task status, where "overdue" means the due date has been, "due" means it is due today, "due_tomorrow" meaning the task is due tomorrow, and "ok" meaning that the task is due after tomorrow.
  - `--order_by`      Order results by importance. Ascending is the default. The only valid argument is "importance"
  - `--order`         Change the order to descending (based on importance). This must be passed last, and after `--order_by`

  NOTE: When searching you must structure the query as: `cmd --search [FILTERS] [SORTSING] [ORDER]`
  For example, `cmd --search --list test.txt --tag work --status due --order_by importance --order descending`

`--tick`
  Allowed:
  - `--id`            The id of the task you would like to tick as compelte. Required
  - `--list`          The list in where you would find the desired task. Required

---
---
---
Copy below into a groff web reader to see the requested documentation format.
---
---
---
.TH TODO_CRUD "Fri Dec 11"


.SH NAME
\fBtodo.sh\fR -- todo.sh acts as an option verifier and delegator to the relevant services
I.e., create, read, update, and delete services.


.SH SYNOPSIS
\fB./todo.sh --create\fP --list --name [ --importance ] [ --date ] [ --repeat ] [ --tags ]

\fB./todo.sh --search\fP [ --archive ] [ --list ] [ --name ] [ --importance ] [ --tag ] [ --status ] [ --order_by ] [ --order ]

\fB./todo.sh --update\fP --list --id [ --name ] [ --importance ] [ --date ] [ --repeat ] [ --tags ]

\fB./todo.sh --delete\fP --list [ --id ]


.SH DESCRIPTION
This manual page documents the \fBtodo.sh\fP command and its associated system/logic. \fBtodo.sh\fP being a todo-list task manager.

Command requires:
  - bash version >= 4.3
  - running macOS
    - (time calculations use different formats on different devices. If you are not on mac, they will not work unless amended)

The main file, \fBtodo.sh\fP, acts as a verifier of inputs, a delegator of tasks, and storage for globally accessible vars/helper-functions.

Once the programme knows the CRUD route it is going to take, it enter the assoc arr population stage. This is where a series of conditionals will check which option $i is, and then continues
verify the argument for each respective option, throwing a validation error if the argument is bad. Populating assoc arrs also means that verification happens \fBbefore\fP any logic executes
saving half-jobs from occurring, which can leave a large scope for bugs.

Often in the logic of the CRUD functions, temporary files are created. This is to facilitate safe, simple sorting, filtering, and updating. These files are cleaned in those same functions.
In the event that a temporary file is missed in cleanup, the system will automatically remove it after 3 days.


.SH IMPLEMENTATION
Commands are translated by iterating over the input (command), with space set as a delimiter, and by tracking the index of the current iteration. Doing both iteration and index tracking means that it
becomes possible to find options and their arguments.

First, the input hits a case statement, deciding whether the command was to create, update, etc...

Then the iteration tracker is set and it enters into iteration of the words (options/arguments) passed. The $i var is tested for  '--*'. If this tests true, $i is an option. If $i is not an option we have no use for it as
the $i variable and thus we add one to the iteration tracker and continue the iteration. When $i is an option, we first add one to the iteration tracker. With this value we can extract the value \fBafter\fP the option.
This means that both option and argument have been found.

On lines \fB151-186\fP are the global associative arrays (assoc arrs). These hold the necessary values needed for different options to execute. For example, the assoc arr 'DELETE' has keys
of the vars needed to perform the --delete option. These were chosen to remove the reliance on positional arguments, meaning that command is a great deal easier to use and more forgiving.

Between lines \fB45-118\fP are the shared input verification functions. These exist due to verification repetition for certain arguments.
Here, arguments are passed positionally. With $keyword representing the options argument and $arr_dir making reference using \fB-n\fP to the respective assoc arr.



\fBset -e\fP is present at the top of the file, meaning that any return statement
where n is not zero will cause execution to halt. In the these verification functions, errors are caught, a relevant semi-standardised echo is sent, and a return statement is hit with value 1, stopping execution.

Once a command has been iterated and the assoc arr has been populated, the respective function is called, passing no variables, minimising room for error.

In these functions, global variables and helper functions are accessed. Key examples of each being the files location, and the \fBcalc_status()\fP function. This saves code being re-written,
and keeps debugging simple.

.SH OPTIONS
\fB--create\fP
.RS 4
Specifies the direction of the command. I.e., creating a new list(file)/task. One of the following options must be present in every command: --create, --update, --search, --delete
.RE

\fB--search\fP
.RS 4
Specifies the direction of the command. I.e., searching for lists(files)/tasks. One of the following options must be present in every command: --create, --update, --search, --delete
.RE

\fB--update\fP
.RS 4
Specifies the direction of the command. Due to validation, ensure --list is passed in \fBbefore\fP --id. This is due to --id verification checking it actually exists (thus a file is needed to be known before hand)  pI.e., updating the values if an existing task. One of the following options must be present in every command: --create, --update, --search, --delete
.RE

\fB--delete\fP
.RS 4
Specifies the direction of the command. I.e., deleting a list(file)/task. One of the following options must be present in every command: --create, --update, --search, --delete
.RE

\fB--tick\fP
.RS 4
Archives the specified task by sending it to the dedicated archive file (\fB~/Desktop/shell-data/archive/archive.txt\fP), changing its status to 'compelte' and deleting it from \fB~/Desktop/shell-data/\fP in the process.
.RE


\fB--archive\fP    
.RS 4
\fBUse with: --create\fP | N/A| N/A
.br
\fBUse with: --delete\fP | N/A| N/A
.br
\fBUse with: --update\fP | N/A| N/A
.br
\fBUse with: --search\fP | optional | when passed (no argument required) search is conducted for archived (completed) items
.br
\fBFor --tick\fP | N/A | N/A
.RE

\fB--list\fP
.RS 4
Specifies the name of the relevant list(file) in various commands. I.e., creating, deleting, updating, or searching for/in a list.
.br
\fBFor --create\fP | required | specifies the name of an existing, or new list to be created or written to
.br
\fBFor --delete\fP | required | specifies the name of an existing list that will be deleted or be deleted from
.br
\fBFor --update\fP | required | specifies the list of which the updated task lives
.br
\fBFor --search\fP | optional | specifies the file(s) you wish to show/search through. In absence, all lists are searched
.br
\fBFor --tick\fP | required | necessary to locate the task to tick.
.RE

\fB--id\fP
.RS 4
Specifies a tasks id. I.e, filtering/searching by id.
.br
\fBUse with: --create\fP | N/A | Here id is assigned/generated
.br
\fBUse with: --delete\fP | required | specifies the task you wish to delete. Id is used as, in combination with \fB--list\fP, it is totally unique
.br
\fBUse with: --update\fP | required | specifies the task you wish to update. Id is used as, in combination with \fB--list\fP, it is totally unique
.br
\fBUse with: --search\fP | optional | acts as an optional filter. Can be used at single and multi-list search levels
.br
\fBFor --tick\fP | required | necessary to locate the task to tick.
.RE

\fB--name\fP
.RS 4
Specifies a tasks name. I.e, creating a name for a new task, or filtering/sorting existing tasks by name.
.br
\fBUse with: --create\fP | required | is assigned as the newly created tasks name
.br
\fBUse with: --delete\fP | N/A | not passed into \fB--delete\fP. Name is too generic.
.br
\fBUse with: --update\fP | optional | passing in the \fB--name\fP option here overwrites the existing tasks name
.br
\fBUse with: --search\fP | optional | acts as an optional filter. Can be used at single and multi-list search levels
.br
\fBFor --tick\fP | N/A | N/A
.RE

\fB--importance\fP
.RS 4
Specifies a tasks importance. I.e, creating a name for a new task, or filtering/sorting existing tasks by name.
.br
\fBUse with: --create\fP | optional | assigns the importance to the newly created task. Defaults to 'low'
.br
\fBUse with: --delete\fP | N/A | not passed into \fB--delete\fP.
.br
\fBUse with: --update\fP | optional | overwrites the specified tasks importance with its argument
.br
\fBUse with: --search\fP | optional | acts as an optional filter. Can be used at single and multi-list search levels
.br
\fBFor --tick\fP | N/A | N/A
.RE

\fB--date\fP
.RS 4
Specifies a tasks date. I.e, creating a date (due date) for a new task, or updating a tasks date to a different one. In format: YYYY-MM-DD.
.br
\fBUse with: --create\fP | optional | assigns the date (due date) of the task.
.br
\fBUse with: --delete\fP | N/A | not passed into \fB--delete\fP.
.br
\fBUse with: --update\fP | optional | overwrites the specified tasks date
.br
\fBUse with: --search\fP | N/A | not possible to filter/sort by date \fBin this way\fP
.br
\fBFor --tick\fP | N/A | N/A
.RE
                    

\fB--repeat\fP
.RS 4
Specifies the a tasks auto-repetition period. Field can be: 'never', 'daily', 'weekly', 'monthly'.
.br
\fBUse with: --create\fP | optional | assigns the repeat period. Defaults to 'never'
.br
\fBUse with: --delete\fP | N/A | not passed into \fB--delete\fP.
.br
\fBUse with: --update\fP | optional | overwrites the specified tasks repeat period
.br
\fBUse with: --search\fP | N/A | not possible to filter/sort by repeat period
.br
\fBFor --tick\fP | N/A | N/A
.RE

\fB--tags\fP
.RS 4
Specifies the tags associated with a task. These are separated by commas and have \fBno spaces\fP.
.br
\fBUse with: --create\fP | optional | adds tags to the row being created
.br
\fBUse with: --delete\fP | N/A | not passed into \fB--delete\fP.
.br
\fBUse with: --update\fP | optional | overwrites tags of a specified task
.br
\fBUse with: --search\fP | N/A | not possible to filter/sort by repeat period.
.br
\fBFor --tick\fP | N/A | N/A
.RE


\fB--tag\fP
.RS 4
Specifies a -tag to filter for in \fB--search\fP.
.br
\fBUse with: --create\fP | N/A | not passed into --create
.br
\fBUse with: --delete\fP | N/A | not passed into \fB--delete\fP
.br
\fBUse with: --update\fP | N/A | not passed into --update
.br
\fBUse with: --search\fP | optional | specifies a tag to filter results by
.br
\fBFor --tick\fP | N/A | N/A
.RE

\fB--status\fP
.RS 4
Specifies a task to be of a certain status to show in search. Field can be: 'overdue', 'due', 'due_tomorrow', 'ok'.
.br
Where: overdue=task due date is before today, due=task due date is today, due_tomorrow=task due date is tomorrow, ok=task due date is further than tomorrow
.br
\fBUse with: --create\fP | N/A | not passed into --create
.br
\fBUse with: --delete\fP | N/A | not passed into \fB--delete\fP
.br
\fBUse with: --update\fP | N/A | not passed into --update
.br
\fBUse with: --search\fP | optional | specifies a severity of task to filter results by
.br
\fBFor --tick\fP | N/A | N/A
.RE

\fB--order_by\fP
.RS 4
Allows results to be ordered by task importance. Defaulting to ascending order.
.br
\fBUse with: --create\fP | N/A | not passed into --create
.br
\fBUse with: --delete\fP | N/A | not passed into \fB--delete\fP
.br
\fBUse with: --update\fP | N/A | not passed into --update
.br
\fBUse with: --search\fP | optional | Orders results of tasks by severity
.br
\fBFor --tick\fP | N/A | N/A
.RE

\fB--order\fP
.RS 4
Specifies the order of which tasks are shown relating to importance. This means that \fBit depends on --order_by\fP.
.br
Field can be: 'ascending', 'descending'
.br
\fBUse with: --create\fP | N/A | not passed into --create
.br
\fBUse with: --delete\fP | N/A | not passed into \fB--delete\fP
.br
\fBUse with: --update\fP | N/A | not passed into --update
.br
\fBUse with: --search\fP | optional | Orders results of tasks by severity
.br
Depends (on search) \fB--order_by\fP being passed in. Depends on being the \fBlast option passed\fP
.br
\fBFor --tick\fP | N/A | N/A
.RE


.SH FILES

\fB~/Desktop/shell-data/\fP : Dir for all newly created todo lists

\fB~/Desktop/shell-data/archive/archive.txt\fP : Archive file location
