local beeos = dofile("/beeos/beeos.lua")
local args = {...}
local version = "1.0.1"
term.setTextColor(colors.white)
term.setBackgroundColor(colors.black)
function getPkgList()
    print("Fetching package list...")
    fs.delete("/beeos/beepkg/pkglist.txt")
    downloadFile("https://raw.githubusercontent.com/bennybest7/CC-BeeOS/refs/heads/main/beepkg/pkglist.txt","/beeos/beepkg/pkglist.txt")
end
function pkgListTable()
    local file = fs.open("/beeos/beepkg/pkglist.txt","r")
    local packages = {}
    while true do
        local line = file.readLine()
        if not line then break end
        table.insert(packages,line)
    end
    return packages

end
function getPkgInfo(package,info)
    local download = http.get("https://raw.githubusercontent.com/bennybest7/CC-BeeOS/refs/heads/main/beepkg/packages/"..package.."/"..info..".txt")
    
    local file = fs.open("/beeos/tmp/pkginfo.txt","w")
    file.write(download.readAll())
    download.close()
    file.close()
    local file = fs.open("/beeos/tmp/pkginfo.txt","r")
    local info_found = file.readLine()
    return info_found
end

function isInstalled(list)
    local installed = {}
    for i = 1,#list do
        if fs.exists("/beeos/beepkg/versions/"..list[i]..".txt") then
            table.insert(installed,list[i])
        end
    end
    return installed
end

if args[1] == "version" then
    print("BeePKG v"..version)
elseif args[1] == "list" then
    getPkgList()
    local pkglist = pkgListTable()
    
    term.setTextColor(colors.orange)
    print("List of packages:")
    term.setTextColor(colors.white)
    if args[2] then
        pkglist2 = {}
        for i = 1,#pkglist do
            if string.match(pkglist[i],args[2]) then
                table.insert(pkglist2,pkglist[i])
            end
        end
        pkglist = pkglist2
    end
    textutils.pagedTabulate(pkglist)
elseif args[1] == "install" then
    if args[2] then
        getPkgList()
        local pkglist = pkgListTable()
        local found = false
        for i = 1,#pkglist do
            if pkglist[i] == args[2] then
                found = true
            end
        end
        if found then
            print("Fetching package info...")
            local save_path = getPkgInfo(args[2],"savepath")
            local url = getPkgInfo(args[2],"url")
            if fs.exists(save_path) then
                printError("Package already installed.")
            else
                io.write("Install "..args[2].."? [y/N] ")
                if read() == "y" then
                    print("Downloading package...")
                    downloadFile(url,save_path)
                    local file = fs.open("/beeos/beepkg/versions/"..args[2]..".txt","w")
                    file.write(getPkgInfo(args[2],"version"))
                    file.close()
                    print("Done!")
                end
            end
        else
            printError("Package not found.")
        end
    else
        printError("No package specified.")
    end
elseif args[1] == "remove" then
    if args[2] then
        getPkgList()
        local pkglist = pkgListTable()
        local found = false
        for i = 1,#pkglist do
            if pkglist[i] == args[2] then
                found = true
            end
        end
        if found then
            io.write("Delete "..args[2].."? [y/N] ")
            if read() == "y" then
                print("Fetching package info...")
                local save_path = getPkgInfo(args[2],"savepath")
                print("Deleting package...")
                fs.delete(save_path)
                fs.delete("/beeos/beepkg/versions/"..args[2]..".txt")
                print("Done!")
            end
        else
            printError("Package not found.")
        end
    end
elseif args[1] == "update" then
    if args[2] then
    else
        --Get installed packages:
        getPkgList()
        local pkglist = pkgListTable()
        local installed = isInstalled(pkglist)
        io.write("Checking for updates... ")
        local cur_x,cur_y = term.getCursorPos()
        local updates = {}
        --Check for updates
        for i = 1,#installed do
            term.setCursorPos(cur_x,cur_y)
            io.write("("..i.."/"..#installed..")")
            local latest_ver = getPkgInfo(installed[i],"version")
            local file = fs.open("/beeos/beepkg/versions/"..installed[i]..".txt","r")
            local inst_ver = file.readLine()
            file.close()
            if inst_ver == latest_ver then
            else
                table.insert(updates,installed[i])
            end
        end
        print()
        if #updates > 0 then
            print("The following packages need an update:")
            textutils.tabulate(updates)
            print()
            io.write("Install updates? [y/N] ")
            if read() == "y" then
                for i = 1,#updates do
                    print("Updating "..updates[i].."...")
                    local url = getPkgInfo(updates[i],"url")
                    local save_path = getPkgInfo(updates[i],"savepath")
                    fs.delete(save_path)
                    downloadFile(url,save_path)
                    local file = fs.open("/beeos/beepkg/versions/"..updates[i]..".txt","w")
                    file.write(getPkgInfo(updates[i],"version"))
                end
                print("Done!")
            end
        else
            print("No updates available.")
        end
    end
elseif args[1] == "help" then
    print("beepkg install <package> -> install a package")
    print("beepkg remove <package> -> remove a package")
    print("beepkg list -> list all available packages")
    print("beepkg list <package> -> search for a package")
    print("beepkg version -> display the BeePKG version")
else
    printError("Invalid argument, type 'beepkg help' for help.")    
end
