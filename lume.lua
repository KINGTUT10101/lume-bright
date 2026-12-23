--
-- lume
--
-- Copyright (c) 2020 rxi
--
-- Permission is hereby granted, free of charge, to any person obtaining a copy of
-- this software and associated documentation files (the "Software"), to deal in
-- the Software without restriction, including without limitation the rights to
-- use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies
-- of the Software, and to permit persons to whom the Software is furnished to do
-- so, subject to the following conditions:
--
-- The above copyright notice and this permission notice shall be included in all
-- copies or substantial portions of the Software.
--
-- THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
-- IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
-- FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
-- AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
-- LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
-- OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
-- SOFTWARE.
--

---@class lume
---@field _version string Library version.
local lume = { _version = "2.4.0" }

local pairs, ipairs = pairs, ipairs
local type, assert, unpack = type, assert, unpack or table.unpack
local tostring, tonumber = tostring, tonumber
local math_floor = math.floor
local math_ceil = math.ceil
local math_atan2 = math.atan2 or math.atan
local math_sqrt = math.sqrt
local math_abs = math.abs

local ok = pcall(require, "table.clear")
if not ok then
    table.clear = function(t)
        for k in next, t do
            rawset(t, k, nil)
        end
    end
end


local noop = function()
end

local identity = function(x)
  return x
end

local patternescape = function(str)
  return str:gsub("[%(%)%.%%%+%-%*%?%[%]%^%$]", "%%%1")
end

local absindex = function(len, i)
  return i < 0 and (len + i + 1) or i
end

local iscallable = function(x)
  if type(x) == "function" then return true end
  local mt = getmetatable(x)
  return mt and mt.__call ~= nil
end

local getiter = function(x)
  if lume.isarray(x) then
    return ipairs
  elseif type(x) == "table" then
    return pairs
  end
  error("expected table", 3)
end

local iteratee = function(x)
  if x == nil then return identity end
  if iscallable(x) then return x end
  if type(x) == "table" then
    return function(z)
      for k, v in pairs(x) do
        if z[k] ~= v then return false end
      end
      return true
    end
  end
  return function(z) return z[x] end
end


---Maps a value from one numeric range to another.
---@param input number Value to remap.
---@param inMin number Lower bound of the input range.
---@param inMax number Upper bound of the input range.
---@param outMin number Lower bound of the output range.
---@param outMax number Upper bound of the output range.
---@return number remappedValue The value mapped to the output range.
function lume.maptoscale(input, inMin, inMax, outMin, outMax)
  return (input - inMin) * (outMax - outMin) / (inMax - inMin) + outMin
end


---Cycles a value through a numeric range.
---@param value number Current value in the range.
---@param amount number Amount to add before wrapping.
---@param min number Lower bound, or upper bound when max is omitted.
---@param max? number Optional upper bound; defaults to min with a lower bound of 1.
---@return number cycledValue Value wrapped into the inclusive range.
function lume.cycle(value, amount, min, max)
  if max == nil then
    max = min
    min = 1
  end

  return (value - min + amount) % (max - min + 1) + min
end


---Restricts a number to the inclusive range between min and max.
---@param x number Number to clamp.
---@param min number Lower bound.
---@param max number Upper bound.
---@return number clampedValue The bounded number.
function lume.clamp(x, min, max)
  return x < min and min or (x > max and max or x)
end


---Rounds a number to the nearest integer or increment.
---@param x number Number to round.
---@param increment? number Optional rounding step.
---@return number roundedValue The rounded number.
function lume.round(x, increment)
  if increment then return lume.round(x / increment) * increment end
  return x >= 0 and math_floor(x + .5) or math_ceil(x - .5)
end


---Returns the sign of a number, treating zero as positive.
---@param x number Number to inspect.
---@return integer sign -1 for negative numbers; otherwise 1.
function lume.sign(x)
  return x < 0 and -1 or 1
end


---Linearly interpolates between two numbers with a clamped amount.
---@param a number Starting value.
---@param b number Ending value.
---@param amount number Interpolation amount, clamped to 0 through 1.
---@return number value Interpolated value.
function lume.lerp(a, b, amount)
  return a + (b - a) * lume.clamp(amount, 0, 1)
