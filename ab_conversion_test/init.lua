-- ab-conversion-test: two-proportion z-test for an A/B test on conversion rate. Offline, no dependencies.
local M = { _VERSION = "1.0.0" }

-- erf by Abramowitz and Stegun 7.1.26 (absolute error below 1.5e-7)
local function erf(x)
  local s = x < 0 and -1 or 1
  x = math.abs(x)
  local t = 1 / (1 + 0.3275911 * x)
  local y = 1 - (((((1.061405429 * t - 1.453152027) * t) + 1.421413741) * t - 0.284496736) * t + 0.254829592) * t * math.exp(-x * x)
  return s * y
end

local function normal_cdf(z) return 0.5 * (1 + erf(z / math.sqrt(2))) end
M.normal_cdf = normal_cdf

local function count(v, name)
  if type(v) ~= "number" or v ~= v or v < 0 or v ~= math.floor(v) then error(name .. " must be a non-negative whole number", 3) end
  return v
end

-- test(visitors_a, conversions_a, visitors_b, conversions_b, alpha) ->
--   { rate_a, rate_b, lift, z, p, significant }
-- lift is (rate_b - rate_a) / rate_a. p is two-sided. alpha defaults to 0.05.
function M.test(na, ca, nb, cb, alpha)
  na = count(na, "visitors_a"); ca = count(ca, "conversions_a"); nb = count(nb, "visitors_b"); cb = count(cb, "conversions_b")
  alpha = alpha or 0.05
  if na == 0 or nb == 0 then error("each variant needs at least one visitor", 2) end
  if ca > na or cb > nb then error("conversions cannot exceed visitors", 2) end
  if not (alpha > 0 and alpha < 1) then error("alpha must be between 0 and 1", 2) end
  local pa, pb = ca / na, cb / nb
  local pool = (ca + cb) / (na + nb)
  local se = math.sqrt(pool * (1 - pool) * (1 / na + 1 / nb))
  local z = se == 0 and 0 or (pb - pa) / se
  local p = se == 0 and 1 or 2 * (1 - normal_cdf(math.abs(z)))
  return { rate_a = pa, rate_b = pb, lift = pa > 0 and (pb - pa) / pa or nil, z = z, p = p, significant = p < alpha }
end

function M.format(r)
  local lift = r.lift and string.format("%+.1f%%", r.lift * 100) or "n/a"
  return string.format("A %.2f%%, B %.2f%%, lift %s, z %.2f, p %.4f: %s", r.rate_a * 100, r.rate_b * 100, lift, r.z, r.p,
    r.significant and "significant" or "not significant")
end

return M
