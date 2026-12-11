-- Websites connector.
-- Search: Wikidata entity search (name, description, aliases), then keep
-- only the hits that carry an official site URL (P856). Entity search
-- already matches on name and description, so no local index is needed;
-- a query like "netflix" returns the Netflix card with its site URL.

function search(query, page)
  page = page or 1
  local lang = mochi.config("lang")
  if lang == "" then lang = "en" end
  local res = mochi.fetch("https://www.wikidata.org/w/api.php", {
    query = {
      action = "wbsearchentities",
      search = query,
      language = lang,
      format = "json",
      limit = "20",
    },
  })
  if res.status ~= 200 then error("sites: wikidata http " .. res.status) end
  local hits = res.json().search or {}
  local ids = {}
  for _, hit in ipairs(hits) do
    table.insert(ids, hit.id)
  end
  if #ids == 0 then
    return {}
  end
  -- One batched claim fetch for every hit: the site URL lives on the
  -- entity, not in the search payload.
  local res2 = mochi.fetch("https://www.wikidata.org/w/api.php", {
    query = {
      action = "wbgetentities",
      ids = table.concat(ids, "|"),
      format = "json",
      props = "claims",
    },
  })
  if res2.status ~= 200 then error("sites: wikidata http " .. res2.status) end
  local entities = res2.json().entities or {}
  local out = {}
  for _, hit in ipairs(hits) do
    local ent = entities[hit.id]
    local claims = ent and ent.claims or nil
    local site = ""
    local urls = claims and claims.P856
    if urls and urls[1] then
      site = urls[1].mainsnak.datavalue.value or ""
    end
    if site ~= "" then
      table.insert(out, {
        title = hit.label or hit.title,
        url = site,
        snippet = hit.description or "",
      })
    end
  end
  return out
end

return {
  name = "sites",
  homepage = "https://www.wikidata.org",
  description = "Websites found by name or description, via Wikidata.",
  max_results = 10,
  -- wbsearchentities has no page parameter: one shot only, or page 2
  -- would repeat page 1 verbatim.
  max_pages = 1,
  timeout = 8,
  -- The two requests (search + batched claims) are one logical operation;
  -- the global per-(connector, host) window would gap them 3s for nothing.
  rate = 0,
  settings = {
    {
      key = "lang",
      label = "Language",
      type = "options",
      values = { "en", "it", "de", "fr", "es" },
      default = "en",
    },
  },
}