-- GitLab connector.
-- Search: public project search on the gitlab.com API.
-- Works unauthenticated for public projects.

function search(query, page)
  page = page or 1
  local res = mochi.fetch("https://gitlab.com/api/v4/projects", {
    query = {
      search = query,
      per_page = "10",
      page = tostring(page),
      -- The projects endpoint has no relevance order; recency is the
      -- default and puts zero-star personal repos on top. Star count is
      -- the source's own popularity signal, descending.
      order_by = "star_count",
    },
  })
  if res.status ~= 200 then error("gitlab: http " .. res.status) end
  local data = res.json()
  local out = {}
  for _, proj in ipairs(data or {}) do
    local snip = proj.description or ""
    snip = mochi.regex.replace(snip, "%s+", " ")
    if #snip > 200 then snip = snip:sub(1, 200) end
    table.insert(out, {
      title = proj.name_with_namespace or proj.path_with_namespace,
      url = proj.web_url,
      snippet = snip,
      extra = { stars = tostring(proj.star_count) },
    })
  end
  return out
end

return {
  name = "gitlab",
  homepage = "https://gitlab.com",
  description = "Public projects on GitLab.",
  max_results = 10,
  timeout = 5,
}