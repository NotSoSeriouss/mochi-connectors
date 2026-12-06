-- Google News connector.
-- Search: the Google News RSS search feed, free, no auth.
-- Titles and links arrive wrapped in CDATA, so the cleaner strips those
-- markers along with any stray tags.

-- Plain Lua string ops: the connector regex helper speaks Go regexp,
-- where a CDATA bracket would need escaping; gsub is Lua patterns.
local function clean(s)
  s = s or ""
  s = s:gsub("<%!%[CDATA%[", "")
  s = s:gsub("%]%]>", "")
  s = s:gsub("<[^>]+>", "")
  s = s:gsub("%s+", " ")
  s = s:gsub("^%s*(.-)%s*$", "%1")
  return s
end

function search(query, page)
  page = page or 1
  local res = mochi.fetch("https://news.google.com/rss/search", {
    query = { q = query, hl = "en-US", gl = "US", ceid = "US:en" },
  })
  if res.status ~= 200 then error("googlenews: http " .. res.status) end
  local out = {}
  for item in res.body:gmatch("<item>(.-)</item>") do
    local title = clean(item:match("<title>(.-)</title>"))
    local link = clean(item:match("<link>(.-)</link>"))
    local source = clean(item:match("<source[^>]*>(.-)</source>"))
    if #out < 10 and title ~= "" and link ~= "" then
      table.insert(out, {
        title = title,
        url = link,
        snippet = source,
      })
    end
  end
  return out
end

return {
  name = "googlenews",
  homepage = "https://news.google.com",
  description = "News headlines from the Google News RSS feed.",
  max_results = 10,
  -- The RSS feed has no page parameter: one shot only.
  max_pages = 1,
  timeout = 10,
}