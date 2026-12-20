function writeConfig(name,content)
    local file = fs.open("/beeos/cfg/"..name..".cfg","w")
    file.write(content)
    file.close()
end

function getPkgInfo(name,info)
    local request = http.get("https://raw.githubusercontent.com/bennybest7/CC-BeeOS/refs/heads/main/beepkg/packages/"..name.."/"..info..".txt")
    local file = fs.open("/beeos/tmp/pkginfo.txt","w")
    file.write(request.readAll())
    file.close()
    request.close()
    local file = fs.open("/beeos/tmp/pkginfo.txt","r")
    local result = file.readLine()
    file.close()
    return result
end

function getPkg(name)
    local url = getPkgInfo(name,"url")
    local save_path = getPkgInfo(name,"savepath")
    local version = getPkgInfo(name,"version")
    local request = http.get(url)
    local file = fs.open(save_path,"w")
    local file_content = request.readAll()

    file.write(file_content)
    file.close()
    request.close()
    local file = fs.open("/beeos/beepkg/versions/"..name..".txt","w")
    file.write(version)
    file.close()
end


io.write("Install BeeOS? [y/N] ")
local continue = false
local installer_version = "1.1.1"
if read() == "y" then
    continue = true
end

if continue then
    term.setBackgroundColor(colors.black)
    term.clear()
    selection = 2
    while true do
        --Print selection UI
        term.setTextColor(colors.orange)
        term.setCursorPos(1,1)
        print("Select packages")
        term.setTextColor(colors.white)
        print("")
        print("Choose a selection of packages to install:")
        term.setCursorPos(1,4)
        print("    Minimal")
        print("    Basic")
        print("    Full")
        term.setCursorPos(2,selection+3)
        term.setTextColor(colors.orange)
        print("->")
        
        --Print info
        term.setTextColor(colors.gray)
        term.setCursorPos(1,8)
        print("Minimal: only includes basic tools to get BeeOS running.")
        print("Basic: includes extra packages, such as a text editor. Recommended for most users.")
        print("Full: installs all available packages.")
        
        
        local event,key = os.pullEvent("key")
        if key == keys.up and selection > 1 then
            selection = selection - 1
        elseif key == keys.down and selection < 3 then
            selection = selection + 1
        elseif key == keys.enter then
            
            break
        end
    end
end

if selection == 1 then
    packages = {
        "about","beeos-bootloader","beepkg","beesh",
        "clear","cmds","copy","del","go","list","mkdir",
        "move","reboot","shutdown"
    }
elseif selection == 2 then
    packages = {
        "about","beeos-bootloader","beepkg","beesh",
        "btext","clear","cmds","copy","del","download",
        "go","kernelupdate","list","mkdir","move","reboot",
        "shutdown"
        
    }
elseif selection == 3 then
    local request = http.get("https://raw.githubusercontent.com/bennybest7/CC-BeeOS/refs/heads/main/beepkg/pkglist.txt")
    packages = {}
    while true do
        local line = request.readLine()
        if line then
            table.insert(packages,line)
        else break end
    end
end

if continue then
    term.clear()
    local term_x,term_y = term.getSize()

    
    
    
    --Stuff
    term.setCursorPos(1,1)
    term.setTextColor(colors.orange)
    term.setBackgroundColor(colors.black)
    print("BeeOS installer v"..installer_version)
    --Basic setup
    local text_x = math.floor((term_x-23)/2)
    term.setCursorPos(text_x,3)
    print("Creating directories...")
    fs.makeDir("/beeos/")
    fs.makeDir("/beeos/bin/")
    fs.makeDir("/beeos/tmp/")
    fs.makeDir("/beeos/cfg/")
    fs.makeDir("/beeos/beepkg/")
    fs.makeDir("/beeos/beepkg/versions/")
    term.setCursorPos(text_x,4)
    print("   Writing configs...")
    writeConfig("shell","/beeos/bin/beesh.lua")
    writeConfig("label","beeos")
    writeConfig("autostart","")
    writeConfig("verboseboot","false")
    term.setCursorPos(text_x,5)
    print(" Downloading kernel...")
    local request = http.get("https://raw.githubusercontent.com/bennybest7/CC-BeeOS/refs/heads/main/beeos.lua")
    local file = fs.open("/beeos/beeos.lua","w")
    file.write(request.readAll())
    request.close()
    file.close()
    paintutils.drawFilledBox(1,3,term_x,5,colors.black)
    
    --Install packages
    term.setCursorPos(14,3)
    write("Downloading packages...")
    term.setTextColor(colors.white)
    
    for i = 1,#packages do
        paintutils.drawLine(1,5,term_x,5,colors.black)
        --Draw text
        term.setCursorPos(math.floor((term_x-#packages[i])/2),5)
        print(packages[i])
        
        --Draw progress bar
        term.setCursorPos(2,7)
        for i = 1,term_x-2 do
            io.write(".")
        end
        local progress = i/#packages*(term_x-2)
        paintutils.drawLine(2,7,progress+1,7,colors.orange)
        term.setBackgroundColor(colors.black)
        
        --Install package
        getPkg(packages[i])
    end
    
    term.setTextColor(colors.orange)
    term.clear()
    term.setCursorPos(1,1)
    print("Installation complete!")
    term.setTextColor(colors.white)
    print("BeeOS has been installed on your system.")
    print("Install additional packages with BeePKG.")
    print("Visit the wiki for more information.")
    print()
    print("Press any key to reboot.")
    os.pullEvent("key")
    os.reboot()
end        
    
    
