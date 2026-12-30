--!native
--!optimize 2
-- Volvere: fast, strictly typed headless virtual list & 2D grid windowing for
-- Roblox and Luau. https://github.com/struere/volvere (MIT)
--
-- Design highlights:
--   * Zero dependencies, zero UI coupling: works with any ScrollingFrame or
--     custom viewport across Roblox and standalone Luau.
--   * 1D VirtualList with O(1) fixed-size arithmetic that lazily promotes to a
--     Fenwick tree (Binary Indexed Tree) on the first non-default item size:
--       - O(N) linear-time tree build on SetItemSizes / lazy promotion.
--       - O(log N) point updates on SetItemSize and O(log N) binary lifting on
--         IndexAtOffset and Query.
--       - O(1) GetTotalSize via maintained running total.
--       - O(log N) shrink and O(K + log^2 N) incremental grow on SetCount.
--       - Stable circular slot assignment (`((i - 1) % capacity) + 1`) so
--         scrolling by one row rebinds only a single recycled slot.
--   * 2D VirtualGrid with O(1) column calculation, cell rect / metadata lookup,
--     row-windowed Query, and scroll-to-index alignment.
--   * Frame-time budgeted binder (`Volvere.budget`) that runs sequential work
--     within a per-step time budget while guaranteeing at least one step per
--     call so work never starves on slow frames.
--   * 8-field `false`-sentinel table layouts (100% 8-slot Luau DUPTABLE fill)
--     with zero `__index` fallthrough on hot paths.

local bit32_band = bit32.band
local bit32_countlz = bit32.countlz
local bit32_lshift = bit32.lshift
local math_ceil = math.ceil
local math_clamp = math.clamp
local math_floor = math.floor
local math_huge = math.huge
local math_max = math.max
local math_min = math.min
local os_clock = os.clock
local table_create = table.create

local function isFinite(value: any): boolean
	return type(value) == "number" and value == value and value ~= math_huge and value ~= -math_huge
end

local function checkNonNegInt(value: any, name: string): string?
	if not isFinite(value) or value < 0 or value ~= math_floor(value) then
		return `Volvere: {name} must be a non-negative integer, got {tostring(value)}`
	end
	return nil
end

local function checkPosInt(value: any, name: string): string?
	if not isFinite(value) or value < 1 or value ~= math_floor(value) then
		return `Volvere: {name} must be a positive integer, got {tostring(value)}`
	end
	return nil
end

local function checkFinitePos(value: any, name: string): string?
	if not isFinite(value) or value <= 0 then
		return `Volvere: {name} must be a finite positive number, got {tostring(value)}`
	end
	return nil
end

local function checkFiniteNonNeg(value: any, name: string): string?
	if not isFinite(value) or value < 0 then
		return `Volvere: {name} must be a finite non-negative number, got {tostring(value)}`
	end
	return nil
end

local function checkFinite(value: any, name: string): string?
	if not isFinite(value) then
		return `Volvere: {name} must be a finite number, got {tostring(value)}`
	end
	return nil
end

local function checkIndex(index: any, count: number, name: string): string?
	if not isFinite(index) or index < 1 or index > count or index ~= math_floor(index) then
		return `Volvere: {name} out of range (expected integer in 1..{count}, got {tostring(index)})`
	end
	return nil
end

local function checkAlign(align: any): string?
	if align ~= nil and align ~= "start" and align ~= "center" and align ~= "end" and align ~= "nearest" then
		return `Volvere: invalid align "{tostring(align)}" (expected "start", "center", "end", or "nearest")`
	end
	return nil
end

-- Highest power of 2 <= n, or 0 if n <= 0.
local function computeHighestBit(n: number): number
	if n <= 0 then
		return 0
	end
	return bit32_lshift(1, 31 - bit32_countlz(n))
end

-- Prefix sum P(index) = sum_{k=1}^{index} (sizes[k] + gap).
local function bitPrefixSum(bit: { number }, index: number): number
	local sum = 0
	local i = index
	while i > 0 do
		sum += bit[i]
		i -= bit32_band(i, -i)
	end
	return sum
