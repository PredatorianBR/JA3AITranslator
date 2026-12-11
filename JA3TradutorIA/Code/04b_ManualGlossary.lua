-- ============================================================================
-- JA3 Tradutor IA - 04b_ManualGlossary.lua
-- Constrói um glossário dinâmico a partir de termos já traduzidos manualmente
-- em outros mods instalados/ativos (loctables CSV, TranslationTable Lua e cache
-- nativo do motor) para reuso exato sem API e coerência terminológica via IA.
-- ============================================================================

local M = rawget(_ENV, "JA3TradutorIA")
if not M then
	M = {}
	rawset(_ENV, "JA3TradutorIA", M)
end

M.CachedManualGlossary = M.CachedManualGlossary or nil
M.LastGlossaryStats = M.LastGlossaryStats or {
	langCode = "",
	termCount = 0,
	exactCount = 0,
	sourceModsCount = 0,
}

function M.InvalidateManualGlossary()
	M.CachedManualGlossary = nil
end

local MAX_EXACT_ENTRIES = 50000
local MAX_CSV_ROWS = 120000
local MAX_SAMPLE_SCAN_ROWS = 2500

local SAFE_FORMATTING_TAGS = {
	["color"] = true, ["/color"] = true,
	["style"] = true, ["/style"] = true,
	["em"] = true, ["/em"] = true,
	["b"] = true, ["/b"] = true,
	["i"] = true, ["/i"] = true,
	["h"] = true, ["/h"] = true,
	["scale"] = true, ["/scale"] = true,
	["center"] = true, ["/center"] = true,
	["left"] = true, ["/left"] = true,
	["right"] = true, ["/right"] = true,
	["shadowcolor"] = true, ["/shadowcolor"] = true,
	["background"] = true, ["/background"] = true,
	["image"] = true,
	["newline"] = true,
	["br"] = true, ["br/"] = true,
}

local GENERIC_STOPWORDS = {
	["the"] = true, ["and"] = true, ["for"] = true, ["with"] = true, ["from"] = true,
	["this"] = true, ["that"] = true, ["yes"] = true, ["no"] = true, ["ok"] = true,
	["on"] = true, ["off"] = true, ["all"] = true, ["any"] = true, ["none"] = true,
	["new"] = true, ["old"] = true, ["min"] = true, ["max"] = true, ["add"] = true,
	["set"] = true, ["get"] = true, ["use"] = true, ["not"] = true, ["but"] = true,
	["are"] = true, ["was"] = true, ["has"] = true, ["had"] = true, ["can"] = true,
	["may"] = true, ["per"] = true, ["via"] = true, ["etc"] = true, ["one"] = true,
	["two"] = true, ["three"] = true, ["four"] = true, ["five"] = true, ["six"] = true,
	["ten"] = true, ["low"] = true, ["high"] = true, ["true"] = true, ["false"] = true,
	["auto"] = true, ["default"] = true,
}

local FILENAME_LANG_RULES = {
	{ token = "brazilian",  code = "pt-BR" },
	{ token = "pt%-br",     code = "pt-BR" },
	{ token = "pt_br",      code = "pt-BR" },
	{ token = "ptbr",       code = "pt-BR" },
	{ token = "portuguese", code = "pt-PT" },
	{ token = "portugues",  code = "pt-PT" },
	{ token = "schinese",   code = "zh-CN" },
	{ token = "zh%-cn",     code = "zh-CN" },
	{ token = "zh_cn",      code = "zh-CN" },
	{ token = "tchinese",   code = "zh-TW" },
	{ token = "zh%-tw",     code = "zh-TW" },
	{ token = "zh_tw",      code = "zh-TW" },
	{ token = "spanish",    code = "es" },
	{ token = "espanol",    code = "es" },
	{ token = "latam",      code = "es" },
	{ token = "french",     code = "fr" },
	{ token = "francais",   code = "fr" },
	{ token = "german",     code = "de" },
	{ token = "deutsch",    code = "de" },
	{ token = "italian",    code = "it" },
	{ token = "italiano",   code = "it" },
	{ token = "polish",     code = "pl" },
	{ token = "polski",     code = "pl" },
	{ token = "russian",    code = "ru" },
	{ token = "ukrainian",  code = "uk" },
	{ token = "turkish",    code = "tr" },
	{ token = "japanese",   code = "ja" },
	{ token = "koreana",    code = "ko" },
	{ token = "korean",     code = "ko" },
	{ token = "english",    code = "en" },
}

local UTF8_PUNCT_REPLACE = {
	"•", "–", "—", "…", "“", "”", "‘", "’", "«", "»", "、", "。", "，", "！", "？", "：", "；", "（", "）",
}

local function normalize_path(p)
	if type(p) ~= "string" then return "" end
	local s = p:gsub("\\", "/"):gsub("/+", "/")
	return string.lower(s)
end

local function match_lang_token_in(str)
	if type(str) ~= "string" or str == "" then return nil end
	local padded = " " .. str .. " "
	for _, rule in ipairs(FILENAME_LANG_RULES) do
		if padded:find("[^%a]" .. rule.token .. "[^%a]") then
			return M.LangByCode[rule.code]
		end
	end
	return nil
end

local function detect_lang_from_filename(csvPath)
	local norm = normalize_path(csvPath)
	if norm == "" then return nil end
	local fileName = norm:match("([^/]+)$") or norm
	local fromFile = match_lang_token_in(fileName)
	if fromFile then
		return fromFile
	end
	return match_lang_token_in(norm)
end

local function get_tag_name(innerTag)
	local name = innerTag:match("^([/%a_][%w_]*)")
	if not name then return "" end
	local low = string.lower(name)
	if innerTag:sub(-1) == "/" and low == "br" then
		return "br/"
	end
	return low