end


---Smoothly interpolates between two numbers using cubic easing.
---@param a number Starting value.
---@param b number Ending value.
---@param amount number Interpolation amount, clamped to 0 through 1.
---@return number value Smoothed interpolated value.
function lume.smooth(a, b, amount)
  local t = lume.clamp(amount, 0, 1)
  local m = t * t * (3 - 2 * t)
  return a + (b - a) * m
end


---Maps a number to a repeating triangular range from 0 to 1.
---@param x number Input value.
---@return number value Ping-pong value in the range 0 through 1.
function lume.pingpong(x)
  return 1 - math_abs(1 - x % 2)
end


---Calculates the distance between two points.
---@param x1 number X coordinate of the first point.
---@param y1 number Y coordinate of the first point.
---@param x2 number X coordinate of the second point.
---@param y2 number Y coordinate of the second point.
---@param squared? boolean If true, return squared distance without a square root.
---@return number distance Distance, or squared distance when requested.
function lume.distance(x1, y1, x2, y2, squared)
  local dx = x1 - x2
  local dy = y1 - y2
  local s = dx * dx + dy * dy
  return squared and s or math_sqrt(s)
end


---Calculates the angle from the first point to the second point.
---@param x1 number X coordinate of the first point.
---@param y1 number Y coordinate of the first point.
---@param x2 number X coordinate of the second point.
---@param y2 number Y coordinate of the second point.
---@return number angle Angle in radians.
function lume.angle(x1, y1, x2, y2)
  return math_atan2(y2 - y1, x2 - x1)
end


---Creates a two-dimensional vector from an angle and magnitude.
---@param angle number Direction in radians.
---@param magnitude number Vector length.
---@return number x Horizontal component.
---@return number y Vertical component.
function lume.vector(angle, magnitude)
  return math.cos(angle) * magnitude, math.sin(angle) * magnitude
end


---Returns a random number in the specified range, defaulting to 0 through 1.
---@param a? number Lower bound, or upper bound when b is omitted.
---@param b? number Optional upper bound.
---@return number value Random number in the selected range.
function lume.random(a, b)
  if not a then a, b = 0, 1 end
  if not b then b = 0 end
  return a + math.random() * (b - a)
end