end

-- Largest pos in [0, count] such that P(pos) <= target (O(log N) binary lifting).
local function bitUpperBound(bit: { number }, count: number, highestBit: number, target: number): number
	if target < 0 then
		return 0
	end
	local pos = 0
	local acc = 0
	local step = highestBit
	-- Halving a power-of-two double keeps pos and step out of int/float conversions.
	while step >= 1 do
		local nextPos = pos + step
		if nextPos <= count then
			local candidate = acc + bit[nextPos]
			if candidate <= target then
				pos = nextPos
				acc = candidate
			end
		end
		step *= 0.5
	end
	return pos
end

-- Largest pos in [0, count] such that P(pos) < target (O(log N) binary lifting).
local function bitLowerBound(bit: { number }, count: number, highestBit: number, target: number): number
	if target <= 0 then
		return 0
	end
	local pos = 0
	local acc = 0
	local step = highestBit
	while step >= 1 do
		local nextPos = pos + step
		if nextPos <= count then
			local candidate = acc + bit[nextPos]
			if candidate < target then
				pos = nextPos
				acc = candidate
			end
		end
		step *= 0.5
	end
	return pos
end

-- O(N) linear-time Fenwick tree construction from item sizes and gap.
local function buildBit(sizes: { number }, count: number, gap: number): ({ number }, number)
	local bit = table_create(count)
	local total = 0
	for i = 1, count do
		local effective = sizes[i] + gap
		bit[i] = effective
		total += effective
	end
	for i = 1, count do
		local parent = i + bit32_band(i, -i)
		if parent <= count then
			bit[parent] += bit[i]
		end
	end
	return bit, total
end

local function computeScrollOffset(
	itemStart: number,
	itemSize: number,
	totalSize: number,
	viewportSize: number,
	currentOffset: number,
	align: string?
): number
	local maxScroll = totalSize - viewportSize
	if maxScroll < 0 then
		maxScroll = 0
	end
	local target: number
	if align == nil or align == "nearest" then
		local itemEnd = itemStart + itemSize
		local viewEnd = currentOffset + viewportSize
		if itemStart < currentOffset and itemEnd <= viewEnd then
			target = itemStart
		elseif itemEnd > viewEnd and itemStart >= currentOffset then
			target = itemEnd - viewportSize
		else
			target = currentOffset
		end
	elseif align == "start" then
		target = itemStart
	elseif align == "end" then
		target = itemStart + itemSize - viewportSize
	else
		target = itemStart + (itemSize - viewportSize) * 0.5
	end
	return math_clamp(target, 0, maxScroll)
end

--------------------------------------------------------------------------------
-- 1D VirtualList
--------------------------------------------------------------------------------

local VirtualList = {}
VirtualList.__index = VirtualList

function VirtualList:SetCount(count: number)
	local err = checkNonNegInt(count, "count")
	if err then
		error(err, 2)
	end
	local oldCount = self._count
	if count == oldCount then
		return
	end
	local bit = self._bit
	if not bit then
		self._count = count
		self._totalSum = count * self._stride
		return
	end
	if count == 0 then
		self._count = 0
		self._totalSum = 0
		self._highestBit = 0
		self._sizes = false
		self._bit = false
		return
	end
	local sizes = self._sizes
	if count < oldCount then
		for i = count + 1, oldCount do
			sizes[i] = nil
			bit[i] = nil
		end
		self._count = count
		self._highestBit = computeHighestBit(count)
		self._totalSum = bitPrefixSum(bit, count)
	else
		local itemSize = self._itemSize
		local stride = self._stride
		local oldTotal = self._totalSum
		for i = oldCount + 1, count do
			sizes[i] = itemSize
			local low = bit32_band(i, -i)
			local left = i - low
			if left >= oldCount then
				bit[i] = low * stride
			else
				bit[i] = (oldTotal - bitPrefixSum(bit, left)) + (i - oldCount) * stride
			end
		end
		self._count = count
		self._highestBit = computeHighestBit(count)
		self._totalSum = oldTotal + (count - oldCount) * stride
	end
