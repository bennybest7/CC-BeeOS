beeos = dofile("/beeos/beeos.lua")
term.setTextColor(colors.orange)
print("List of commands:")
term.setTextColor(colors.white)
local listing = fs.list("/beeos/bin/")
local cmds = {}
for i = 1,#listing do
    table.insert(cmds,strSplit(listing[i],"%a+")[1])
end
textutils.pagedTabulate(cmds)
