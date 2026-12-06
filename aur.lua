-- AUR connector.
-- Search: the Arch User Repository RPC v5, free, no auth.
-- The RPC endpoint has no paging: one shot only.

function search(query, page)
  page = page or 1
  local res = mochi.fetch("https://aur.archlinux.org/rpc/", {
    query = { v = "5", type = "search", arg = query },
  })
  if res.status ~= 200 then error("aur: http " .. res.status) end
  local data = res.json()
  local out = {}
  for _, pkg in ipairs(data.results or {}) do
    if #out < 10 then
      table.insert(out, {
        title = pkg.Name or "",
        -- URLPath points at the cgit snapshot tarball; the package
        -- page is addressed by the (lowercase) package name.
        url = "https://aur.archlinux.org/packages/"
          .. string.lower(tostring(pkg.Name or "")),
        snippet = pkg.Description or "",
        extra = { version = tostring(pkg.Version or "") },
      })
    end
  end
  return out
end

return {
  name = "aur",
  homepage = "https://aur.archlinux.org",
  description = "Packages from the Arch User Repository.",
  max_results = 10,
  max_pages = 1,
  timeout = 10,
}