end

function VirtualList:GetCount(): number
	return self._count
end

function VirtualList:SetItemSize(index: number, size: number)
	local count = self._count
	local err = checkIndex(index, count, "index") or checkFiniteNonNeg(size, "size")
	if err then
		error(err, 2)
	end
	local bit = self._bit
	if not bit then
		local defaultSize = self._itemSize
		if size == defaultSize then
			return
		end
		local sizes = table_create(count, defaultSize)
		sizes[index] = size
		local newBit, total = buildBit(sizes, count, self._gap)
		self._sizes = sizes
		self._bit = newBit
		self._totalSum = total
		self._highestBit = computeHighestBit(count)
		return
	end
	local sizes = self._sizes
	local oldSize = sizes[index]
	if oldSize == size then
		return
	end
	local delta = size - oldSize
	sizes[index] = size
	self._totalSum += delta
	local i = index
	while i <= count do
		bit[i] += delta
		i += bit32_band(i, -i)
	end
end

function VirtualList:SetItemSizes(sizesInput: { number })
	if type(sizesInput) ~= "table" then
		error(`Volvere: sizes must be a table, got {typeof(sizesInput)}`, 2)
	end
	local count = #sizesInput
	if count == 0 then
		self._count = 0
		self._totalSum = 0
		self._highestBit = 0
		self._sizes = false
		self._bit = false
		return
	end
	local sizes = table_create(count)
	local bit = table_create(count)
	local gap = self._gap
	local total = 0
	for i = 1, count do
		local s = sizesInput[i]
		if not isFinite(s) or s < 0 then
			error(`Volvere: sizes[{i}] must be a finite non-negative number, got {tostring(s)}`, 2)
		end
		sizes[i] = s
		local effective = s + gap
		bit[i] = effective
		total += effective
	end
	for i = 1, count do
		local parent = i + bit32_band(i, -i)
		if parent <= count then
			bit[parent] += bit[i]
		end
	end
	self._count = count
	self._sizes = sizes
	self._bit = bit
	self._totalSum = total
	self._highestBit = computeHighestBit(count)
end

function VirtualList:GetItemSize(index: number): number
	local err = checkIndex(index, self._count, "index")
	if err then
		error(err, 2)
	end
	local sizes = self._sizes
	if sizes then
		return sizes[index]
	end
	return self._itemSize
end

function VirtualList:GetOffset(index: number): number
	local err = checkIndex(index, self._count, "index")
	if err then
		error(err, 2)
	end
	if index == 1 then
		return 0
	end
	local bit = self._bit
	if not bit then
		return (index - 1) * self._stride
	end
	return bitPrefixSum(bit, index - 1)
end

function VirtualList:GetTotalSize(): number
	if self._count == 0 then
		return 0
	end
	local total = self._totalSum - self._gap
	return if total > 0 then total else 0
end

function VirtualList:IndexAtOffset(offset: number): number
	local err = checkFinite(offset, "offset")
	if err then
		error(err, 2)
	end
	local count = self._count
	if count == 0 then
		return 0
	end
	if offset <= 0 then
		return 1
	end
	local totalSize = self._totalSum - self._gap
	if offset >= totalSize then
		return count
	end
	local bit = self._bit
	if not bit then
		local idx = math_floor(offset / self._stride) + 1
		return if idx > count then count else idx
	end
	local pos = bitUpperBound(bit, count, self._highestBit, offset)
	return if pos >= count then count else pos + 1
end

