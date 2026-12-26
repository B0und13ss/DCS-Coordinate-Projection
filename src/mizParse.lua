local M = {}

function M.closeTableFile(file)
  file:close()
end

function M.openTableFile(filePath)
  local file, err = io.open(filePath, "rb")
  if not file then
    print("Could not open file:" .. err)
    return nil
  end
  return file
end

function M.readTable(file)
  local table = {}
  local lineCount = 0

  while true do
    lineCount = lineCount + 1
    local newLine = file:read()
    -- print(lineCount .. ": " .. newLine)
    if not newLine then break end

    -- parsing flags
    local newLineLen = newLine:len()
    local isKey = newLine:find("%[")
    local hasEnd = newLine:find(",", newLineLen)
    local isString = newLine:find("\"", newLineLen - 1)
    local isMultiline = newLine:find("\\", newLineLen)
    local isEmptyTable = newLine:find("= {},")
    local isEndOfTable = newLine:find("-- end of")
    local isTable = newLine:find("=", newLineLen - 1)

    if isKey and hasEnd and isString then
      local key, value = newLine:match("%[\"?([^\"]+)\"?%]%s=%s\"(.*)\"")
      local newKey = tonumber(key)
      if key:match("%d") and newKey then key = newKey end
      table[key] = value
    end

    if isKey and hasEnd and not isString and not isEmptyTable then
      local key, value = newLine:match("%[\"?([^\"]+)\"?%]%s=%s([^,]+)")
      local newKey = tonumber(key)
      if key:match("%d") and newKey then key = newKey end
      if value:match("%d") then
        value = tonumber(value)
      else
        if value == "nil" then
          value = nil
        else
          value = value == "true" and true or false
        end
      end
      table[key] = value
      -- print(key .. ", " .. tostring(value))
    end

    if isKey and isMultiline then
      local key, value = newLine:match("%[\"?([^\"]+)\"?%]%s=%s\"([^\n]+)")
      local newKey = tonumber(key)
      if key:match("%d") and newKey then key = newKey end
      while true do
        local newMultiLine = file:read()
        lineCount = lineCount + 1
        -- print(newMultiLine)
        if newMultiLine:find(",", newMultiLine:len()) then
          value = value .. "\n" .. newMultiLine:match("(.*)\",$")
          break
        else
          value = value .. "\n" .. newMultiLine
        end
      end
      -- print(key .. ", " .. "\"" .. value .. "\"")
      table[key] = value
    end

    if isKey and isEmptyTable then
      local key = newLine:match("%[\"?([^\"]+)\"?%]")
      local newKey = tonumber(key)
      if key:match("%d") and newKey then key = newKey end
      table[key] = {}
    end

    if isKey and isTable then
      local key = newLine:match("%[\"?([^\"]+)\"?%]%s=")
      local newKey = tonumber(key)
      if key:match("%d") and newKey then key = newKey end
      -- print("Entering table: " .. key)
      table[key] = M.readTable(file)
    end

    if isEndOfTable then break end
  end

  return table
end

local function tableLen(table)
  local count = 0
  for _ in pairs(table) do
    count = count + 1
  end
  return count
end

function M.printTable(table, indent)
  if not indent then indent = 1 end
  local indentStr = string.rep("\t", indent)
  for key, value in pairs(table) do
    if type(key) == "string" then key = "\"" .. key .. "\"" end
    if type(value) == "string" then
      print(indentStr .. "[" .. key .. "] = " .. "\"" .. value .. "\",")
    end
    if type(value) == "boolean" then
      if value == nil then print(":::::NIL:::::") end
      if value == true then value = "true" else value = "false" end
      print(indentStr .. "[" .. key .. "] = " .. value .. ",")
    end
    if type(value) == "number" then
      value = tostring(value)
      print(indentStr .. "[" .. key .. "] = " .. value .. ",")
    end
    if type(value) == "table" then
      local valueLen = tableLen(value)
      if valueLen > 0 then
        print(indentStr .. "[" .. key .. "] = \n" .. indentStr .. "{")
        M.printTable(value, indent + 1)
        print(indentStr .. "}, -- end of ["..key.."]")
      else
        print(indentStr .. "[" .. key .. "] = {},")
      end
    end
  end
end

function M.printMiz(table)
  print("mission = \n{ ")
  M.printTable(table)
  print("}")
end

return M
