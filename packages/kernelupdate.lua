local beeos = dofile("/beeos/beeos.lua")
print("Checking for updates...")
local request = http.get("https://raw.githubusercontent.com/bennybest7/CC-BeeOS/refs/heads/main/version.txt")
local latest_ver = request.readLine()
request.close()
print("Latest version is: "..latest_ver)
print("Your version is: "..getVersion())
if getVersion() == latest_ver then
    print("No updates available.")
else
    io.write("Update available. Install it? [y/N] ")
    if read() == "y" then
        print("Downloading new kernel...")
        local request = http.get("https://raw.githubusercontent.com/bennybest7/CC-BeeOS/refs/heads/main/beeos.lua")
        print("Replacing old kernel...")
        fs.delete("/beeos/beeos.lua")
        local file = fs.open("/beeos/beeos.lua","w")
        file.write(request.readAll())
        file.close()
        request.close()
        term.setTextColor(colors.orange)
        print("Update finished!")
        term.setTextColor(colors.white)
        print("Press any key to reboot.")
        os.pullEvent("key")
        os.reboot()
    end
end