function VirtualList:Query(scrollOffset: number, viewportSize: number, overscan: number?)
	local err = checkFinite(scrollOffset, "scrollOffset") or checkFinite(viewportSize, "viewportSize")
	if err then
		error(err, 2)
	end
	local over = 0
	if overscan ~= nil then
		err = checkNonNegInt(overscan, "overscan")
		if err then
			error(err, 2)
		end
		over = overscan
	end
	local count = self._count
	local gap = self._gap
	local totalSize = if count == 0 then 0 else math_max(0, self._totalSum - gap)
	if count == 0 or viewportSize <= 0 then
		return {
			firstIndex = 1,
			lastIndex = 0,
			totalSize = totalSize,
			paddingBefore = 0,
			paddingAfter = totalSize,
			visibleCount = 0,
		}
	end
	local viewStart = scrollOffset
	local viewEnd = scrollOffset + viewportSize
	if viewEnd <= 0 or viewStart >= totalSize then
		return {
			firstIndex = 1,
			lastIndex = 0,
			totalSize = totalSize,
			paddingBefore = 0,
			paddingAfter = totalSize,
			visibleCount = 0,
		}
	end
	local bit = self._bit
	local rawFirst: number
	local rawLast: number
	if not bit then
		local stride = self._stride
		rawFirst = if viewStart <= 0 then 1 else math_floor((viewStart + gap) / stride) + 1
		rawLast = math_ceil(viewEnd / stride)
		if rawLast > count then
			rawLast = count
		end
	else
		local highestBit = self._highestBit
		rawFirst = bitUpperBound(bit, count, highestBit, viewStart + gap) + 1
		rawLast = bitLowerBound(bit, count, highestBit, viewEnd) + 1
		if rawLast > count then
			rawLast = count
		end
	end
	if rawFirst > rawLast and over == 0 then
		return {
			firstIndex = 1,
			lastIndex = 0,
			totalSize = totalSize,
			paddingBefore = 0,
			paddingAfter = totalSize,
			visibleCount = 0,
		}
	end
	local first = rawFirst - over
	if first < 1 then
		first = 1
	end
	local last = rawLast + over
	if last > count then
		last = count
	end
	if first > last then
		return {
			firstIndex = 1,
			lastIndex = 0,
			totalSize = totalSize,
			paddingBefore = 0,
			paddingAfter = totalSize,
			visibleCount = 0,
		}
	end
	local paddingBefore: number
	local paddingAfter: number
	if not bit then
		local stride = self._stride
		paddingBefore = (first - 1) * stride
		if last == count then
			paddingAfter = 0
		else
			local lastEnd = (last - 1) * stride + self._itemSize
			paddingAfter = math_max(0, totalSize - lastEnd)
		end
	else
		paddingBefore = if first == 1 then 0 else bitPrefixSum(bit, first - 1)
		if last == count then
			paddingAfter = 0
		else
			local lastEnd = bitPrefixSum(bit, last) - gap
			paddingAfter = math_max(0, totalSize - lastEnd)
		end
	end
	return {
		firstIndex = first,
		lastIndex = last,
		totalSize = totalSize,
		paddingBefore = paddingBefore,
		paddingAfter = paddingAfter,
		visibleCount = last - first + 1,
	}
end

function VirtualList:ScrollOffsetFor(index: number, viewportSize: number, currentOffset: number, align: string?): number
	local err = checkFinite(index, "index")
		or checkFiniteNonNeg(viewportSize, "viewportSize")
		or checkFinite(currentOffset, "currentOffset")
		or checkAlign(align)
	if err then
		error(err, 2)
	end
	local count = self._count
	if count == 0 then
		return 0
	end
	local clampedIndex = math_clamp(math_floor(index), 1, count)
	local totalSize = math_max(0, self._totalSum - self._gap)
	local itemStart: number
	local itemSize: number
	local bit = self._bit
	if not bit then
		itemStart = (clampedIndex - 1) * self._stride
		itemSize = self._itemSize
	else
		itemStart = if clampedIndex == 1 then 0 else bitPrefixSum(bit, clampedIndex - 1)
		itemSize = self._sizes[clampedIndex]
	end
	return computeScrollOffset(itemStart, itemSize, totalSize, viewportSize, currentOffset, align)
end

