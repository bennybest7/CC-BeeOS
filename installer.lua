local version = "v1.0"
local term_x,term_y = term.getSize()
--Draw first screen:
term.setTextColor(colors.orange)
term.setBackgroundColor(colors.black)
term.clear()
term.setCursorPos(1,1)
print("BeeOS legacy installer "..version)
term.setTextColor(colors.white)
term.setCursorPos(1,3)
print("Select an option:")
print("1: Install BeeOS 23.05")
print("2: Install BeeOS 23.11")
print("3: Exit")
print()
io.write("Option: ")
term.setTextColor(colors.orange)
local option = read()
term.setTextColor(colors.white)

term.clear()
term.setCursorPos(1,1)

if option == "1" or option == "2" then
    io.write("Install BeeOS? [y/N] ")
    if not read() == "y" then os.reboot() end
end



if option == "1" then
    io.write("Insert a disk into your disk drive.")
    while true do
        sleep(1)
        if fs.exists("/disk/") then break end
    end
    print(" Disk found!")
        
    
    downloads = {
        "about_classic.lua",
        "backdrop.nfp",
        "backdrop.txt",
        "classic_home.lua",
        "dodgeattack.lua",
        "shell.lua",
        "shellcopy.lua",
        "startup.lua",
        "winabout.lua",
        "windowed.lua",
        "winrun.lua",
        "winshell.lua",
        "shellprograms/beehelp.lua",
        "shellprograms/home.lua",
        "shellprograms/wind.lua"
        }
    dest = "/disk/"
    os_sel = "BeeOS-23.05"
elseif option == "2" then
    io.write("Enter the password you want to use: ")
    local pass = read()
    while true do
        io.write("Confirm password: ")
        if read() == pass then break
        else
            print("Incorrect password.")
        end
    end
    
    local file = fs.open("/pass.txt","w")
    file.write(pass)
    file.close()
    
    downloads = {
        "files.lua",
        "logo.nfp",
        "shell.lua",
        "startup.lua",
        "windowed.lua"
    }
    dest = "/"
    os_sel = "BeeOS-23.11"
end
if option == "1" or option == "2" then
    term.clear()
    term.setCursorPos(1,1)
    for i = 1,#downloads do
        --Draw current download:
        term.setCursorPos(1,i)
        term.setBackgroundColor(colors.black)
        term.setTextColor(colors.white)
        write("Downloading "..downloads[i].."...")
        --Draw progress bar:
        term.setCursorPos(1,term_y)
        term.setBackgroundColor(colors.black)
        term.setTextColor(colors.orange)
        write(math.floor(i/#downloads*100).."%")
    
        
        paintutils.drawLine(5,term_y,term_x,term_y,colors.gray)
        local progress_x = math.floor(i/#downloads*term_x)
        paintutils.drawLine(5,term_y,progress_x,term_y,colors.orange)
        --Download file:
        local request = http.get("https://raw.githubusercontent.com/bennybest7/CC-BeeOS-Legacy/refs/heads/main/"..os_sel.."/"..downloads[i])
        local file = request.readAll()
        local file_write = fs.open(dest..downloads[i],"w")
        file_write.write(file)
        request.close()
        file_write.close()
    end
    
    term.setCursorPos(1,#downloads+1)
    term.setTextColor(colors.orange)
    term.setBackgroundColor(colors.black)
    print("Done! Rebooting...")
    sleep(2)
    os.reboot()
    
end
        

