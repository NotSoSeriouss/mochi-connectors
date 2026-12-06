-- Packages connector.
-- Search: package registry APIs, free, no auth.
-- The ecosystem setting picks which registry is queried; every registry
-- returns its own relevance ranking and Mochi never re-sorts.

local function npm(query, page)
  local res = mochi.fetch("https://registry.npmjs.org/-/v1/search", {
    query = {
      text = query,
      size = "10",
      from = tostring((page - 1) * 10),
    },
  })
  if res.status ~= 200 then error("packages: npm http " .. res.status) end
  local out = {}
  for _, row in ipairs(res.json().objects or {}) do
    local pkg = row.package or {}
    table.insert(out, {
      title = pkg.name or "",
      url = "https://www.npmjs.com/package/" .. tostring(pkg.name or ""),
      snippet = pkg.description or "",
      extra = { version = tostring(pkg.version or "") },
    })
  end
  return out
end

local function crates(query, page)
  local res = mochi.fetch("https://crates.io/api/v1/crates", {
    query = { q = query, per_page = "10", page = tostring(page) },
  })
  if res.status ~= 200 then error("packages: crates http " .. res.status) end
  local out = {}
  for _, c in ipairs(res.json().crates or {}) do
    table.insert(out, {
      title = c.name or "",
      url = "https://crates.io/crates/" .. tostring(c.name or ""),
      snippet = c.description or "",
      extra = { version = tostring(c.max_version or "") },
    })
  end
  return out
end

local function packagist(query, page)
  local res = mochi.fetch("https://packagist.org/search.json", {
    query = { q = query },
  })
  if res.status ~= 200 then error("packages: packagist http " .. res.status) end
  local out = {}
  for _, p in ipairs(res.json().results or {}) do
    table.insert(out, {
      title = p.name or "",
      url = p.url or ("https://packagist.org/packages/" .. tostring(p.name or "")),
      snippet = p.description or "",
    })
  end
  return out
end

local function rubygems(query, page)
  local res = mochi.fetch("https://rubygems.org/api/v1/search.json", {
    query = { query = query },
  })
  if res.status ~= 200 then error("packages: rubygems http " .. res.status) end
  local out = {}
  for _, g in ipairs(res.json() or {}) do
    table.insert(out, {
      title = g.name or "",
      url = "https://rubygems.org/gems/" .. tostring(g.name or ""),
      snippet = g.info or "",
      extra = { version = tostring(g.version or "") },
    })
  end
  return out
end

local function maven(query, page)
  local res = mochi.fetch("https://search.maven.org/solrsearch/select", {
    query = { q = query, rows = "10", wt = "json" },
  })
  if res.status ~= 200 then error("packages: maven http " .. res.status) end
  local data = res.json()
  local docs = data.response and data.response.docs or {}
  local out = {}
  for _, d in ipairs(docs) do
    table.insert(out, {
      title = tostring(d.g or "") .. ":" .. tostring(d.a or ""),
      url = "https://mvnrepository.com/artifact/"
        .. tostring(d.g or "") .. "/" .. tostring(d.a or ""),
      snippet = "latest: " .. tostring(d.latestVersion or ""),
    })
  end
  return out
end

local function nuget(query, page)
  local res = mochi.fetch("https://azuresearch-usnc.nuget.org/query", {
    query = { q = query, take = "10" },
  })
  if res.status ~= 200 then error("packages: nuget http " .. res.status) end
  local out = {}
  for _, p in ipairs(res.json().data or {}) do
    table.insert(out, {
      title = p.id or "",
      url = "https://www.nuget.org/packages/" .. tostring(p.id or ""),
      snippet = p.description or p.summary or "",
    })
  end
  return out
end

local ecosystems = {
  npm = npm,
  crates = crates,
  packagist = packagist,
  rubygems = rubygems,
  maven = maven,
  nuget = nuget,
}

function search(query, page)
  page = page or 1
  local eco = mochi.config("ecosystem")
  if eco == "" then eco = "npm" end
  local fn = ecosystems[eco]
  if not fn then error("packages: unknown ecosystem " .. eco) end
  return fn(query, page)
end

return {
  name = "packages",
  homepage = "https://npmjs.com",
  description = "Packages from npm, crates.io, Packagist, RubyGems, Maven, NuGet.",
  max_results = 10,
  -- Only npm pages; the other registries ignore the page parameter, so
  -- paging on and repeating page 1 is worse than one shot.
  max_pages = 1,
  timeout = 10,
  settings = {
    {
      key = "ecosystem",
      label = "Registry",
      type = "options",
      values = { "npm", "crates", "packagist", "rubygems", "maven", "nuget" },
      default = "npm",
    },
  },
}