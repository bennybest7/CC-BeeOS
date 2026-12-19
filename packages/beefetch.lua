local beeos = dofile("/beeos/beeos.lua")
term.setBackgroundColor(colors.black)

function line(color,text1,text2)
    term.setTextColor(color)
    io.write(text1)
    term.setTextColor(colors.white)
    print(text2)
end

--Collect information
local label
if os.getComputerLabel() then
    label = os.getComputerLabel()
else
    label = "N/A"
end
local term_x,term_y = term.getSize()
local storage = math.floor((fs.getCapacity("/")-fs.getFreeSpace("/"))/1000).."/"..math.floor(fs.getCapacity("/")/1000).." kB"
local display = term_x.."x"..term_y

if term.isColor() then
    display = display.." (color)"
else
    display = display.." (grayscale)"
end

--Display information
line(colors.lightBlue,"  %%% ###  ","  OS: BeeOS v"..getVersion())
line(colors.lightBlue," %%%%%#### ","  Label: "..label)
line(colors.lightBlue," %%%%%#### ","  ID: "..os.getComputerID())
line(colors.orange," @ @@ @@ @ ","  Shell: "..readConfig("shell.cfg"))
line(colors.orange,"@@ @@ @@ @@","  Storage: "..storage)
line(colors.orange,"@@ @@ @@ @@","  Display: "..display)
line(colors.orange," @_@@_@@_@ ","")
