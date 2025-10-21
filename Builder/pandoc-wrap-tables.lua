-- pandoc-wrap-tables.lua
-- 把 Pandoc 表格在 LaTeX 输出时转换为使用 tabularx 的表格，列类型为 X（自动换行）
-- 并在文档元信息中注入必要的 LaTeX 包（ltablex/tabularx/array/booktabs）

-- 兼容 pandoc 的 FORMAT 变量，只在 latex/beamer 时生效
if not (FORMAT == 'latex' or FORMAT == 'beamer') then
	return {}
end

local utils = require('pandoc.utils')

local function escape_latex(s)
	if not s then return '' end
	-- 简单的 LaTeX 转义，保留常用符号的安全表示
		s = s:gsub('\\', '\\\\') -- 先替换反斜杠
		s = s:gsub('%%', '\\%%')
		s = s:gsub('&', '\\&')
		s = s:gsub('#', '\\#')
		s = s:gsub('_', '\\_')
		s = s:gsub('{', '\\{')
		s = s:gsub('}', '\\}')
		s = s:gsub('%$', '\\$')
	-- 处理波浪号和插入符号为可见表示（避免复杂宏）
	s = s:gsub('~', '\\textasciitilde{}')
	s = s:gsub('%^', '\\textasciicircum{}')
	-- 把多行变为单行，避免在 tabular 中破坏列
		s = s:gsub('%s+', ' ')
	return s
end

local function col_spec_from_align(align)
	-- align: AlignLeft/AlignRight/AlignCenter (pandoc alignment tags)
	if not align then
		return 'X'
	end
	local name = tostring(align)
	if name:match('AlignRight') then
		return '>{\\raggedleft\\arraybackslash}X'
	elseif name:match('AlignCenter') then
		return '>{\\centering\\arraybackslash}X'
	else
		return '>{\\raggedright\\arraybackslash}X'
	end
end