function VirtualList:AssignSlots(firstIndex: number, lastIndex: number, slotCount: number?)
	local err = checkFinite(firstIndex, "firstIndex") or checkFinite(lastIndex, "lastIndex")
	if err then
		error(err, 2)
	end
	if slotCount ~= nil then
		err = checkPosInt(slotCount, "slotCount")
		if err then
			error(err, 2)
		end
	end
	local count = self._count
	if count == 0 or firstIndex > lastIndex then
		return {}
	end
	local first = math_max(1, math_floor(firstIndex))
	local last = math_min(count, math_floor(lastIndex))
	if first > last then
		return {}
	end
	local needed = last - first + 1
	local capacity = if slotCount ~= nil and slotCount > needed then slotCount else needed
	local result = table_create(needed)
	local bit = self._bit
	if not bit then
		local itemSize = self._itemSize
		local stride = self._stride
		local offset = (first - 1) * stride
		for i = first, last do
			result[i - first + 1] = {
				slot = ((i - 1) % capacity) + 1,
				index = i,
				offset = offset,
				size = itemSize,
			}
			offset += stride
		end
	else
		local sizes = self._sizes
		local gap = self._gap
		local offset = if first == 1 then 0 else bitPrefixSum(bit, first - 1)
		for i = first, last do
			local size = sizes[i]
			result[i - first + 1] = {
				slot = ((i - 1) % capacity) + 1,
				index = i,
				offset = offset,
				size = size,
			}
			offset += size + gap
		end
	end
	return result
end

--------------------------------------------------------------------------------
-- 2D VirtualGrid
--------------------------------------------------------------------------------

local VirtualGrid = {}
VirtualGrid.__index = VirtualGrid

local MAX_COLUMNS = 2 ^ 53

function VirtualGrid:SetCount(count: number)
	local err = checkNonNegInt(count, "count")
	if err then
		error(err, 2)
	end
	self._count = count
end

function VirtualGrid:GetCount(): number
	return self._count
end

function VirtualGrid:SetViewportWidth(width: number)
	local err = checkFiniteNonNeg(width, "width")
	if err then
		error(err, 2)
	end
	local usable = width - 2 * self._paddingX
	local cols = math_floor((usable + self._columnGap) / (self._itemWidth + self._columnGap))
	-- Tiny cells can overflow the division, and infinity would make every row count NaN.
	self._columns = if cols > MAX_COLUMNS then MAX_COLUMNS elseif cols > 1 then cols else 1
end

function VirtualGrid:GetColumns(): number
	return self._columns
end

function VirtualGrid:GetRowCount(): number
	local count = self._count
	if count == 0 then
		return 0
	end
	local columns = self._columns
	return (count + columns - 1) // columns
end

function VirtualGrid:GetTotalHeight(): number
	local count = self._count
	if count == 0 then
		return 0
	end
	local columns = self._columns
	local rows = (count + columns - 1) // columns
	return 2 * self._paddingY + rows * (self._itemHeight + self._gapY) - self._gapY
end

function VirtualGrid:GetCellRect(index: number): (number, number, number, number)
	local err = checkIndex(index, self._count, "index")
	if err then
		error(err, 2)
	end
	local columns = self._columns
	local zero = index - 1
	local row = zero // columns
	local col = zero % columns
	local itemWidth = self._itemWidth
	local itemHeight = self._itemHeight
	local x = self._paddingX + col * (itemWidth + self._columnGap)
	local y = self._paddingY + row * (itemHeight + self._gapY)
	return x, y, itemWidth, itemHeight
end

function VirtualGrid:GetCell(index: number)
	local err = checkIndex(index, self._count, "index")
	if err then
		error(err, 2)
	end
	local columns = self._columns
	local zero = index - 1
	local row = zero // columns
	local col = zero % columns
	local itemWidth = self._itemWidth
	local itemHeight = self._itemHeight
	return {
		index = index,
		row = row + 1,
		column = col + 1,
		x = self._paddingX + col * (itemWidth + self._columnGap),
		y = self._paddingY + row * (itemHeight + self._gapY),
		width = itemWidth,
		height = itemHeight,
	}
end

