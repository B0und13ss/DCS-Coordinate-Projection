local datFile = "./test_mission"

local function parseKey()

end

local file, err = io.open(datFile, "rb")
if not file then
  print("Could not open file:" .. err)
  return
end

local mission = {}

while true do
  local newLine = file:read()
  if not newLine then break end
  local key = string.match(newLine, "%[(%S+)%]")
  if key ~= nil then
    print(key)
  end
end

file:close()