local function stringify_cell(cell)
	-- cell 可能是一个包含 blocks 的表
	-- 使用 pandoc.utils.stringify 将其转为纯文本
	local ok, s = pcall(utils.stringify, cell)
	if not ok then
		-- 降级：逐块 stringify
		if type(cell) == 'table' then
			local parts = {}
			for _, v in ipairs(cell) do
				parts[#parts+1] = utils.stringify(v)
			end
			s = table.concat(parts, ' ')
		else
			s = tostring(cell)
		end
	end
	return escape_latex(s)
end

-- 在文档元数据中注入 LaTeX 头部依赖（只插入一次）
function Meta(m)
	local includes = m['header-includes'] or pandoc.List()
	local latex_setup = table.concat({
		'\\usepackage{ltablex}',
		'\\keepXColumns',
		'\\usepackage{tabularx}',
		'\\usepackage{array}',
		'\\usepackage{booktabs}',
		'% optional: longtable for multi-page tables',
		'\\usepackage{longtable}'
	}, '\n')

	-- 允许 header-includes 为单个块或列表，统一为列表并添加 RawBlock
	local to_insert = pandoc.RawBlock('latex', latex_setup)
	if type(includes) == 'table' and includes.t == nil then
		-- plain lua table, convert
		includes = pandoc.List(includes)
	end
	includes:insert(1, to_insert)
	m['header-includes'] = includes
	return m
end

-- 将 Pandoc 的 Table 元素转换为 LaTeX 的 tabularx 表格
function Table(tbl)
	-- 尝试兼容不同 pandoc 版本的字段命名
		local headers = tbl.headers or tbl.head or tbl.header
		local rows = tbl.rows or tbl.body or tbl.bodies
	local aligns = tbl.aligns or tbl.colspecs or tbl.align

			-- 如果 rows 是单个 TableBody 对象，或者是 TableBody 的列表，展开成纯行列表
			if rows and type(rows) == 'table' and rows.t == 'TableBody' then
				-- 单个 TableBody
				rows = rows.rows or {}
			elseif rows and type(rows) == 'table' and rows[1] and type(rows[1]) == 'table' and rows[1].t == 'TableBody' then
			local flat = {}
			for _, body in ipairs(rows) do
				if body and body.rows then
					for _, r in ipairs(body.rows) do table.insert(flat, r) end
				end
			end
			rows = flat
		end
				-- 如果 headers 是单个 TableHead 对象，或者是 TableHead 的列表，也展开成行列表
				if headers and type(headers) == 'table' and headers.t == 'TableHead' then
					headers = headers.rows or {}
				elseif headers and type(headers) == 'table' and headers[1] and type(headers[1]) == 'table' and headers[1].t == 'TableHead' then
					local flatHdr = {}
					for _, head in ipairs(headers) do
						if head and head.rows then
							for _, r in ipairs(head.rows) do table.insert(flatHdr, r) end
						end
					end
					headers = flatHdr
				end

				-- 辅助：把一个行对象规范为 cell 数组（处理 TableRow 或者直接是数组）
				local function row_to_cells(row)
					if not row then return {} end
					if type(row) == 'table' and row.t == 'TableRow' and row.cells then
						return row.cells
					end
					-- 如果是普通数组形式的行（每个元素是 cell），直接返回
					if type(row) == 'table' then
						return row
					end
					return {}
				end

	-- 如果找不到 rows，放弃转换
	if not rows then return nil end

		-- headers 可能是一个行的列表（单行表头），也可能为 nil
			local first_row = (type(headers) == 'table') and headers[1] or nil
			local ncols = nil
			if first_row then
				local cells = row_to_cells(first_row)
				ncols = (#cells > 0) and #cells or nil
			end
			if not ncols and rows and #rows > 0 then
				local cells = row_to_cells(rows[1])
				ncols = (#cells > 0) and #cells or nil
			end
	if not ncols then return nil end

	-- 构建列规格
	local specs = {}
	for i = 1, ncols do
		local a = nil
		if aligns then
			if type(aligns[i]) == 'table' and aligns[i].alignment then
				a = aligns[i].alignment
			else
				a = aligns[i]
			end
		end
		specs[#specs+1] = col_spec_from_align(a)
	end
	local colspec = '|' .. table.concat(specs, '|') .. '|'

	-- 构建 LaTeX 表格文本
	local parts = {}
	parts[#parts+1] = '\\begin{table}[ht]'
	-- 如果有标题，添加 caption（caption 是一个内联/块的列表）
	if tbl.caption and tbl.caption.long and (#tbl.caption.long > 0) then
		local cap = utils.stringify(tbl.caption.long)
		cap = escape_latex(cap)
		parts[#parts+1] = '\\caption{' .. cap .. '}'
	end
	parts[#parts+1] = '\\begin{tabularx}{\\linewidth}{' .. colspec .. '}'
	parts[#parts+1] = '\\hline'

			-- header row
			if type(headers) == 'table' and #headers > 0 then
				local hdr = headers[1]
				local hdr_cells = row_to_cells(hdr)
				local cells = {}
				for i = 1, ncols do
					local c = hdr_cells[i] or {}
					cells[#cells+1] = stringify_cell(c)
				end
				parts[#parts+1] = table.concat(cells, ' & ') .. ' \\ \\hline'
			end

	-- body rows
		for _, row in ipairs(rows) do
			local row_cells = row_to_cells(row)
			local cells = {}
			for i = 1, ncols do
				local c = row_cells[i] or {}
				cells[#cells+1] = stringify_cell(c)
			end
			parts[#parts+1] = table.concat(cells, ' & ') .. ' \\ \\hline'
		end

	parts[#parts+1] = '\\end{tabularx}'
	parts[#parts+1] = '\\end{table}'

	local latex = table.concat(parts, '\n')
	return pandoc.RawBlock('latex', latex)
end

-- 结束

