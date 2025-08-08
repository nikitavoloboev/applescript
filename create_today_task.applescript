-- Usage:
--   osascript create_today_task.applescript "Task title" "Project Name" "optional notes"

on run argv
  if (count of argv) < 2 then
    error "Usage: osascript create_today_task.applescript \"Task title\" \"Project Name\" [\"notes\"]"
  end if

  set taskTitle to item 1 of argv
  set projName to item 2 of argv
  set taskNotes to ""
  if (count of argv) ≥ 3 then set taskNotes to item 3 of argv

  tell application "Things3"
    set targetProject to my findProjectByName(projName)
    if targetProject is missing value then
      error "No Things project found named “" & projName & "”."
    end if

    -- Create at the TOP of Today
    set newToDo to make new to do ¬
      with properties {name:taskTitle, notes:taskNotes} ¬
      at beginning of list "Today"

    -- Attach to the project
    set project of newToDo to targetProject
  end tell
end run

on findProjectByName(pname)
  tell application "Things3"
    -- Try top-level projects first (exact, case-insensitive)
    set exacts to (every project whose name = pname)
    if (count of exacts) > 0 then return item 1 of exacts

    -- Case-insensitive search fallback
    set alls to every project
    repeat with p in alls
      if (name of p as text)'s lowercase = (pname as text)'s lowercase then return p
    end repeat

    -- Also look inside Areas (in case you’ve got duplicates or nesting)
    repeat with a in every area
      set ps to (every project of a whose name = pname)
      if (count of ps) > 0 then return item 1 of ps
      set psAll to every project of a
      repeat with q in psAll
        if (name of q as text)'s lowercase = (pname as text)'s lowercase then return q
      end repeat
    end repeat
  end tell
  return missing value
end findProjectByName