function VirtualGrid:Query(scrollOffset: number, viewportHeight: number, overscan: number?)
	local err = checkFinite(scrollOffset, "scrollOffset") or checkFinite(viewportHeight, "viewportHeight")
	if err then
		error(err, 2)
	end
	local over = 0
	if overscan ~= nil then
		err = checkNonNegInt(overscan, "overscan")
		if err then
			error(err, 2)
		end
		over = overscan
	end
	local count = self._count
	local columns = self._columns
	if count == 0 then
		return {
			firstIndex = 1,
			lastIndex = 0,
			firstRow = 1,
			lastRow = 0,
			columns = columns,
			totalHeight = 0,
		}
	end
	local itemHeight = self._itemHeight
	local gapY = self._gapY
	local paddingY = self._paddingY
	local strideY = itemHeight + gapY
	local rows = (count + columns - 1) // columns
	local contentHeight = rows * strideY - gapY
	local totalHeight = 2 * paddingY + contentHeight
	if viewportHeight <= 0 then
		return {
			firstIndex = 1,
			lastIndex = 0,
			firstRow = 1,
			lastRow = 0,
			columns = columns,
			totalHeight = totalHeight,
		}
	end
	local localStart = scrollOffset - paddingY
	local localEnd = scrollOffset + viewportHeight - paddingY
	if localEnd <= 0 or localStart >= contentHeight then
		return {
			firstIndex = 1,
			lastIndex = 0,
			firstRow = 1,
			lastRow = 0,
			columns = columns,
			totalHeight = totalHeight,
		}
	end
	local rawFirstRow = if localStart <= 0 then 1 else math_floor((localStart + gapY) / strideY) + 1
	local rawLastRow = math_ceil(localEnd / strideY)
	if rawLastRow > rows then
		rawLastRow = rows
	end
	if rawFirstRow > rawLastRow and over == 0 then
		return {
			firstIndex = 1,
			lastIndex = 0,
			firstRow = 1,
			lastRow = 0,
			columns = columns,
			totalHeight = totalHeight,
		}
	end
	local firstRow = rawFirstRow - over
	if firstRow < 1 then
		firstRow = 1
	end
	local lastRow = rawLastRow + over
	if lastRow > rows then
		lastRow = rows
	end
	if firstRow > lastRow then
		return {
			firstIndex = 1,
			lastIndex = 0,
			firstRow = 1,
			lastRow = 0,
			columns = columns,
			totalHeight = totalHeight,
		}
	end
	local firstIndex = (firstRow - 1) * columns + 1
	local lastIndex = lastRow * columns
	if lastIndex > count then
		lastIndex = count
	end
	return {
		firstIndex = firstIndex,
		lastIndex = lastIndex,
		firstRow = firstRow,
		lastRow = lastRow,
		columns = columns,
		totalHeight = totalHeight,
	}
end

function VirtualGrid:ScrollOffsetFor(
	index: number,
	viewportHeight: number,
	currentOffset: number,
	align: string?
): number
	local err = checkFinite(index, "index")
		or checkFiniteNonNeg(viewportHeight, "viewportHeight")
		or checkFinite(currentOffset, "currentOffset")
		or checkAlign(align)
	if err then
		error(err, 2)
	end
	local count = self._count
	if count == 0 then
		return 0
	end
	local clampedIndex = math_clamp(math_floor(index), 1, count)
	local columns = self._columns
	local row = (clampedIndex - 1) // columns
	local itemHeight = self._itemHeight
	local gapY = self._gapY
	local paddingY = self._paddingY
	local strideY = itemHeight + gapY
	local rows = (count + columns - 1) // columns
	local totalHeight = 2 * paddingY + rows * strideY - gapY
	local rowStart = paddingY + row * strideY
	return computeScrollOffset(rowStart, itemHeight, totalHeight, viewportHeight, currentOffset, align)
end

--------------------------------------------------------------------------------
-- Frame-time BudgetHandle
--------------------------------------------------------------------------------

local BudgetHandle = {}
BudgetHandle.__index = BudgetHandle