end

local function is_safe_formatting_tag(innerTag)
	if innerTag:find("%(") then
		return false
	end
	local name = get_tag_name(innerTag)
	return SAFE_FORMATTING_TAGS[name] == true
end

local function trim_term_noise(s)
	s = M.Trim(s)
	if s == "" then return "" end
	local prev
	repeat
		prev = s
		s = s:gsub("^[%s:%-]+", ""):gsub("[%s:%-]+$", "")
		if s:sub(1, 3) == "•" then
			s = M.Trim(s:sub(4))
		end
		if #s >= 3 and s:sub(-3) == "•" then
			s = M.Trim(s:sub(1, -4))
		end
	until s == prev or s == ""
	s = s:gsub("%s+", " ")
	return M.Trim(s)
end

local function strip_formatting_tags_only(text)
	if type(text) ~= "string" or text == "" then return nil end
	if text:find("%%[-+0 #]*%d*%.?%d*[sdifuxXegGp]") or text:find("{%d+}") then
		return nil
	end

	local s = text:gsub("<([/%a_][^>\r\n]*)>", function(inner)
		if is_safe_formatting_tag(inner) then
			return " "
		end
		return "<" .. inner .. ">"
	end)

	if s:find("<[/%a_][^>\r\n]*>") then
		return nil
	end

	s = s:gsub("%[/?[biBI]%]", " ")
	s = trim_term_noise(s)
	if s == "" then
		return nil
	end
	return s
end

local function collect_printf_counts(str)
	local counts = {}
	local total = 0
	for spec in str:gmatch("%%[-+0 #]*%d*%.?%d*[sdifuxXegGp%%]") do
		counts[spec] = (counts[spec] or 0) + 1
		total = total + 1
	end
	return counts, total
end

local function collect_positional_counts(str)
	local counts = {}
	local total = 0
	for ph in str:gmatch("{%d+}") do
		counts[ph] = (counts[ph] or 0) + 1
		total = total + 1
	end
	return counts, total
end

local function counts_equal(a, b)
	for k, v in pairs(a) do
		if b[k] ~= v then return false end
	end
	for k, v in pairs(b) do
		if a[k] ~= v then return false end
	end
	return true
end

local function placeholders_compatible(src, dst)
	if type(src) ~= "string" or type(dst) ~= "string" then return false end

	local pSrc, pSrcN = collect_printf_counts(src)
	local pDst, pDstN = collect_printf_counts(dst)
	if pSrcN ~= pDstN or not counts_equal(pSrc, pDst) then
		return false
	end

	local bSrc, bSrcN = collect_positional_counts(src)
	local bDst, bDstN = collect_positional_counts(dst)
	if bSrcN ~= bDstN or not counts_equal(bSrc, bDst) then
		return false
	end

	local srcTagCount = 0
	for inner in src:gmatch("<([/%a_][^>\r\n]*)>") do
		srcTagCount = srcTagCount + 1
		if not is_safe_formatting_tag(inner) then
			local rawTag = "<" .. inner .. ">"
			if not dst:find(rawTag, 1, true) then
				return false
			end
		end
	end

	if srcTagCount > 0 then
		local dstTagCount = 0
		for _ in dst:gmatch("<([/%a_][^>\r\n]*)>") do
			dstTagCount = dstTagCount + 1
		end
		if dstTagCount == 0 then
			return false
		end
	end

	return true
end

local function is_cjk_text(s)
	if type(s) ~= "string" or s == "" or s:find("%s") then
		return false
	end
	local i = 1
	local n = #s
	while i <= n do
		local b1 = s:byte(i)
		if b1 == 227 or (b1 >= 228 and b1 <= 237) then
			return true
		end
		i = i + 1
	end
	return false
end

local function clean_text_for_matching(text)
	if type(text) ~= "string" or text == "" then return "" end
	local s = text
		:gsub("<[/%a_][^>\r\n]*>", " ")
		:gsub("%[/?[biBI]%]", " ")
		:gsub("{%d+}", " ")
		:gsub("%%[-+0 #]*%d*%.?%d*[sdifuxXegGp%%]", " ")
	for _, sym in ipairs(UTF8_PUNCT_REPLACE) do
		s = s:gsub(sym, " ")
	end
	return s
end

