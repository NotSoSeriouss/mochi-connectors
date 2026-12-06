-- Reddit connector.
-- Reddit answers 403 to anonymous JSON from datacenter IPs, so this
-- connector goes through OAuth client credentials: register a free app
-- at reddit.com/prefs/apps (type: installed app) and paste the id and
-- secret into the connector settings. Without them it fails with a clear
-- message instead of a silent 403.

function search(query, page)
  page = page or 1
  local id = mochi.config("client_id")
  local secret = mochi.config("client_secret")
  if id == "" or secret == "" then
    error("reddit: needs a client id and secret, see the connector settings")
  end
  local tok = mochi.fetch("https://www.reddit.com/api/v1/access_token", {
    method = "POST",
    headers = { ["Content-Type"] = "application/x-www-form-urlencoded" },
    body = "grant_type=client_credentials&client_id=" .. id .. "&client_secret=" .. secret,
  })
  if tok.status ~= 200 then
    error("reddit: token request failed, http " .. tok.status)
  end
  local access = tok.json().access_token
  if access == nil then error("reddit: no access token in the response") end
  local res = mochi.fetch("https://oauth.reddit.com/search", {
    query = { q = query, limit = "10", type = "link" },
    headers = { Authorization = "Bearer " .. access },
  })
  if res.status ~= 200 then error("reddit: http " .. res.status) end
  local data = res.json()
  local out = {}
  for _, child in ipairs((data.data or {}).children or {}) do
    local d = child.data or {}
    local snip = mochi.regex.replace(d.selftext or "", "%s+", " ")
    if #snip > 200 then snip = snip:sub(1, 200) end
    if snip == "" then
      snip = ("r/%s · %s points"):format(tostring(d.subreddit), tostring(d.score))
    end
    table.insert(out, {
      title = d.title,
      url = "https://www.reddit.com" .. tostring(d.permalink),
      snippet = snip,
      extra = { sub = "r/" .. tostring(d.subreddit) },
    })
  end
  return out
end

return {
  name = "reddit",
  homepage = "https://www.reddit.com",
  description = "Reddit posts, via OAuth.",
  max_results = 10,
  timeout = 5,
  settings = {
    {
      key = "client_id",
      label = "Reddit app client id",
      type = "text",
    },
    {
      key = "client_secret",
      label = "Reddit app client secret",
      type = "password",
    },
  },
}