local args = ...
local beeos = dofile("/beeos/beeos.lua")

if args == "setup" and not fs.exists("/beeos/cfg/pw.cfg") then
    while true do
        io.write("Enter password: ")
        password = read("*")
        io.write("Confirm password: ")
        if read("*") == password then
            break
        else
            print("Passwords do not match.")
        end
    end
    local file = fs.open("/beeos/cfg/pw.cfg","w")
    file.write(password)
    file.close()
    io.write("Add pw-manager to autostart? [Y/n] ")
    if read() == "n" then
    else
        local file = fs.open("/beeos/cfg/autostart.cfg","a")
        file.write("/beeos/bin/pwmanager.lua")
        file.close()
    end
    print("Setup complete! You can change your password by editing '/beeos/cfg/pw.cfg'.")
elseif args == "setup" and fs.exists("/beeos/cfg/pw.cfg") then
    printError("Pwmanager has already been set up. Change your password by editing '/beeos/cfg/pw.cfg'")
else
    if fs.exists("/beeos/cfg/pw.cfg") then
        local password = readConfig("pw.cfg")
        local oldPullEvent = os.pullEvent
        os.pullEvent = os.pullEventRaw
        while true do
            io.write("Enter password: ")
            if read("*") == password then
                os.pullEvent = oldPullEvent
                break
            else
                print("Wrong password, try again.")
            end
        end
        
    else
        printError("Pwmanager has not been set up, set it up by running 'pwmanager setup'")
    end 
end   
