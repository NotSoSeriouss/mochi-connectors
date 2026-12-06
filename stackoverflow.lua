-- Stack Overflow connector.
-- Search: question search on the Stack Exchange API v2.3.
-- The public quota is 300 requests/day per IP; the optional key setting
-- raises it (free key at stackexchange.com, register a website app).

-- The API returns text fields pre-escaped with HTML entities (Rust&#39;s).
-- Unescape in one pass, else the template escapes the ampersand again and
-- the entity renders literally.
local function utf8_char(cp)
  if cp < 0x80 then return string.char(cp) end
  if cp < 0x800 then
    return string.char(0xC0 + math.floor(cp / 64), 0x80 + cp % 64)
  end
  if cp < 0x10000 then
    return string.char(0xE0 + math.floor(cp / 4096), 0x80 + math.floor(cp / 64) % 64,
      0x80 + cp % 64)
  end
  return string.char(0xF0 + math.floor(cp / 262144), 0x80 + math.floor(cp / 4096) % 64,
    0x80 + math.floor(cp / 64) % 64, 0x80 + cp % 64)
end

-- Lua patterns have no alternation operator, so one pattern grabs every
-- &entity; and the function dispatches: numeric (#39), hex (&#x27) or
-- named; unknown entities are left untouched.
local named = { quot = '"', amp = "&", lt = "<", gt = ">", apos = "'", nbsp = " " }

local function unescape(s)
  if s == nil then return "" end
  return (s:gsub("&([%w#]+);", function(e)
    if e:sub(1, 1) == "#" then
      local body = e:sub(2)
      if body:sub(1, 1) == "x" or body:sub(1, 1) == "X" then
        return utf8_char(tonumber(body:sub(2), 16))
      end
      return utf8_char(tonumber(body))
    end
    return named[e:lower()] or ("&" .. e .. ";")
  end))
end

function search(query, page)
  page = page or 1
  local q = {
    order = "desc",
    sort = "relevance",
    q = query,
    site = "stackoverflow",
    pagesize = "10",
    page = tostring(page),
  }
  local key = mochi.config("key")
  if key ~= "" then q.key = key end
  local res = mochi.fetch("https://api.stackexchange.com/2.3/search/advanced", { query = q })
  if res.status ~= 200 then error("stackoverflow: http " .. res.status) end
  local data = res.json()
  if data.error_name then error("stackoverflow: " .. tostring(data.error_message)) end
  local out = {}
  for _, item in ipairs(data.items or {}) do
    local tags = table.concat(item.tags or {}, ", ")
    table.insert(out, {
      title = unescape(item.title),
      url = item.link,
      snippet = ("score %s · answers %s · tags: %s"):format(
        tostring(item.score), tostring(item.answer_count), tags),
    })
  end
  return out
end

return {
  name = "stackoverflow",
  homepage = "https://stackoverflow.com",
  description = "Programming questions on Stack Overflow.",
  max_results = 10,
  timeout = 5,
  settings = {
    {
      key = "key",
      label = "Stack Exchange API key (optional, raises quota)",
      type = "password",
    },
  },
}