---Returns a randomly selected value from an array.
---@generic T
---@param t T[] Array to choose from; must not be empty.
---@return T value Selected array value.
function lume.randomchoice(t)
  return t[math.random(#t)]
end


---Selects a key randomly, weighted by its associated non-negative value.
---@generic T
---@param t table<T, number> Map of choices to weights; weights cannot all be zero.
---@return T choice Selected key.
function lume.weightedchoice(t)
  local sum = 0
  for _, v in pairs(t) do
    assert(v >= 0, "weight value less than zero")
    sum = sum + v
  end
  assert(sum ~= 0, "all weights are zero")
  local rnd = lume.random(sum)
  for k, v in pairs(t) do
    if rnd < v then return k end
    rnd = rnd - v
  end
end


---Checks whether a value is a table with a non-nil first element.
---@param x any Value to test.
---@return boolean isArray True when x is treated as an array.
function lume.isarray(x)
  return type(x) == "table" and x[1] ~= nil
end


---Appends values to a table and returns the appended values.
---@param t table Table to append values to.
---@param ... any Values to append in argument order.
---@return any ... The supplied values.
function lume.push(t, ...)
  local n = select("#", ...)
  for i = 1, n do
    t[#t + 1] = select(i, ...)
  end
  return ...
end


---Removes the first matching value from a table and returns that value.
---@generic T
---@param t table Table to search and modify.
---@param x T Value to remove.
---@return T value The requested value, whether or not it was present.
function lume.remove(t, x)
  local iter = getiter(t)
  for i, v in iter(t) do
    if v == x then
      if lume.isarray(t) then
        table.remove(t, i)
        break
      else
        t[i] = nil
        break
      end
    end
  end
  return x
end


---Removes all entries from a table and returns the same table.
---@generic T: table
---@param t T Table to empty.
---@return T table The emptied table.
function lume.clear(t)
  table.clear (t)
  return t
end


---Copies fields from source tables into a destination table.
---@generic T: table
---@param t T Destination table to modify.
---@param ... table|nil Source tables, applied from left to right.
---@return T table The modified destination table.
function lume.extend(t, ...)
  for i = 1, select("#", ...) do
    local x = select(i, ...)
    if x then
      for k, v in pairs(x) do
        t[k] = v
      end
    end
  end
  return t
end


---Converts a table into an array of key-value pair tables.
---@param t table<any, any> Table whose entries will be listed.
---@return table<number, table> Array of two-element tables containing each key and value.
function lume.listpairs(t)
  local rtn = {}
  for k, v in pairs(t) do
    rtn[#rtn + 1] = {k, v}
  end
  return rtn
end


---Returns a shuffled copy of an array.
---@generic T
---@param t T[] Array to shuffle.
---@return T[] shuffledArray Shuffled copy of the input array.
function lume.shuffle(t)
  local rtn = {}
  for i = 1, #t do
    local r = math.random(i)
    if r ~= i then
      rtn[i] = rtn[r]
    end
    rtn[r] = t[i]
  end
  return rtn
end


---Returns a sorted copy of an array.
---@generic T
---@param t T[] Array to sort.
---@param comp? function|string Comparator function or field name used for sorting.
---@return T[] sortedArray Sorted copy of the input array.
function lume.sort(t, comp)
  local rtn = lume.clone(t)
  if comp then
    if type(comp) == "string" then
      table.sort(rtn, function(a, b) return a[comp] < b[comp] end)
    else
      table.sort(rtn, comp)
    end
  else
    table.sort(rtn)
  end
  return rtn
end


---Collects values from an iterator into an array.
---@param ... any Iterator function and its optional state and control values.
---@return any[] values Array of values yielded by the iterator.
function lume.array(...)
  local t = {}
  for x in ... do t[#t + 1] = x end
  return t
end


---Calls a function or named method for each value in a table.
---@param t table Table or array to iterate.
---@param fn function|string Callback function or method name to invoke.
---@param ... any Additional arguments passed to each callback.
---@return table t The original table.
function lume.each(t, fn, ...)
  local iter = getiter(t)
  if type(fn) == "string" then
    for _, v in iter(t) do v[fn](v, ...) end
  else
    for _, v in iter(t) do fn(v, ...) end
  end
  return t
end


---Transforms each value in a table and preserves its key.
---@param t table Table or array to map.
---@param fn function|string|table|nil Iteratees may be a function, key name, match table, or nil.
---@return table mappedTable Table containing transformed values under the original keys.
function lume.map(t, fn)
  fn = iteratee(fn)
  local iter = getiter(t)
  local rtn = {}
  for k, v in iter(t) do rtn[k] = fn(v) end
  return rtn
end


---Returns true when every value matches the supplied iteratee.
---@param t table Table or array to inspect.
---@param fn? function|string|table Optional iteratee; defaults to each value itself.
---@return boolean result True when all values pass.
function lume.all(t, fn)
  fn = iteratee(fn)
  local iter = getiter(t)
  for _, v in iter(t) do
    if not fn(v) then return false end
  end
  return true
end


---Returns true when at least one value matches the supplied iteratee.
---@param t table Table or array to inspect.
---@param fn? function|string|table Optional iteratee; defaults to each value itself.
---@return boolean result True when any value passes.
function lume.any(t, fn)
  fn = iteratee(fn)
  local iter = getiter(t)
  for _, v in iter(t) do
    if fn(v) then return true end
  end
  return false
end


---Reduces a table to one value by combining values from left to right.
---@generic T
---@param t table Table or array of values to reduce.
---@param fn fun(accumulator: T, value: T): T Function combining the accumulator and each value.
---@param first? T Optional initial accumulator value.
---@return T result Reduced value.
function lume.reduce(t, fn, first)
  local started = first ~= nil
  local acc = first
  local iter = getiter(t)
  for _, v in iter(t) do
    if started then
      acc = fn(acc, v)
    else
      acc = v
      started = true
    end
  end
  assert(started, "reduce of an empty table with no first value")
  return acc
end


---Returns an array with duplicate values removed.
---@generic T
---@param t T[] Array to deduplicate.
---@return T[] uniqueArray Array containing one copy of each value.
function lume.unique(t)
  local rtn = {}
  for k in pairs(lume.invert(t)) do
    rtn[#rtn + 1] = k
  end
  return rtn
end


---Returns values that pass an iteratee.
---@param t table Table or array to filter.
---@param fn? function|string|table Optional iteratee; defaults to each value itself.
---@param retainkeys? boolean If true, preserve original keys instead of creating an array.
---@return table filteredTable Values that pass the iteratee.
function lume.filter(t, fn, retainkeys)
  fn = iteratee(fn)
  local iter = getiter(t)
  local rtn = {}
  if retainkeys then
    for k, v in iter(t) do
      if fn(v) then rtn[k] = v end
    end
  else
    for _, v in iter(t) do
      if fn(v) then rtn[#rtn + 1] = v end
    end
  end
  return rtn
end


---Returns values that do not pass an iteratee.
---@param t table Table or array to filter.
---@param fn? function|string|table Optional iteratee; defaults to each value itself.
---@param retainkeys? boolean If true, preserve original keys instead of creating an array.
---@return table rejectedTable Values that fail the iteratee.
function lume.reject(t, fn, retainkeys)
  fn = iteratee(fn)
  local iter = getiter(t)
  local rtn = {}
  if retainkeys then
    for k, v in iter(t) do
      if not fn(v) then rtn[k] = v end
    end
  else
    for _, v in iter(t) do
      if not fn(v) then rtn[#rtn + 1] = v end
    end
  end
  return rtn
end


---Merges tables into a new table, with later values replacing earlier ones.
---@param ... table Tables to merge.
---@return table mergedTable New table containing the merged fields.
function lume.merge(...)
  local rtn = {}
  for i = 1, select("#", ...) do
    local t = select(i, ...)
    local iter = getiter(t)
    for k, v in iter(t) do
      rtn[k] = v
    end
  end
  return rtn
end


---Concatenates arrays into a new array.
---@generic T
---@param ... T[]|nil Arrays to concatenate; nil arguments are ignored.
---@return T[] concatenatedArray New array containing the input values in order.
function lume.concat(...)
  local rtn = {}
  for i = 1, select("#", ...) do
    local t = select(i, ...)
    if t ~= nil then
      local iter = getiter(t)
      for _, v in iter(t) do
        rtn[#rtn + 1] = v
      end
    end
  end
  return rtn
end


---Finds the key of the first matching value in a table.
---@param t table Table or array to search.
---@param value any Value to find.
---@return any key Matching key, or nil when the value is absent.
function lume.find(t, value)
  local iter = getiter(t)
  for k, v in iter(t) do
    if v == value then return k end
  end
  return nil
end


---Returns the first value that passes an iteratee and its key.
---@param t table Table or array to search.
---@param fn function|string|table|nil Iteratee used to test each value.
---@return any value First matching value, or nil when none matches.
---@return any key Key of the matching value, or nil when none matches.
function lume.match(t, fn)
  fn = iteratee(fn)
  local iter = getiter(t)
  for k, v in iter(t) do
    if fn(v) then return v, k end
  end
  return nil
end


---Counts table entries, optionally counting only values that pass an iteratee.
---@param t table Table or array to count.
---@param fn? function|string|table Optional iteratee used to select values to count.
---@return integer count Number of entries or matching values.
function lume.count(t, fn)
  local count = 0
  if fn then
    fn = iteratee(fn)
    for _, v in pairs(t) do
      if fn(v) then count = count + 1 end
    end
  else
    for _ in pairs(t) do count = count + 1 end
  end
  return count
end


---Returns a copy of an array slice using Lua-style indices.
---@generic T
---@param t T[] Array to slice.
---@param i? integer First index; negative indices count from the end.
---@param j? integer Last index; negative indices count from the end.
---@return T[] sliceArray Copy of the selected elements.
function lume.slice(t, i, j)
  i = i and absindex(#t, i) or 1
  j = j and absindex(#t, j) or #t
  local rtn = {}
  for x = i < 1 and 1 or i, j > #t and #t or j do
    rtn[#rtn + 1] = t[x]
  end
  return rtn
end


---Returns the first value, or a copy of the first n values.
---@generic T
---@param t T[] Array to read from.
---@param n? integer Optional number of leading values to return as an array.
---@return T|T[]|nil value First value, selected prefix, or nil for an empty array.
function lume.first(t, n)
  if not n then return t[1] end
  return lume.slice(t, 1, n)
end


---Returns the last value, or a copy of the last n values.
---@generic T
---@param t T[] Array to read from.
---@param n? integer Optional number of trailing values to return as an array.
---@return T|T[]|nil value Last value, selected suffix, or nil for an empty array.
function lume.last(t, n)
  if not n then return t[#t] end
  return lume.slice(t, -n, -1)
end


---Creates a table with each input value used as a key and key as its value.
---@generic K, V
---@param t table<K, V> Table to invert.
---@return table<V, K> invertedTable Table mapping original values to keys.
function lume.invert(t)
  local rtn = {}
  for k, v in pairs(t) do rtn[v] = k end
  return rtn
end


---Copies selected keys and their values into a new table.
---@param t table Table to select values from.
---@param ... any Keys to include in the result.
---@return table pickedTable New table containing the selected keys.
function lume.pick(t, ...)
  local rtn = {}
  for i = 1, select("#", ...) do
    local k = select(i, ...)
    rtn[k] = t[k]
  end
  return rtn
end


---Returns an array containing the keys of a table.
---@param t table Table whose keys to collect.
---@return any[] keys Array of table keys.
function lume.keys(t)
  local rtn = {}
  local iter = getiter(t)
  for k in iter(t) do rtn[#rtn + 1] = k end
  return rtn
end


---Creates a shallow copy of a table.
---@generic T: table
---@param t T Table to copy.
---@return T copy Shallow copy with the same keys and values.
function lume.clone(t)
  local rtn = {}
  for k, v in pairs(t) do rtn[k] = v end
  return rtn
end


---Creates a function that prepends fixed arguments to each call.
---@param fn function Function to wrap.
---@param ... any Arguments to pass before arguments supplied to the wrapper.
---@return function wrapper Function that invokes fn with the combined arguments.
function lume.fn(fn, ...)
  assert(iscallable(fn), "expected a function as the first argument")
  local args = { ... }
  return function(...)
    local a = lume.concat(args, { ... })
    return fn(unpack(a))
  end
end


---Creates a wrapper that invokes a function only on its first call.
---@param fn function Function to invoke once.
---@param ... any Arguments prepended to arguments supplied on the first call.
---@return function wrapper Function that becomes a no-op after its first call.
function lume.once(fn, ...)
  local f = lume.fn(fn, ...)
  local done = false
  return function(...)
    if done then return end
    done = true
    return f(...)
  end
end


local memoize_fnkey = {}
local memoize_nil = {}

---Creates a function that caches results for each set of arguments.
---@param fn function Function whose results should be cached.
---@return function memoized Function that returns cached results for repeated arguments.
function lume.memoize(fn)
  local cache = {}
  return function(...)
    local c = cache
    for i = 1, select("#", ...) do
      local a = select(i, ...) or memoize_nil
      c[a] = c[a] or {}
      c = c[a]
    end
    c[memoize_fnkey] = c[memoize_fnkey] or {fn(...)}
    return unpack(c[memoize_fnkey])
  end
end


---Creates a function that invokes each supplied function in order.
---@param ... function|nil Functions to invoke; nil entries are skipped.
---@return function combined Function that forwards its arguments to each function.
function lume.combine(...)
  local n = select('#', ...)
  if n == 0 then return noop end
  if n == 1 then
    local fn = select(1, ...)
    if not fn then return noop end
    assert(iscallable(fn), "expected a function or nil")
    return fn
  end
  local funcs = {}
  for i = 1, n do
    local fn = select(i, ...)
    if fn ~= nil then
      assert(iscallable(fn), "expected a function or nil")
      funcs[#funcs + 1] = fn
    end
  end
  return function(...)
    for _, f in ipairs(funcs) do f(...) end
  end
end


---Calls a function when it is not nil and returns its results.
---@param fn? function Function to invoke, if present.
---@param ... any Arguments passed to fn.
---@return any ... Values returned by fn, or no values when fn is nil.
function lume.call(fn, ...)
  if fn then
    return fn(...)
  end
end


---Measures a function's execution time and returns its results.
---@param fn function Function to time.
---@param ... any Arguments passed to fn.
---@return number elapsed Elapsed CPU time in seconds.
---@return any ... Values returned by fn.
function lume.time(fn, ...)
  local start = os.clock()
  local rtn = {fn(...)}
  return (os.clock() - start), unpack(rtn)
end


local lambda_cache = {}

---Compiles and caches a string expression as a function.
---@param str string Lambda expression in the form "args -> expression".
---@return function lambda Compiled function.
function lume.lambda(str)
  if not lambda_cache[str] then
    local args, body = str:match([[^([%w,_ ]-)%->(.-)$]])
    assert(args and body, "bad string lambda")
    local s = "return function(" .. args .. ")\nreturn " .. body .. "\nend"
    lambda_cache[str] = lume.dostring(s)
  end
  return lambda_cache[str]
end


local serialize

local serialize_map = {
  [ "boolean" ] = tostring,
  [ "nil"     ] = tostring,
  [ "string"  ] = function(v) return string.format("%q", v) end,
  [ "number"  ] = function(v)
    if      v ~=  v     then return  "0/0"      --  nan
    elseif  v ==  1 / 0 then return  "1/0"      --  inf
    elseif  v == -1 / 0 then return "-1/0" end  -- -inf
    return tostring(v)
  end,
  [ "table"   ] = function(t, stk)
    stk = stk or {}
    if stk[t] then error("circular reference") end
    local rtn = {}
    stk[t] = true
    for k, v in pairs(t) do
      rtn[#rtn + 1] = "[" .. serialize(k, stk) .. "]=" .. serialize(v, stk)
    end
    stk[t] = nil
    return "{" .. table.concat(rtn, ",") .. "}"
  end
}

setmetatable(serialize_map, {
  __index = function(_, k) error("unsupported serialize type: " .. k) end
})

serialize = function(x, stk)
  return serialize_map[type(x)](x, stk)
end

---Serializes a supported Lua value into Lua source text.
---@param x any Boolean, number, string, or table to serialize.
---@return string serialized Lua source representation of x.
function lume.serialize(x)
  return serialize(x)
end


---Evaluates serialized Lua source and returns the resulting value.
---@param str string Lua source string to evaluate; do not use untrusted input.
---@return any value Value produced by the source string.
function lume.deserialize(str)
  return lume.dostring("return " .. str)
end


---Splits a string into words or by a literal separator.
---@param str string String to split.
---@param sep? string Optional literal separator; consecutive separators create empty fields.
---@return string[] parts Array of resulting substrings.
function lume.split(str, sep)
  if not sep then
    return lume.array(str:gmatch("([%S]+)"))
  else
    assert(sep ~= "", "empty separator")
    local psep = patternescape(sep)
    return lume.array((str..sep):gmatch("(.-)("..psep..")"))
  end
end


---Trims whitespace or specified characters from both ends of a string.
---@param str string String to trim.
---@param chars? string Optional set of literal characters to trim instead of whitespace.
---@return string trimmed Trimmed string.
function lume.trim(str, chars)
  if not chars then return str:match("^[%s]*(.-)[%s]*$") end
  chars = patternescape(chars)
  return str:match("^[" .. chars .. "]*(.-)[" .. chars .. "]*$")
end


---Wraps text into lines using a character limit or a custom line predicate.
---@param str string Text to wrap.
---@param limit? integer|fun(line: string): boolean Maximum line width or predicate indicating a line is too long.
---@return string wrapped Text with line breaks inserted.
function lume.wordwrap(str, limit)
  limit = limit or 72
  local check
  if type(limit) == "number" then
    check = function(s) return #s >= limit end
  else
    check = limit
  end
  local rtn = {}
  local line = ""
  for word, spaces in str:gmatch("(%S+)(%s*)") do
    local s = line .. word
    if check(s) then
      table.insert(rtn, line .. "\n")
      line = word
    else
      line = s
    end
    for c in spaces:gmatch(".") do
      if c == "\n" then
        table.insert(rtn, line .. "\n")
        line = ""
      else
        line = line .. c
      end
    end
  end
  table.insert(rtn, line)
  return table.concat(rtn)
end


---Replaces brace-delimited placeholders with values from a table.
---@param str string Format string containing placeholders.
---@param vars? table Values indexed by placeholder names or numeric keys.
---@return string formatted String with placeholders replaced.
function lume.format(str, vars)
  if not vars then return str end
  local f = function(x)
    return tostring(vars[x] or vars[tonumber(x)] or "{" .. x .. "}")
  end
  return (str:gsub("{(.-)}", f))
end


---Prints the caller's source location followed by the supplied values.
---@param ... any Values to display.
---@return nil No values are returned.
function lume.trace(...)
  local info = debug.getinfo(2, "Sl")
  local t = { info.short_src .. ":" .. info.currentline .. ":" }
  for i = 1, select("#", ...) do
    local x = select(i, ...)
    if type(x) == "number" then
      x = string.format("%g", lume.round(x, .01))
    end
    t[#t + 1] = tostring(x)
  end
  print(table.concat(t, " "))
end


---Loads and executes a Lua source string.
---@param str string Lua source code to execute.
---@return any ... Values returned by the executed chunk.
function lume.dostring(str)
  return assert((loadstring or load)(str))()
end


---Generates a random version 4 UUID string.
---@return string uuid UUID in canonical hyphenated form.
function lume.uuid()
  local fn = function(x)
    local r = math.random(16) - 1
    r = (x == "x") and (r + 1) or (r % 4) + 9
    return ("0123456789abcdef"):sub(r, r)
  end
  return (("xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx"):gsub("[xy]", fn))
end


---Reloads a required module while updating existing tables in place.
---@param modname string Name used to require the module.
---@return table|nil oldModule Previously loaded module, or nil if loading failed.
---@return string|nil errorMessage Error message when reloading fails.
function lume.hotswap(modname)
  local oldglobal = lume.clone(_G)
  local updated = {}
  local function update(old, new)
    if updated[old] then return end
    updated[old] = true
    local oldmt, newmt = getmetatable(old), getmetatable(new)
    if oldmt and newmt then update(oldmt, newmt) end
    for k, v in pairs(new) do
      if type(v) == "table" then update(old[k], v) else old[k] = v end
    end
  end
  local err = nil
  local function onerror(e)
    for k in pairs(_G) do _G[k] = oldglobal[k] end
    err = lume.trim(e)
  end
  local ok, oldmod = pcall(require, modname)
  oldmod = ok and oldmod or nil
  xpcall(function()
    package.loaded[modname] = nil
    local newmod = require(modname)
    if type(oldmod) == "table" then update(oldmod, newmod) end
    for k, v in pairs(oldglobal) do
      if v ~= _G[k] and type(v) == "table" then
        update(v, _G[k])
        _G[k] = v
      end
    end
  end, onerror)
  package.loaded[modname] = oldmod
  if err then return nil, err end
  return oldmod
end


local ripairs_iter = function(t, i)
  i = i - 1
  local v = t[i]
  if v ~= nil then
    return i, v
  end
end

---Returns an iterator that traverses an array from last to first.
---@generic T
---@param t T[] Array to iterate in reverse.
---@return fun(t: T[], i: integer): integer, T iterator Reverse iterator function.
---@return T[] state Iterator state, equal to t.
---@return integer initialControl Initial iterator control value.
function lume.ripairs(t)
  return ripairs_iter, t, (#t + 1)
end


---Parses a hex or CSS-style RGB(A) color string into channels.
---@param str string Color in #RRGGBB, rgb(), or rgba() form.
---@param mul? number Multiplier applied to each returned channel; defaults to 1.
---@return number red Red channel.
---@return number green Green channel.
---@return number blue Blue channel.
---@return number alpha Alpha channel.
function lume.color(str, mul)
  mul = mul or 1
  local r, g, b, a
  r, g, b = str:match("#(%x%x)(%x%x)(%x%x)")
  if r then
    r = tonumber(r, 16) / 0xff
    g = tonumber(g, 16) / 0xff
    b = tonumber(b, 16) / 0xff
    a = 1
  elseif str:match("rgba?%s*%([%d%s%.,]+%)") then
    local f = str:gmatch("[%d.]+")
    r = (f() or 0) / 0xff
    g = (f() or 0) / 0xff
    b = (f() or 0) / 0xff
    a = f() or 1
  else
    error(("bad color string '%s'"):format(str))
  end
  return r * mul, g * mul, b * mul, a * mul
end

---Converts an array-style RGB(A) table to keyed channels.
---@param tbl number[] Channels in red, green, blue, and optional alpha order.
---@return {r: number, g: number, b: number, a: number|nil} color Channels keyed by r, g, b, and optional a.
function lume.rgbKeyed(tbl)
  return {
    r = tbl[1],
    g = tbl[2],
    b = tbl[3],
    a = tbl[4],
  }
end

---Scales normalized RGB(A) channels to 0-255 integers.
---@param tbl number[] Normalized channels in red, green, blue, and optional alpha order.
---@return integer[] channels Scaled channel values; alpha is nil when omitted.
function lume.rgbScaledToInt(tbl)
  local r = math.floor(tbl[1] * 255)
  local g = math.floor(tbl[2] * 255)
  local b = math.floor(tbl[3] * 255)
  local a = nil

  if tbl[4] ~= nil then
    a = math.floor(tbl[4] * 255)
  end

  return {r, g, b, a}
end

---Converts normalized RGB channels to a luminance value.
---@param tbl number[] Normalized red, green, and blue channels.
---@return number luminance Weighted Y luminance value.
function lume.rgbToYIQ(tbl)
  local r = tbl[1]
  local g = tbl[2]
  local b = tbl[3]

  local yiq = r * 0.299 + g * 0.587 + b * 0.114

  return yiq
end

---Returns black or white RGB(A) based on perceived luminance.
---@param tbl number[] Normalized RGB color used to choose contrast.
---@return number[] color Opaque black for light input or opaque white for dark input.
function lume.rgbBinaryContrast(tbl)
  local yiq = lume.rgbToYIQ (tbl)

  if yiq >= 0.5 then
    return {0, 0, 0, 1}
  else
    return {1, 1, 1, 1}
  end
end

---Returns the inverse of normalized RGB channels.
---@param tbl number[] Normalized channels in red, green, blue, and optional alpha order.
---@return number[] color Inverted RGB channels with the original alpha preserved.
function lume.rgbToInverse(tbl)
  local r = tbl[1]
  local g = tbl[2]
  local b = tbl[3]
  local a = tbl[4]

  return {1 - r, 1 - g, 1 - b, a}
end

---Asserts that a value is non-nil, then returns it.
---@generic T
---@param v T|nil Value required by the caller.
---@param errMsg? string Assertion message used when v is nil.
---@return T value The non-nil input value.
function lume.req(v, errMsg)
  assert (v ~= nil, errMsg or "Missing value")

  return v
end

local chain_mt = {}
chain_mt.__index = lume.map(lume.filter(lume, iscallable, true),
  function(fn)
    return function(self, ...)
      self._value = fn(self._value, ...)
      return self
    end
  end)
chain_mt.__index.result = function(x) return x._value end

---Wraps a value for chaining lume functions.
---@generic T
---@param value T Initial value to pass through the chain.
---@return table chain Chain object; call result() to retrieve its current value.
function lume.chain(value)
  return setmetatable({ _value = value }, chain_mt)
end

setmetatable(lume,  {
  __call = function(_, ...)
    return lume.chain(...)
  end
})


return lume