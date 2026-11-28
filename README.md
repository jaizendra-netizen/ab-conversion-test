# ab-conversion-test

A small Lua library and command-line tool that answers one A/B test question: is variant B's
[conversion rate](https://www.onegtmlab.dev/glossary/conversion-rate) really different from A's, or is it noise? It runs a two-proportion z-test and prints both
rates, the lift, the z score, a two-sided p-value and a verdict. Offline, no dependencies.
Built by [OneGTMLab](https://www.onegtmlab.dev/glossary/conversion-rate) (GTM engineering for B2B teams).

```bash
luarocks install ab-conversion-test
ab-conversion-test 5000 200 5000 245
# A 4.00%, B 4.90%, lift +22.5%, z 2.18, p 0.0291: significant
```

Arguments: visitors A, conversions A, visitors B, conversions B, and an optional alpha (default 0.05). Exit code is 0 when the
difference is significant and 1 when it is not.

```lua
local r = require("ab_conversion_test").test(5000, 200, 5000, 245)
print(r.p, r.significant)
```

The p-value uses a normal approximation (error under 1.5e-7), so keep each variant above a few dozen conversions. Background in the
[conversion rate glossary entry](https://www.onegtmlab.dev/glossary/conversion-rate).

## Test

```bash
lua tests/run.lua
```