local function tokenize_words(text)
	local s = clean_text_for_matching(text)
	if s == "" then return {} end
	local low = string.lower(s)
	local tokens = {}
	for tok in low:gmatch("[^%s%p]+") do
		if tok ~= "" then
			tokens[#tokens + 1] = tok
		end
	end
	return tokens
end

local function normalize_phrase_from_tokens(tokens)
	if #tokens == 0 then return "" end
	return table.concat(tokens, " ")
end

local function detect_csv_columns(rows, targetLangMeta)
	if type(rows) ~= "table" or #rows == 0 then
		return nil, nil, 1
	end

	local row1 = rows[1]
	if type(row1) ~= "table" then
		return nil, nil, 1
	end

	local firstCell = M.Trim(tostring(row1[1] or ""))
	local startRow = 1
	local headerSrcCol = nil
	local headerDstCol = nil
	local bestDstScore = 0

	if tonumber(firstCell) == nil then
		startRow = 2
		local targetJa3 = targetLangMeta and string.lower(tostring(targetLangMeta.ja3Value or "")) or ""
		local targetCode = targetLangMeta and string.lower(tostring(targetLangMeta.code or "")) or ""
		local targetPrompt = targetLangMeta and string.lower(tostring(targetLangMeta.promptName or "")) or ""

		for colIdx = 2, #row1 do
			local h = string.lower(M.Trim(tostring(row1[colIdx] or "")))
			if h ~= "" then
				if h == "text" or h == "original" or h == "source" or h == "english" or h == "en" or h == "orig"
					or h == "source_text" or h == "original_text" or h == "english_text" then
					if not headerSrcCol then
						headerSrcCol = colIdx
					end
				elseif h == "translation" or h == "translated" or h == "target" or h == "trans"
					or (targetJa3 ~= "" and h == targetJa3)
					or (targetCode ~= "" and h == targetCode)
					or (targetPrompt ~= "" and h == targetPrompt) then
					if bestDstScore < 10 then
						bestDstScore = 10
						headerDstCol = colIdx
					end
				elseif h:find("translation", 1, true) or h:find("translated", 1, true)
					or (targetJa3 ~= "" and h:find(targetJa3, 1, true))
					or (targetPrompt ~= "" and h:find(targetPrompt, 1, true)) then
					local score = (h:find("female", 1, true) or h:find("_f", 1, true)) and 4 or 7
					if score > bestDstScore then
						bestDstScore = score
						headerDstCol = colIdx
					end
				end
			end
		end

		if headerDstCol then
			return headerSrcCol, headerDstCol, startRow
		end
	end

	-- Inferência pelos primeiros registros numéricos válidos
	local inspected = 0
	local c2Valid, c3Valid, c5Valid = 0, 0, 0
	local c2Diff3, c2Diff5 = 0, 0

	local function is_non_gender_text(val)
		if val == "" then return false end
		local low = string.lower(val)
		if low == "m" or low == "f" or low == "male" or low == "female" or low == "n/a" then
			return false
		end
		return M.IsTranslatableText(val)
	end

	local maxIdx = math.min(#rows, startRow + 120)
	for i = startRow, maxIdx do
		local r = rows[i]
		if type(r) == "table" and tonumber(M.Trim(tostring(r[1] or ""))) ~= nil then
			inspected = inspected + 1
			local s2 = M.Trim(tostring(r[2] or ""))
			local s3 = M.Trim(tostring(r[3] or ""))
			local s5 = M.Trim(tostring(r[5] or ""))

			local v2 = is_non_gender_text(s2)
			local v3 = is_non_gender_text(s3)
			local v5 = is_non_gender_text(s5)

			if v2 then c2Valid = c2Valid + 1 end
			if v3 then
				c3Valid = c3Valid + 1
				if v2 and string.lower(s2) ~= string.lower(s3) then
					c2Diff3 = c2Diff3 + 1
				end
			end
			if v5 then
				c5Valid = c5Valid + 1
				if v2 and string.lower(s2) ~= string.lower(s5) then
					c2Diff5 = c2Diff5 + 1
				end
			end
			if inspected >= 30 then
				break
			end
		end
	end

	if c2Valid > 0 and c3Valid > 0 and (c2Diff3 >= c2Diff5 or c3Valid >= c5Valid) then
		return 2, 3, startRow
	elseif c2Valid > 0 and c5Valid > 0 then
		return 2, 5, startRow
	elseif c3Valid > 0 then
		return 2, 3, startRow
	elseif c5Valid > 0 then
		return 2, 5, startRow
	elseif c2Valid > 0 then
		return nil, 2, startRow
	end

	return headerSrcCol, nil, startRow
end

local function scan_lua_translation_overrides(src, outIdToTrans)
	if type(src) ~= "string" or not src:find("TranslationTable", 1, true) then
		return
	end
	if not M.ParseLuaStringAt or not M.SkipWsAndComments then
		return
	end

	local pos = 1
	local len = #src
	while pos <= len do
		local mStart, idStr, eqEnd = src:match("()TranslationTable%s*%[%s*(%d+)%s*%]%s*=%s*()", pos)
		if not mStart then
			break
		end
		local prevByte = mStart > 1 and src:byte(mStart - 1) or 32
		local isWordChar = (prevByte >= 48 and prevByte <= 57)
			or (prevByte >= 65 and prevByte <= 90)
			or (prevByte >= 97 and prevByte <= 122)
			or prevByte == 95
		if isWordChar then
			pos = mStart + 1
		else
			local cur = M.SkipWsAndComments(src, eqEnd)
			local strVal, afterStr = M.ParseLuaStringAt(src, cur)
			if type(strVal) == "string" and strVal ~= "" and M.IsTranslatableText(strVal) then
				outIdToTrans[idStr] = strVal
			end
			pos = (afterStr and afterStr > cur) and afterStr or (eqEnd + 1)
		end
	end
end

local function sample_and_verify_language(rows, startRow, dstCol, targetLangMeta, fileLang)
	if type(rows) ~= "table" or not dstCol then return false end
	if fileLang and is_cjk_text(fileLang.display) and is_cjk_text(targetLangMeta.display) then
		if not M.LanguagesMatch(fileLang.code, targetLangMeta.code, true) then
			return false
		end
	end

	local longSamples = {}
	local shortSamples = {}
	local seen = {}
	local limit = math.min(#rows, startRow + MAX_SAMPLE_SCAN_ROWS)

	for i = startRow, limit do
		local r = rows[i]
		if type(r) == "table" and tonumber(M.Trim(tostring(r[1] or ""))) ~= nil then
			local txt = tostring(r[dstCol] or "")
			if txt ~= "" and not seen[txt] and M.IsTranslatableText(txt) then
				seen[txt] = true
				if #txt >= 16 then
					longSamples[#longSamples + 1] = { sourceText = txt }
					if #longSamples >= 80 then break end
				elseif #shortSamples < 40 then
					shortSamples[#shortSamples + 1] = { sourceText = txt }
				end
			end
		end
	end

	local samples = (#longSamples >= 12) and longSamples or {}
	if #samples == 0 then
		for _, v in ipairs(longSamples) do samples[#samples + 1] = v end
		for _, v in ipairs(shortSamples) do
			samples[#samples + 1] = v
			if #samples >= 80 then break end
		end
	end

	if #samples == 0 then
		return false
	end

	local detected = M.DetectLanguageFromEntries(samples)
	if not detected then
		return false
	end
	if not M.LanguagesMatch(detected.code, targetLangMeta.code, false) then
		return false
	end
	if fileLang and fileLang.code:sub(1, 2) == "zh" and targetLangMeta.code:sub(1, 2) == "zh" then
		return M.LanguagesMatch(fileLang.code, targetLangMeta.code, true)
	end
	return true
end

local function collect_t_objects_from_items(modDef, idToSource)
	if type(modDef) ~= "table" or type(modDef.items) ~= "table" then return end
	local isT = rawget(_ENV, "IsT")
	local tGetId = rawget(_ENV, "TGetID")
	if not isT or not tGetId then return end

	local visited = {}
	local function visit(tbl, depth)
		if depth > 14 or type(tbl) ~= "table" or visited[tbl] then return end
		visited[tbl] = true

		if isT(tbl) then
			local numId = tGetId(tbl)
			local txt = nil
			if type(tbl[1]) == "number" and type(tbl[2]) == "string" then
				txt = tbl[2]
			elseif type(tbl[1]) == "string" then
				txt = tbl[1]
			end
			if type(numId) == "number" and type(txt) == "string" and M.IsTranslatableText(txt) then
				local idStr = tostring(numId)
				if not idToSource[idStr] then
					idToSource[idStr] = txt
				end
			end
			return
		end

		for k, v in pairs(tbl) do
			if k ~= "mod" and k ~= "__index" and k ~= "env" and k ~= "Container" and type(v) == "table" then
				visit(v, depth + 1)
			end
		end
	end

	for _, item in ipairs(modDef.items) do
		visit(item, 0)
	end
end

local function compute_mod_signature(targetLangMeta, settings, candidateMods)
	local ids = {}
	for _, c in ipairs(candidateMods) do
		ids[#ids + 1] = tostring(c.id) .. ":" .. (c.isActive and "1" or "0")
	end
	table.sort(ids)
	return tostring(targetLangMeta.code) .. "|" .. tostring(settings.scanScope or "active") .. "|" .. table.concat(ids, ",")
end

-- ============================================================================
-- Construtor Principal do Glossário Manual de Outros Mods
-- ============================================================================

function M.BuildManualModGlossary(targetLangMeta, settings, preScannedReports, forceRebuild)
	local s = settings or M.LoadSettings()
	targetLangMeta = targetLangMeta or M.ResolveLanguage(s.targetLanguage)

	local modsLoaded = rawget(_ENV, "ModsLoaded") or {}
	local modsList = rawget(_ENV, "ModsList") or modsLoaded
	local activeIds = {}
	for _, m in ipairs(modsLoaded) do
		if type(m) == "table" and m.id then
			activeIds[m.id] = true
		end
	end

	local candidateMods = {}
	local seenModIds = {}

	for _, m in ipairs(modsLoaded) do
		if type(m) == "table" and m.id and not seenModIds[m.id] and not M.IsCompanionOrSelfMod(m) then
			seenModIds[m.id] = true
			candidateMods[#candidateMods + 1] = { modDef = m, id = m.id, isActive = true }
		end
	end

	for _, m in ipairs(modsList) do
		if type(m) == "table" and m.id and not seenModIds[m.id] and not M.IsCompanionOrSelfMod(m) then
			local hasLocTables = (type(m.loctables) == "table" and #m.loctables > 0)
			if s.scanScope == "all" or hasLocTables then
				seenModIds[m.id] = true
				candidateMods[#candidateMods + 1] = { modDef = m, id = m.id, isActive = activeIds[m.id] == true }
			end
		end
	end

	local modSignature = compute_mod_signature(targetLangMeta, s, candidateMods)
	if not forceRebuild and M.CachedManualGlossary and M.CachedManualGlossary.signature == modSignature then
		return M.CachedManualGlossary
	end

	local sleepFn = rawget(_ENV, "Sleep")
	local loadCsv = rawget(_ENV, "LoadCSV")
	local preScannedIds = {}
	local idToSource = {}

	-- Passo 1: Constrói índice id -> texto original para cruzar CSVs de 2 colunas e overrides em Lua
	if type(preScannedReports) == "table" then
		for _, rep in ipairs(preScannedReports) do
			if type(rep) == "table" and rep.id then
				preScannedIds[rep.id] = true
				if type(rep.entries) == "table" then
					for _, e in ipairs(rep.entries) do
						if type(e) == "table" and e.numId and type(e.sourceText) == "string" and e.sourceText ~= "" then
							local idStr = tostring(e.numId)
							if not idToSource[idStr] then
								idToSource[idStr] = e.sourceText
							end
						end
					end
				end
			end
		end
	end

	-- Monta mods inativos candidatos e indexa arquivos Lua de mods ativos não presentes em preScannedReports
	local luaSrcCacheByMod = {}
	for _, cand in ipairs(candidateMods) do
		local modDef = cand.modDef
		if not modDef.mounted and type(modDef.MountContent) == "function" then
			pcall(modDef.MountContent, modDef)
		end

		if cand.isActive then
			if not preScannedIds[cand.id] then
				collect_t_objects_from_items(modDef, idToSource)
			end
			if type(modDef.content_path) == "string" and modDef.content_path ~= "" and M.AsyncListFiles and M.AsyncFileToString then
				local err, luaFiles = M.AsyncListFiles(modDef.content_path, "*.lua", "recursive")
				if not err and type(luaFiles) == "table" then
					local luaEntries = {}
					local cachedSrcs = {}
					for idx, filePath in ipairs(luaFiles) do
						local lowName = string.lower(tostring(filePath))
						if not lowName:find("metadata%.lua$") then
							local fErr, src = M.AsyncFileToString(filePath)
							if not fErr and type(src) == "string" and #src > 0 then
								if not preScannedIds[cand.id] and M.ScanLuaSourceForTs then
									M.ScanLuaSourceForTs(src, luaEntries)
								end
								if src:find("TranslationTable", 1, true) then
									cachedSrcs[#cachedSrcs + 1] = src
								end
							end
						end
						if sleepFn and (idx % 12 == 0) then
							sleepFn(0)
						end
					end
					for idStr, item in pairs(luaEntries) do
						if not idToSource[idStr] and type(item.sourceText) == "string" then
							idToSource[idStr] = item.sourceText
						end
					end
					if #cachedSrcs > 0 then
						luaSrcCacheByMod[cand.id] = cachedSrcs
					end
				end
			end
		end
	end

	-- Coleta votos de tradução: exactVotes[src][dst] = weight
	local exactVotes = {}
	local sourceModsUsed = {}
	local totalRawPairs = 0

	local function record_pair(src, dst, weight, modId)
		if type(src) ~= "string" or type(dst) ~= "string" then return end
		local trimSrc = M.Trim(src)
		local trimDst = M.Trim(dst)
		if trimSrc == "" or trimDst == "" then return end
		if #trimSrc > 300 or #trimDst > 500 then return end
		if string.lower(trimSrc) == string.lower(trimDst) then return end
		if not M.IsTranslatableText(trimSrc) or not M.IsTranslatableText(trimDst) then return end

		local bucket = exactVotes[src]
		if not bucket then
			bucket = {}
			exactVotes[src] = bucket
		end
		bucket[dst] = (bucket[dst] or 0) + weight
		totalRawPairs = totalRawPairs + 1
		if modId then
			sourceModsUsed[modId] = true
		end
	end

	-- Passo 2a: Coleta traduções manuais dos CSVs (loctables + *.csv extras)
	local pendingTargetCsvs = {}
	local deferredNonTargetCsvs = {}

	for _, cand in ipairs(candidateMods) do
		local modDef = cand.modDef
		local seenCsvPaths = {}
		local csvSpecs = {}

		if type(modDef.loctables) == "table" then
			for _, lt in ipairs(modDef.loctables) do
				if type(lt) == "table" and type(lt.filename) == "string" and lt.filename ~= "" then
					local csvPath = lt.filename
					if not csvPath:find("^Mod/") and not csvPath:find(":") and type(modDef.content_path) == "string" then
						csvPath = modDef.content_path .. csvPath
					end
					local norm = normalize_path(csvPath)
					if norm ~= "" and not seenCsvPaths[norm] then
						seenCsvPaths[norm] = true
						csvSpecs[#csvSpecs + 1] = { path = csvPath, declared = lt.language }
					end
				end
			end
		end

		if (cand.isActive or s.scanScope == "all") and type(modDef.content_path) == "string" and modDef.content_path ~= "" and M.AsyncListFiles then
			local cErr, extraCsvs = M.AsyncListFiles(modDef.content_path, "*.csv", "recursive")
			if not cErr and type(extraCsvs) == "table" then
				for _, csvPath in ipairs(extraCsvs) do
					local norm = normalize_path(csvPath)
					if norm ~= "" and not seenCsvPaths[norm] then
						seenCsvPaths[norm] = true
						csvSpecs[#csvSpecs + 1] = { path = csvPath, declared = nil }
					end
				end
			end
		end

		if type(loadCsv) == "function" then
			for _, spec in ipairs(csvSpecs) do
				local declaredLang = M.ResolveJa3Language(spec.declared)
				local fileLang = detect_lang_from_filename(spec.path)
				local decision = "skip" -- "accept", "sample", "skip"
				local exactCodeBonus = 0

				if declaredLang then
					if M.LanguagesMatch(declaredLang.code, targetLangMeta.code, true) then
						decision = "accept"
						if string.lower(declaredLang.code) == string.lower(targetLangMeta.code) then
							exactCodeBonus = 1
						end
					elseif declaredLang.code == "en" and targetLangMeta.code ~= "en" then
						if not fileLang or fileLang.code == "en" or M.LanguagesMatch(fileLang.code, targetLangMeta.code, true) then
							decision = "sample"
						end
					end
				else
					if fileLang then
						if M.LanguagesMatch(fileLang.code, targetLangMeta.code, true) then
							decision = "accept"
							if string.lower(fileLang.code) == string.lower(targetLangMeta.code) then
								exactCodeBonus = 1
							end
						elseif fileLang.code == "en" and targetLangMeta.code ~= "en" then
							decision = "sample"
						end
					else
						decision = "sample"
					end
				end

				if decision ~= "skip" then
					local rows = {}
					pcall(loadCsv, spec.path, rows, nil, false)
					if #rows > 0 and #rows <= MAX_CSV_ROWS then
						local srcCol, dstCol, startRow = detect_csv_columns(rows, targetLangMeta)
						local accepted = false
						if decision == "accept" then
							accepted = (dstCol ~= nil)
						else
							if dstCol ~= nil and sample_and_verify_language(rows, startRow, dstCol, targetLangMeta, fileLang) then
								accepted = true
							end
						end

						if accepted then
							pendingTargetCsvs[#pendingTargetCsvs + 1] = {
								modId = cand.id,
								isActive = cand.isActive,
								weight = (cand.isActive and 3 or 1) + exactCodeBonus,
								rows = rows,
								srcCol = srcCol,
								dstCol = dstCol,
								startRow = startRow,
							}
							-- Se esse CSV tem coluna de fonte original (diferente de dstCol), já preenche idToSource
							if srcCol and srcCol ~= dstCol then
								for i = startRow, #rows do
									local r = rows[i]
									if type(r) == "table" then
										local idStr = M.Trim(tostring(r[1] or ""))
										if idStr ~= "" and not idToSource[idStr] and tonumber(idStr) ~= nil then
											local srcTxt = tostring(r[srcCol] or "")
											if srcTxt ~= "" and M.IsTranslatableText(srcTxt) then
												idToSource[idStr] = srcTxt
											end
										end
									end
									if sleepFn and (i % 3000 == 0) then
										sleepFn(0)
									end
								end
							end
						elseif srcCol == 2 or dstCol == 2 then
							-- Guarda para complementar idToSource a partir de CSVs em inglês caso necessário
							local langForSeed = declaredLang or fileLang
							if langForSeed and langForSeed.code == "en" and targetLangMeta.code ~= "en" then
								deferredNonTargetCsvs[#deferredNonTargetCsvs + 1] = {
									rows = rows,
									startRow = startRow,
									col = srcCol or 2,
								}
							end
						end
					end
				elseif (declaredLang and declaredLang.code == "en") or (fileLang and fileLang.code == "en") then
					local rows = {}
					pcall(loadCsv, spec.path, rows, nil, false)
					if #rows > 0 and #rows <= MAX_CSV_ROWS then
						local srcCol, _, startRow = detect_csv_columns(rows, targetLangMeta)
						deferredNonTargetCsvs[#deferredNonTargetCsvs + 1] = {
							rows = rows,
							startRow = startRow,
							col = srcCol or 2,
						}
					end
				end
			end
		end
	end

	-- Complementa idToSource a partir de CSVs fonte (ex: English.csv)
	for _, seed in ipairs(deferredNonTargetCsvs) do
		for i = seed.startRow, #seed.rows do
			local r = seed.rows[i]
			if type(r) == "table" then
				local idStr = M.Trim(tostring(r[1] or ""))
				if idStr ~= "" and not idToSource[idStr] and tonumber(idStr) ~= nil then
					local srcTxt = tostring(r[seed.col] or "")
					if srcTxt ~= "" and M.IsTranslatableText(srcTxt) then
						idToSource[idStr] = srcTxt
					end
				end
			end
			if sleepFn and (i % 3000 == 0) then
				sleepFn(0)
			end
		end
	end

	-- Agora processa os CSVs aceitos usando idToSource já enriquecido
	for _, item in ipairs(pendingTargetCsvs) do
		local rows = item.rows
		local srcCol = item.srcCol
		local dstCol = item.dstCol
		for i = item.startRow, #rows do
			local r = rows[i]
			if type(r) == "table" then
				local idStr = M.Trim(tostring(r[1] or ""))
				if tonumber(idStr) ~= nil then
					local dst = tostring(r[dstCol] or "")
					if dst == "" and dstCol == 3 and type(r[5]) == "string" and r[5] ~= "" then
						dst = r[5]
					end
					local src = ""
					if srcCol and type(r[srcCol]) == "string" and r[srcCol] ~= "" then
						src = r[srcCol]
					elseif idToSource[idStr] then
						src = idToSource[idStr]
					end
					if src ~= "" and dst ~= "" then
						record_pair(src, dst, item.weight, item.modId)
					end
				end
			end
			if sleepFn and (i % 1500 == 0) then
				sleepFn(0)
			end
		end
	end

	-- Passo 2b: Overrides manuais TranslationTable[id] = "..." em .lua de outros mods ativos
	for modId, srcs in pairs(luaSrcCacheByMod) do
		local modOverrides = {}
		for _, srcCode in ipairs(srcs) do
			scan_lua_translation_overrides(srcCode, modOverrides)
		end
		if next(modOverrides) ~= nil then
			local sampleList = {}
			for _, dstVal in pairs(modOverrides) do
				sampleList[#sampleList + 1] = { sourceText = dstVal }
				if #sampleList >= 60 then break end
			end
			local detected = M.DetectLanguageFromEntries(sampleList)
			if detected and M.LanguagesMatch(detected.code, targetLangMeta.code, false) then
				for idStr, dstVal in pairs(modOverrides) do
					local srcVal = idToSource[idStr]
					if srcVal then
						record_pair(srcVal, dstVal, 3, modId)
					end
				end
			end
		end
	end

	-- Passo 2c: Entradas pré-existentes não-IA no _G.TranslationTable
	local transTable = rawget(_ENV, "TranslationTable")
	if type(transTable) == "table" then
		local origMap = type(M.OriginalTranslationTable) == "table" and M.OriginalTranslationTable or {}
		local appliedMap = type(M.AppliedTranslationKeys) == "table" and M.AppliedTranslationKeys or {}
		local activeIdMap = type(M.ActiveIdMap) == "table" and M.ActiveIdMap or {}
		local engineCandidates = {}
		local engineSamples = {}

		for idStr, srcVal in pairs(idToSource) do
			local numId = tonumber(idStr)
			if numId then
				local candidateVal = nil
				local origVal = origMap[numId]
				if origVal ~= nil then
					if type(origVal) == "string" and origVal ~= "" then
						candidateVal = origVal
					end
				elseif not appliedMap[idStr] then
					local curVal = transTable[numId]
					if type(curVal) == "string" and curVal ~= "" and activeIdMap[idStr] ~= curVal then
						candidateVal = curVal
					end
				end
				if candidateVal and string.lower(M.Trim(candidateVal)) ~= string.lower(M.Trim(srcVal)) and M.IsTranslatableText(candidateVal) then
					engineCandidates[#engineCandidates + 1] = { src = srcVal, dst = candidateVal }
					if #engineSamples < 60 then
						engineSamples[#engineSamples + 1] = { sourceText = candidateVal }
					end
				end
			end
		end

		if #engineCandidates > 0 then
			local detected = M.DetectLanguageFromEntries(engineSamples)
			if detected and M.LanguagesMatch(detected.code, targetLangMeta.code, false) then
				for _, pair in ipairs(engineCandidates) do
					record_pair(pair.src, pair.dst, 2, "_engine_table")
				end
			end
		end
	end

	-- Passo 3: Consolida votos, resolve exactMap e constrói índice de frases/n-gramas + CJK
	local exactMap = {}
	local exactCount = 0
	local phraseCandidates = {}
	local strippedExactCandidates = {}

	local function resolve_bucket_winner(dstVotes)
		local bestDst, bestScore = nil, -1
		local secondScore = 0
		for dst, sc in pairs(dstVotes) do
			if sc > bestScore or (sc == bestScore and (not bestDst or dst < bestDst)) then
				secondScore = bestScore
				bestScore = sc
				bestDst = dst
			elseif sc > secondScore then
				secondScore = sc
			end
		end
		if not bestDst then return nil, 0, true end
		-- Conflito real se houver empate ou tradução alternativa muito forte (>50% do vencedor e mesmo nível)
		local conflict = false
		if secondScore > 0 and secondScore == bestScore then
			conflict = true
		elseif secondScore >= 3 and secondScore >= (bestScore * 0.6) then
			conflict = true
		end
		return bestDst, bestScore, conflict
	end

	local rawSrcKeys = {}
	for src in pairs(exactVotes) do
		rawSrcKeys[#rawSrcKeys + 1] = src
	end
	table.sort(rawSrcKeys)

	for _, src in ipairs(rawSrcKeys) do
		local dstVotes = exactVotes[src]
		local bestDst, bestScore, conflict = resolve_bucket_winner(dstVotes)
		if bestDst and placeholders_compatible(src, bestDst) then
			if exactCount < MAX_EXACT_ENTRIES then
				exactMap[src] = { dst = bestDst, conflict = conflict, score = bestScore }
				exactCount = exactCount + 1
			end

			local cleanSrc = strip_formatting_tags_only(src)
			local cleanDst = strip_formatting_tags_only(bestDst)
			if cleanSrc and cleanDst and string.lower(cleanSrc) ~= string.lower(cleanDst) then
				-- Indexa versão sem tags de formatação caso o original tivesse <color>/<image>
				if cleanSrc ~= src and not cleanSrc:find("<") and not cleanDst:find("<") then
					local sBucket = strippedExactCandidates[cleanSrc]
					if not sBucket then
						sBucket = {}
						strippedExactCandidates[cleanSrc] = sBucket
					end
					sBucket[cleanDst] = (sBucket[cleanDst] or 0) + math.max(1, bestScore - 1)
				end

				-- Candidato ao glossário de prompt para a IA
				local cjk = is_cjk_text(cleanSrc)
				local tokens = tokenize_words(cleanSrc)
				local wordCount = #tokens
				local eligibleForPhrase = false
				local normKey = nil

				if cjk then
					if #cleanSrc >= 2 and #cleanSrc <= 36 and #cleanDst >= 2 and #cleanDst <= 80 then
						eligibleForPhrase = true
						normKey = cleanSrc
						wordCount = 1
					end
				elseif wordCount >= 1 and wordCount <= 5 and #cleanSrc >= 2 and #cleanSrc <= 60 and #cleanDst >= 2 and #cleanDst <= 80 then
					if #cleanDst <= (#cleanSrc * 5 + 30) then
						normKey = normalize_phrase_from_tokens(tokens)
						if not (wordCount == 1 and GENERIC_STOPWORDS[normKey]) then
							eligibleForPhrase = true
						end
					end
				end

				if eligibleForPhrase and normKey and normKey ~= "" then
					local pBucket = phraseCandidates[normKey]
					if not pBucket then
						pBucket = { entries = {}, bestSrc = cleanSrc, isCjk = cjk, words = wordCount }
						phraseCandidates[normKey] = pBucket
					end
					pBucket.entries[cleanDst] = (pBucket.entries[cleanDst] or 0) + bestScore
					if #cleanSrc < #pBucket.bestSrc or (#cleanSrc == #pBucket.bestSrc and cleanSrc < pBucket.bestSrc) then
						pBucket.bestSrc = cleanSrc
					end
				end
			end
		end
	end

	-- Preenche exactMap com variantes sem tags de formatação onde não havia chave direta
	for cleanSrc, sBucket in pairs(strippedExactCandidates) do
		if not exactMap[cleanSrc] and exactCount < MAX_EXACT_ENTRIES then
			local bestDst, bestScore, conflict = resolve_bucket_winner(sBucket)
			if bestDst and placeholders_compatible(cleanSrc, bestDst) then
				exactMap[cleanSrc] = { dst = bestDst, conflict = conflict, score = bestScore }
				exactCount = exactCount + 1
			end
		end
	end

	local byPhrase = {}
	local cjkByFirstChar = {}
	local termCount = 0

	for normKey, pBucket in pairs(phraseCandidates) do
		local bestDst, bestScore = resolve_bucket_winner(pBucket.entries)
		if bestDst then
			local entry = {
				src = pBucket.bestSrc,
				dst = bestDst,
				words = pBucket.words,
				score = bestScore,
				isCjk = pBucket.isCjk,
			}
			byPhrase[normKey] = entry
			termCount = termCount + 1
			if pBucket.isCjk and #pBucket.bestSrc >= 3 then
				local first3 = pBucket.bestSrc:sub(1, 3)
				local list = cjkByFirstChar[first3]
				if not list then
					list = {}
					cjkByFirstChar[first3] = list
				end
				list[#list + 1] = entry
			end
		end
	end

	local sourceModsCount = 0
	for modId in pairs(sourceModsUsed) do
		if modId ~= "_engine_table" then
			sourceModsCount = sourceModsCount + 1
		end
	end
	if sourceModsCount == 0 and sourceModsUsed["_engine_table"] then
		sourceModsCount = 1
	end

	local glossary = {
		signature = modSignature,
		langCode = targetLangMeta.code,
		exactMap = exactMap,
		byPhrase = byPhrase,
		cjkByFirstChar = cjkByFirstChar,
		termCount = termCount,
		exactCount = exactCount,
		sourceModsCount = sourceModsCount,
	}

	M.CachedManualGlossary = glossary
	M.LastGlossaryStats = {
		langCode = targetLangMeta.code,
		termCount = termCount,
		exactCount = exactCount,
		sourceModsCount = sourceModsCount,
	}

	M.Log("Glossario manual (%s): %d termos de coerencia, %d correspondencias exatas (de %d mods/fontes).",
		targetLangMeta.code, termCount, exactCount, sourceModsCount)

	return glossary
end

function M.LookupExactManualTerm(glossary, sourceText)
	if type(glossary) ~= "table" or type(glossary.exactMap) ~= "table" or type(sourceText) ~= "string" then
		return nil
	end
	local entry = glossary.exactMap[sourceText]
	if type(entry) ~= "table" or entry.conflict or type(entry.dst) ~= "string" or entry.dst == "" then
		return nil
	end
	if not placeholders_compatible(sourceText, entry.dst) then
		return nil
	end
	return entry.dst
end

local function add_singular_candidates(word, out)
	local len = #word
	if len < 4 then return end
	if word:sub(-3) == "ies" and len >= 5 then
		out[#out + 1] = word:sub(1, -4) .. "y"
	end
	if word:sub(-2) == "es" and len >= 5 then
		out[#out + 1] = word:sub(1, -3)
	end
	if word:sub(-1) == "s" and word:sub(-2) ~= "ss" then
		out[#out + 1] = word:sub(1, -2)
	end
end

function M.FindRelevantGlossaryTerms(glossary, batchSources, maxTerms, maxChars)
	if type(glossary) ~= "table" or type(glossary.byPhrase) ~= "table" or type(batchSources) ~= "table" then
		return {}
	end
	maxTerms = tonumber(maxTerms) or 45
	maxChars = tonumber(maxChars) or 1800

	local byPhrase = glossary.byPhrase
	local cjkIndex = glossary.cjkByFirstChar or {}
	local hasCjk = next(cjkIndex) ~= nil
	local matched = {}

	local function register_match(entry)
		matched[entry] = (matched[entry] or 0) + 1
	end

	for _, src in ipairs(batchSources) do
		if type(src) == "string" and src ~= "" then
			local tokens = tokenize_words(src)
			local tCount = #tokens
			if tCount > 0 then
				for i = 1, tCount do
					local maxN = math.min(5, tCount - i + 1)
					local parts = {}
					for n = 1, maxN do
						local w = tokens[i + n - 1]
						parts[n] = w
						local phrase = table.concat(parts, " ", 1, n)
						local hit = byPhrase[phrase]
						if hit then
							register_match(hit)
						else
							local alts = {}
							add_singular_candidates(w, alts)
							for _, altW in ipairs(alts) do
								parts[n] = altW
								local altPhrase = table.concat(parts, " ", 1, n)
								local altHit = byPhrase[altPhrase]
								if altHit then
									register_match(altHit)
									break
								end
							end
							parts[n] = w
						end
					end
				end
			end

			if hasCjk then
				local plain = clean_text_for_matching(src)
				local pLen = #plain
				local seenCjk = {}
				for i = 1, pLen - 2 do
					local b1 = plain:byte(i)
					if b1 == 227 or (b1 >= 228 and b1 <= 237) then
						local key3 = plain:sub(i, i + 2)
						local bucket = cjkIndex[key3]
						if bucket then
							for _, entry in ipairs(bucket) do
								if not seenCjk[entry] and plain:find(entry.src, i, true) == i then
									seenCjk[entry] = true
									register_match(entry)
								end
							end
						end
					end
				end
			end
		end
	end

	local ranked = {}
	for entry, freq in pairs(matched) do
		ranked[#ranked + 1] = { entry = entry, freq = freq }
	end

	if #ranked == 0 then
		return {}
	end

	table.sort(ranked, function(a, b)
		if a.entry.words ~= b.entry.words then
			return a.entry.words > b.entry.words
		end
		if a.freq ~= b.freq then
			return a.freq > b.freq
		end
		if a.entry.score ~= b.entry.score then
			return a.entry.score > b.entry.score
		end
		return a.entry.src < b.entry.src
	end)

	local out = {}
	local totalChars = 0
	for _, item in ipairs(ranked) do
		local entry = item.entry
		local cost = #entry.src + #entry.dst + 12
		if #out >= maxTerms or (totalChars + cost) > maxChars then
			break
		end
		out[#out + 1] = { src = entry.src, dst = entry.dst }
		totalChars = totalChars + cost
	end

	return out
end
