Script "stack_menus_behavior"

/*
# Name: stack "menus behavior" of stack "DEV TOOLS"
# ID:   stack "menus behavior" of stack "DEV TOOLS"
# Hash: d3hhOf/kbG38P5NL5iUCug==
*/


on rawKeyDown pKey
     if pKey = "65307" and the platform is "win32" then --ESC key
          set the foregroundcolor of me to 0,255,0
     end if
     
     pass rawKeyDown
end rawKeyDown


on mouseRelease
     if the platform is "win32" then \
           set the foregroundcolor of me to 0,255,0
end mouseRelease


on mouseDown
     if the platform is "win32" then \
           set the foregroundcolor of me to 0,0,0
end mouseDown

