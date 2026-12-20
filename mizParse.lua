local datFile = "./mission"

local file, err = io.open(datFile, "rb")
if not file then
  print("Could not open file:" .. err)
  return
end

while true do
  local newLine = file:read()
  if not newLine then break end
  print(newLine)
end

file:close()
