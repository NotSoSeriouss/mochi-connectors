-- Hacker News connector.
-- Search: the Algolia HN search API, public and free, no auth.
-- Returns stories: title, url, snippet from the story text.

function search(query, page)
  page = page or 1
  local res = mochi.fetch("https://hn.algolia.com/api/v1/search", {
    query = {
      query = query,
      tags = "story",
      page = tostring(page - 1),
      hitsPerPage = "10",
    },
  })
  if res.status ~= 200 then error("hackernews: http " .. res.status) end
  local data = res.json()
  local out = {}
  for _, hit in ipairs(data.hits or {}) do
    local snip = hit.story_text or hit.comment_text or ""
    snip = mochi.regex.replace(snip, "<[^>]+>", "")
    snip = mochi.regex.replace(snip, "%s+", " ")
    table.insert(out, {
      title = hit.title or ("item " .. tostring(hit.objectID)),
      url = hit.url or hit.story_url or ("https://news.ycombinator.com/item?id=" .. tostring(hit.objectID)),
      snippet = snip,
    })
  end
  return out
end

return {
  name = "hackernews",
  homepage = "https://news.ycombinator.com",
  description = "Hacker News stories, via the Algolia search API.",
  max_results = 10,
  timeout = 5,
}