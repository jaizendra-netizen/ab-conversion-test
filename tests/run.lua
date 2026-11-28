package.path = "./?.lua;./?/init.lua;" .. package.path
local m = require("ab_conversion_test")
local fail = 0
local function check(name, ok) print((ok and "ok   " or "FAIL ") .. name); if not ok then fail = fail + 1 end end
local function near(a, b, e) return math.abs(a - b) < (e or 1e-6) end
check("normal cdf at 0", near(m.normal_cdf(0), 0.5))
check("normal cdf at 1.96", near(m.normal_cdf(1.96), 0.975, 1e-4))
local r = m.test(5000, 200, 5000, 245)
check("rates", near(r.rate_a, 0.04) and near(r.rate_b, 0.049))
check("lift", near(r.lift, 0.225))
check("z score", near(r.z, 2.1820, 1e-3))
check("p value", near(r.p, 0.0291, 1e-3))
check("significant at 0.05", r.significant)
check("not significant at 0.01", not m.test(5000, 200, 5000, 245, 0.01).significant)
check("identical variants", near(m.test(1000, 50, 1000, 50).p, 1) and not m.test(1000, 50, 1000, 50).significant)
check("zero conversions both", m.test(100, 0, 100, 0).p == 1)
check("zero baseline has no lift", m.test(100, 0, 100, 5).lift == nil)
check("conversions above visitors rejected", not pcall(m.test, 10, 11, 10, 1))
check("zero visitors rejected", not pcall(m.test, 0, 0, 10, 1))
check("fractional counts rejected", not pcall(m.test, 10.5, 1, 10, 1))
check("format", m.format(r) == "A 4.00%, B 4.90%, lift +22.5%, z 2.18, p 0.0291: significant")
os.exit(fail)
