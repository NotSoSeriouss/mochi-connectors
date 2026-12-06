-- Open Library connector.
-- Search: openlibrary.org/search.json, free, no auth.
-- Authors and first publish year become the snippet.

function search(query, page)
  page = page or 1
  local res = mochi.fetch("https://openlibrary.org/search.json", {
    query = {
      q = query,
      page = tostring(page),
      limit = "10",
    },
  })
  if res.status ~= 200 then error("openlibrary: http " .. res.status) end
  local data = res.json()
  local out = {}
  for _, doc in ipairs(data.docs or {}) do
    local authors = table.concat(doc.author_name or {}, ", ")
    local snippet = authors
    if doc.first_publish_year then
      snippet = snippet .. " (" .. doc.first_publish_year .. ")"
    end
    table.insert(out, {
      title = doc.title or "",
      url = "https://openlibrary.org" .. tostring(doc.key or ""),
      snippet = snippet,
    })
  end
  return out
end

return {
  name = "openlibrary",
  homepage = "https://openlibrary.org",
  description = "Books and media from the Open Library catalog.",
  max_results = 10,
  timeout = 10,
}