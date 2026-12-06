-- GitHub connector.
-- Search: repository search on the public GitHub API.
-- Unauthenticated search is rate limited to 10 requests/min; the optional
-- token setting raises that.

function search(query, page)
  page = page or 1
  local query_opts = { q = query, per_page = "10", page = tostring(page) }
  local headers = {}
  local token = mochi.config("token")
  if token ~= "" then headers["Authorization"] = "Bearer " .. token end
  local res = mochi.fetch("https://api.github.com/search/repositories", {
    query = query_opts,
    headers = headers,
  })
  if res.status == 403 then
    error("github: http 403, rate limited; add a token in the connector settings")
  end
  if res.status ~= 200 then error("github: http " .. res.status) end
  local data = res.json()
  local out = {}
  for _, repo in ipairs(data.items or {}) do
    table.insert(out, {
      title = repo.full_name,
      url = repo.html_url,
      snippet = repo.description or "",
      extra = {
        stars = tostring(repo.stargazers_count),
        language = repo.language or "-",
      },
    })
  end
  return out
end

return {
  name = "github",
  homepage = "https://github.com",
  description = "Repositories on GitHub.",
  max_results = 10,
  timeout = 5,
  settings = {
    {
      key = "token",
      label = "GitHub token (optional, raises the rate limit)",
      type = "password",
    },
  },
}