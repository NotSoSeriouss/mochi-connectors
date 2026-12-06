-- Hugging Face connector.
-- Search: the public Hugging Face API, free, no auth.
-- The type setting picks papers, models or datasets; each endpoint keeps
-- its own relevance ranking.

local function papers(query)
  local res = mochi.fetch("https://huggingface.co/api/papers/search", {
    query = { q = query, limit = "10" },
  })
  if res.status ~= 200 then error("huggingface: http " .. res.status) end
  local out = {}
  for _, row in ipairs(res.json() or {}) do
    local paper = row.paper or row
    local summary = tostring(paper.summary or "")
    if #summary > 300 then summary = summary:sub(1, 300) end
    table.insert(out, {
      title = paper.title or paper.id or "",
      url = "https://huggingface.co/papers/" .. tostring(paper.id or ""),
      snippet = summary,
      extra = { upvotes = tostring(paper.upvotes or "0") },
    })
  end
  return out
end

local function models(query)
  local res = mochi.fetch("https://huggingface.co/api/models", {
    query = { search = query, limit = "10" },
  })
  if res.status ~= 200 then error("huggingface: http " .. res.status) end
  local out = {}
  for _, m in ipairs(res.json() or {}) do
    table.insert(out, {
      title = m.id or "",
      url = "https://huggingface.co/" .. tostring(m.id or ""),
      snippet = "",
      extra = {
        likes = tostring(m.likes or "0"),
        downloads = tostring(m.downloads or "0"),
      },
    })
  end
  return out
end

local function datasets(query)
  local res = mochi.fetch("https://huggingface.co/api/datasets", {
    query = { search = query, limit = "10" },
  })
  if res.status ~= 200 then error("huggingface: http " .. res.status) end
  local out = {}
  for _, d in ipairs(res.json() or {}) do
    table.insert(out, {
      title = d.id or "",
      url = "https://huggingface.co/datasets/" .. tostring(d.id or ""),
      snippet = "",
      extra = {
        likes = tostring(d.likes or "0"),
        downloads = tostring(d.downloads or "0"),
      },
    })
  end
  return out
end

local kinds = { papers = papers, models = models, datasets = datasets }

function search(query, page)
  page = page or 1
  local kind = mochi.config("type")
  if kind == "" then kind = "papers" end
  local fn = kinds[kind]
  if not fn then error("huggingface: unknown type " .. kind) end
  return fn(query)
end

return {
  name = "huggingface",
  homepage = "https://huggingface.co",
  description = "AI papers, models and datasets from Hugging Face.",
  max_results = 10,
  -- None of the three endpoints pages: one shot only.
  max_pages = 1,
  timeout = 10,
  settings = {
    {
      key = "type",
      label = "Search in",
      type = "options",
      values = { "papers", "models", "datasets" },
      default = "papers",
    },
  },
}