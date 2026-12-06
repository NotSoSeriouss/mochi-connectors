-- Wikidata connector.
-- Search: wbsearchentities on the Wikidata API, free, no auth.
-- The lang setting picks the language of the entity labels.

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
      limit = "10",
    },
  })
  if res.status ~= 200 then error("wikidata: http " .. res.status) end
  local data = res.json()
  local out = {}
  for _, hit in ipairs(data.search or {}) do
    table.insert(out, {
      title = hit.label or hit.title,
      url = "https://www.wikidata.org/wiki/" .. tostring(hit.id),
      snippet = hit.description or "",
    })
  end
  return out
end

return {
  name = "wikidata",
  homepage = "https://www.wikidata.org",
  description = "Entities from Wikidata, the free knowledge base.",
  max_results = 10,
  -- wbsearchentities has no page parameter: one shot only, or page 2
  -- would repeat page 1 verbatim.
  max_pages = 1,
  timeout = 5,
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