function BudgetHandle:Step(budgetSeconds: number?): boolean
	local limit = self._budget
	if budgetSeconds ~= nil then
		local err = checkFiniteNonNeg(budgetSeconds, "budgetSeconds")
		if err then
			error(err, 2)
		end
		limit = budgetSeconds
	end
	if self._cancelled or self._cursor >= self._count then
		return true
	end
	local count = self._count
	local work = self._work
	local start = os_clock()
	repeat
		local nextIndex = self._cursor + 1
		self._cursor = nextIndex
		work(nextIndex)
		if self._cancelled or self._cursor ~= nextIndex then
			break
		end
	until nextIndex >= count or (os_clock() - start) >= limit
	return self._cancelled or self._cursor >= count
end

function BudgetHandle:IsDone(): boolean
	return self._cancelled or self._cursor >= self._count
end

function BudgetHandle:GetCursor(): number
	return self._cursor
end

function BudgetHandle:Reset()
	self._cursor = 0
	self._cancelled = false
end

function BudgetHandle:Cancel()
	self._cancelled = true
end

--------------------------------------------------------------------------------
-- Module entrypoints
--------------------------------------------------------------------------------

local Volvere = {}
Volvere.VERSION = "0.1.2"

function Volvere.list(options: { count: number?, itemSize: number, gap: number? })
	if type(options) ~= "table" then
		error(`Volvere.list: options must be a table, got {typeof(options)}`, 2)
	end
	local err = checkFinitePos(options.itemSize, "options.itemSize")
		or (if options.gap ~= nil then checkFiniteNonNeg(options.gap, "options.gap") else nil)
		or (if options.count ~= nil then checkNonNegInt(options.count, "options.count") else nil)
	if err then
		error(err, 2)
	end
	local itemSize = options.itemSize
	local gap = if options.gap ~= nil then options.gap else 0
	local count = if options.count ~= nil then options.count else 0
	local stride = itemSize + gap
	return setmetatable({
		_count = count,
		_itemSize = itemSize,
		_gap = gap,
		_stride = stride,
		_totalSum = count * stride,
		_highestBit = 0,
		_sizes = false,
		_bit = false,
	}, VirtualList)
end

-- Field names matter here: a method whose name shares a hash slot with two or more fields
-- is slower to call. Check a change with tools/slots.luau in struere/discere.
function Volvere.grid(options: {
	count: number?,
	itemWidth: number,
	itemHeight: number,
	gapX: number?,
	gapY: number?,
	paddingX: number?,
	paddingY: number?,
})
	if type(options) ~= "table" then
		error(`Volvere.grid: options must be a table, got {typeof(options)}`, 2)
	end
	local err = checkFinitePos(options.itemWidth, "options.itemWidth")
		or checkFinitePos(options.itemHeight, "options.itemHeight")
		or (if options.count ~= nil then checkNonNegInt(options.count, "options.count") else nil)
		or (if options.gapX ~= nil then checkFiniteNonNeg(options.gapX, "options.gapX") else nil)
		or (if options.gapY ~= nil then checkFiniteNonNeg(options.gapY, "options.gapY") else nil)
		or (if options.paddingX ~= nil then checkFiniteNonNeg(options.paddingX, "options.paddingX") else nil)
		or (if options.paddingY ~= nil then checkFiniteNonNeg(options.paddingY, "options.paddingY") else nil)
	if err then
		error(err, 2)
	end
	local itemWidth = options.itemWidth
	local itemHeight = options.itemHeight
	local count = if options.count ~= nil then options.count else 0
	local gapX = if options.gapX ~= nil then options.gapX else 0
	local gapY = if options.gapY ~= nil then options.gapY else 0
	local paddingX = if options.paddingX ~= nil then options.paddingX else 0
	local paddingY = if options.paddingY ~= nil then options.paddingY else 0
	return setmetatable({
		_count = count,
		_itemWidth = itemWidth,
		_itemHeight = itemHeight,
		_columnGap = gapX,
		_gapY = gapY,
		_paddingX = paddingX,
		_paddingY = paddingY,
		_columns = 1,
	}, VirtualGrid)
end

