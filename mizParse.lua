local datFile = "./test_mission"

local file, err = io.open(datFile, "rb")
if not file then
  print("Could not open file:" .. err)
  return
end

local mission = {}

while true do
  local newLine = file:read()
  if not newLine then break end
  local newLineLen = newLine:len()
  local isKey = newLine:find("%[")
  local hasEnd = newLine:find(",", newLineLen)
  local valueIsString = newLine:find("\"", newLineLen - 1)
  local isMultiline = newLine:find("\\\\\\")
  if isKey and hasEnd and valueIsString then
    local key, value = newLine:match("%[\"(.*)\"%]%s=%s%\"(.*)%\"")
    print(key .. ", " .. "\"" .. value .. "\"")
  end
  if isKey and hasEnd and not valueIsString then
    local key, value = newLine:match("%[\"(.*)\"%]%s=%s([^,]+)")
    local isNum = value:match("%d")
    if isNum then
      value = tonumber(value)
    else
      value = value == "true" and true or false
    end
    print(key .. ", " .. tostring(value))
  end
  if isKey and isMultiline then
    local key, value = newLine:match("%[\"(.*)\"%]%s=%s\"([^\n]+)")
    while true do
      local newMulitLine = file:read()
      if newMulitLine:find(",", newMulitLine:len()) then
        value = value .. "\n" .. newMulitLine:match("(.*)\",$")
        break
      else
        value = value .. "\n" .. newMulitLine
      end
    end

    print(key .. ", " .. "\"" .. value .. "\"")
  end
end

file:close()
