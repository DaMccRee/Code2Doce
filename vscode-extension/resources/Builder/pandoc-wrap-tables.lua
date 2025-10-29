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
	-- Pandoc 2.10+ Cell 结构：Cell 对象有 contents 字段（blocks 列表）
	-- 需要提取 contents 并 stringify
	local content = cell
	
	-- 如果是 Cell 对象，提取 contents
	if type(cell) == 'table' or type(cell) == 'userdata' then
		if cell.contents then
			content = cell.contents
		elseif cell.content then
			content = cell.content
		end
	end
	
	-- 使用 pandoc.utils.stringify 将内容转为纯文本
	local ok, s = pcall(utils.stringify, content)
	if not ok then
		-- 降级：尝试直接 stringify cell
		ok, s = pcall(utils.stringify, cell)
		if not ok then
			s = tostring(cell)
		end
	end
	
	return escape_latex(s)
end

-- 在文档元数据中注入 LaTeX 头部依赖(只插入一次)
function Meta(m)
	local includes = m['header-includes'] or pandoc.List()
	local latex_setup = table.concat({
		'\\usepackage{ltablex}',
		'\\keepXColumns',
		'\\usepackage{tabularx}',
		'\\usepackage{array}',
		'\\usepackage{booktabs}',
		'% optional: longtable for multi-page tables',
		'\\usepackage{longtable}',
		'% 设置表格样式：显示所有边框线',
		'\\usepackage{colortbl}',
		'% 确保表格不超出页边距',
		'\\setlength{\\tabcolsep}{3pt}',
		'\\renewcommand{\\arraystretch}{1.2}'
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

-- 辅助：把一个行对象规范为 cell 数组（处理 TableRow 或者直接是数组）
local function row_to_cells(row)
	if not row then return {} end
	if row.cells then
		return row.cells
	end
	-- 如果是普通数组形式的行（每个元素是 cell），直接返回
	if type(row) == 'table' then
		return row
	end
	return {}
end

-- 将 Pandoc 的 Table 元素转换为 LaTeX 的 tabularx 表格
function Table(tbl)
	-- 处理 Pandoc 2.10+ 的新 Table API
	-- tbl.head = TableHead (包含 rows)
	-- tbl.bodies = List of TableBody (每个包含 rows)
	-- tbl.colspecs = List of (Alignment, ColWidth)
	
	local aligns = tbl.colspecs or {}
	local ncols = #aligns
	
	-- 如果没有列规格，尝试从表头或表体获取列数
	if ncols == 0 then
		if tbl.head and tbl.head.rows and #tbl.head.rows > 0 then
			local first_row = tbl.head.rows[1]
			ncols = #row_to_cells(first_row)
		elseif tbl.bodies and #tbl.bodies > 0 and tbl.bodies[1].body and #tbl.bodies[1].body > 0 then
			local first_row = tbl.bodies[1].body[1]
			ncols = #row_to_cells(first_row)
		end
	end
	
	if ncols == 0 then
		-- 无法确定列数，返回 nil 使用默认处理
		return nil
	end

	-- 构建列规格（添加竖向分割线）
	local specs = {}
	for i = 1, ncols do
		local align = nil
		if aligns[i] and type(aligns[i]) == 'table' then
			-- Pandoc 2.10+ format: {alignment, width}
			align = aligns[i][1]
		elseif aligns[i] then
			align = aligns[i]
		end
		specs[#specs+1] = col_spec_from_align(align)
	end
	-- 在每列之间添加竖向分割线 |
	local colspec = '|' .. table.concat(specs, '|') .. '|'

	-- 构建 LaTeX 表格文本
	local parts = {}
	-- 不使用 table 浮动环境，直接使用 tabularx（避免表格浮动和居中问题）
	parts[#parts+1] = '\\noindent'  -- 取消缩进
	
	-- 如果有标题,添加 caption（需要在 table 环境中）
	local has_caption = tbl.caption and tbl.caption.long and (#tbl.caption.long > 0)
	if has_caption then
		parts[#parts+1] = '\\begin{table}[H]'  -- H 表示强制在当前位置
		parts[#parts+1] = '\\centering'
		local cap = utils.stringify(tbl.caption.long)
		cap = escape_latex(cap)
		parts[#parts+1] = '\\caption{' .. cap .. '}'
	end
	
	-- 使用 \linewidth 确保表格宽度占据页面内容宽度，不超出页边距
	parts[#parts+1] = '\\begin{tabularx}{\\linewidth}{' .. colspec .. '}'
	parts[#parts+1] = '\\hline'  -- 顶部横线

	-- header row（表头行）
	if tbl.head and tbl.head.rows and #tbl.head.rows > 0 then
		for _, hdr_row in ipairs(tbl.head.rows) do
			local hdr_cells = row_to_cells(hdr_row)
			local cells = {}
			for i = 1, ncols do
				local c = hdr_cells[i] or {}
				cells[#cells+1] = stringify_cell(c)
			end
			-- 表头行后添加横线分隔
			parts[#parts+1] = table.concat(cells, ' & ') .. ' \\\\ \\hline'
		end
	end

	-- body rows（数据行）
	if tbl.bodies then
		for _, body in ipairs(tbl.bodies) do
			local body_rows = body.body or {}
			for _, row in ipairs(body_rows) do
				local row_cells = row_to_cells(row)
				local cells = {}
				for i = 1, ncols do
					local c = row_cells[i] or {}
					cells[#cells+1] = stringify_cell(c)
				end
				-- 每行后添加横线
				parts[#parts+1] = table.concat(cells, ' & ') .. ' \\\\ \\hline'
			end
		end
	end

	parts[#parts+1] = '\\end{tabularx}'
	
	if has_caption then
		parts[#parts+1] = '\\end{table}'
	end

	local latex = table.concat(parts, '\n')
	return pandoc.RawBlock('latex', latex)
end

-- 全宽度水平线处理
-- 将 Markdown 的 --- 转换为占满页面宽度的 LaTeX 水平线
function HorizontalRule(elem)
	if FORMAT:match 'latex' then
		return pandoc.RawBlock('latex', 
			'\\par\\vspace{0.5\\baselineskip}\\noindent\\rule{\\textwidth}{0.4pt}\\par\\vspace{0.5\\baselineskip}')
	end
	return elem
end

-- 结束