function Volvere.budget(count: number, budgetSeconds: number, workFn: (index: number) -> ())
	local err = checkNonNegInt(count, "count") or checkFiniteNonNeg(budgetSeconds, "budgetSeconds")
	if err then
		error(err, 2)
	end
	if type(workFn) ~= "function" then
		error(`Volvere.budget: workFn must be a function, got {typeof(workFn)}`, 2)
	end
	return setmetatable({
		_count = count,
		_budget = budgetSeconds,
		_work = workFn,
		_cursor = 0,
		_cancelled = false,
	}, BudgetHandle)
end

export type Align = "start" | "center" | "end" | "nearest"

export type ListOptions = {
	count: number?,
	itemSize: number,
	gap: number?,
}

export type ListRange = {
	firstIndex: number,
	lastIndex: number,
	totalSize: number,
	paddingBefore: number,
	paddingAfter: number,
	visibleCount: number,
}

export type SlotAssignment = {
	slot: number,
	index: number,
	offset: number,
	size: number,
}

export type VirtualList = {
	SetCount: (self: VirtualList, count: number) -> (),
	GetCount: (self: VirtualList) -> number,
	SetItemSize: (self: VirtualList, index: number, size: number) -> (),
	SetItemSizes: (self: VirtualList, sizes: { number }) -> (),
	GetItemSize: (self: VirtualList, index: number) -> number,
	GetOffset: (self: VirtualList, index: number) -> number,
	GetTotalSize: (self: VirtualList) -> number,
	IndexAtOffset: (self: VirtualList, offset: number) -> number,
	Query: (self: VirtualList, scrollOffset: number, viewportSize: number, overscan: number?) -> ListRange,
	ScrollOffsetFor: (
		self: VirtualList,
		index: number,
		viewportSize: number,
		currentOffset: number,
		align: Align?
	) -> number,
	AssignSlots: (
		self: VirtualList,
		firstIndex: number,
		lastIndex: number,
		slotCount: number?
	) -> { SlotAssignment },
}

export type GridOptions = {
	count: number?,
	itemWidth: number,
	itemHeight: number,
	gapX: number?,
	gapY: number?,
	paddingX: number?,
	paddingY: number?,
}

export type GridCell = {
	index: number,
	row: number,
	column: number,
	x: number,
	y: number,
	width: number,
	height: number,
}

export type GridRange = {
	firstIndex: number,
	lastIndex: number,
	firstRow: number,
	lastRow: number,
	columns: number,
	totalHeight: number,
}

export type VirtualGrid = {
	SetCount: (self: VirtualGrid, count: number) -> (),
	GetCount: (self: VirtualGrid) -> number,
	SetViewportWidth: (self: VirtualGrid, width: number) -> (),
	GetColumns: (self: VirtualGrid) -> number,
	GetRowCount: (self: VirtualGrid) -> number,
	GetTotalHeight: (self: VirtualGrid) -> number,
	GetCellRect: (self: VirtualGrid, index: number) -> (number, number, number, number),
	GetCell: (self: VirtualGrid, index: number) -> GridCell,
	Query: (self: VirtualGrid, scrollOffset: number, viewportHeight: number, overscan: number?) -> GridRange,
	ScrollOffsetFor: (
		self: VirtualGrid,
		index: number,
		viewportHeight: number,
		currentOffset: number,
		align: Align?
	) -> number,
}

export type BudgetHandle = {
	Step: (self: BudgetHandle, budgetSeconds: number?) -> boolean,
	IsDone: (self: BudgetHandle) -> boolean,
	GetCursor: (self: BudgetHandle) -> number,
	Reset: (self: BudgetHandle) -> (),
	Cancel: (self: BudgetHandle) -> (),
}

export type Volvere = {
	VERSION: string,
	list: (options: ListOptions) -> VirtualList,
	grid: (options: GridOptions) -> VirtualGrid,
	budget: (count: number, budgetSeconds: number, workFn: (index: number) -> ()) -> BudgetHandle,
}

return (Volvere :: any) :: Volvere
