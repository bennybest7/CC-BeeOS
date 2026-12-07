local args = ...
term.setBackgroundColor(colors.black)
term.setTextColor(colors.white)

function waitForKey()
    while true do
        local event,key = os.pullEvent("key")
        if key == keys.e then
            break
        end
    end
end

function printTimeLoop()
    local cur_x,cur_y = term.getCursorPos()
    while true do
        term.setCursorPos(cur_x,cur_y)
        write(textutils.formatTime(os.time())..", Day "..os.day())
        sleep(1)
    end
end

if args == "loop" then
    print("Press [E] to exit.")
    parallel.waitForAny(printTimeLoop,waitForKey)
    print()
else
    print(textutils.formatTime(os.time())..", Day "..os.day())
end    
