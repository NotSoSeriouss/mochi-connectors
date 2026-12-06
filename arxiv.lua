-- arXiv connector.
-- Search: the arXiv Atom API, free, no auth.
-- Entries are parsed with patterns: the API is stable XML.

local function clean(s)
  s = mochi.regex.replace(s or "", "<[^>]+>", "")
  s = mochi.regex.replace(s, "%s+", " ")
  s = mochi.regex.replace(s, "^%s*(.-)%s*$", "%1")
  return s
end

function search(query, page)
  page = page or 1
  local res = mochi.fetch("https://export.arxiv.org/api/query", {
    query = {
      search_query = "all:" .. query,
      start = tostring((page - 1) * 10),
      max_results = "10",
    },
  })
  if res.status ~= 200 then error("arxiv: http " .. res.status) end
  local out = {}
  for entry in res.body:gmatch("<entry>(.-)</entry>") do
    local id = clean(entry:match("<id>(.-)</id>"))
    local title = clean(entry:match("<title>(.-)</title>"))
    local summary = clean(entry:match("<summary>(.-)</summary>"))
    if #summary > 300 then summary = summary:sub(1, 300) end
    table.insert(out, {
      title = title,
      url = id,
      snippet = summary,
    })
  end
  return out
end

return {
  name = "arxiv",
  homepage = "https://arxiv.org",
  description = "arXiv preprints, science and engineering papers.",
  max_results = 10,
  timeout = 10,
}