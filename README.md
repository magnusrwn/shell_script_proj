# Welcome to the project.

# notes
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