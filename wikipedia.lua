-- Wikipedia connector: MediaWiki action API. Free, no auth.
-- Paging is offset-based: page N -> sroffset (N-1)*10.
function search(query, page)
  page = page or 1
  -- Connector-defined setting (09-settings); the contract default
  -- (en) covers an unset value.
  local lang = mochi.config("lang")
  local res = mochi.fetch("https://" .. lang .. ".wikipedia.org/w/api.php", {
    query = {
      action = "query",
      format = "json",
      list = "search",
      srsearch = query,
      srlimit = "10",
      sroffset = tostring((page - 1) * 10),
    },
  })
  if res.status ~= 200 then
    error("wikipedia: http " .. res.status)
  end
  local data = res.json()
  local hits = data.query and data.query.search
  local out = {}
  if not hits then
    return out
  end
  for _, hit in ipairs(hits) do
    local title = hit.title or ""
    local snippet = mochi.regex.replace(hit.snippet or "", "<[^>]+>", "")
    table.insert(out, {
      title = title,
      url = "https://" .. lang .. ".wikipedia.org/wiki/" .. (title:gsub("%s", "_")),
      snippet = snippet,
    })
  end
  return out
end

return {
  name = "wikipedia",
  homepage = "https://www.wikipedia.org",
  description = "Free encyclopedia connector via the MediaWiki API.",
  settings = {
    { key = "lang", label = "Wikipedia language", type = "options", default = "en",
      values = { "en", "de", "fr", "it", "es", "pt", "nl", "ru", "ja", "zh", "ko",
                 "ar", "hi", "tr", "el", "pl", "sv", "cs", "ro", "hu", "bg", "sr",
                 "hr", "sk", "sl", "fi", "da", "no", "uk", "he", "fa", "th", "id", "vi" } },
  },
  max_results = 10,
  timeout = 5,
}