-- ============================================================================
-- JA3 Tradutor IA - 03_StorageAndCache.lua
-- Persistência automática em disco (AppData/JA3TradutorIA), cache por texto e
-- injeção instantânea em memória (TranslationTable + ModItemOption + UI Live).
-- ============================================================================

local M = rawget(_ENV, "JA3TradutorIA")
if not M then
	M = {}
	rawset(_ENV, "JA3TradutorIA", M)
end

M.SettingsPath = M.DataDir .. "/settings.json"
M.ModMetaPath = M.DataDir .. "/mod_meta.json"
M.Settings = M.Settings or nil
M.LoadedLangCode = M.LoadedLangCode or nil
M.ActiveTextCache = M.ActiveTextCache or {}
M.ActiveIdMap = M.ActiveIdMap or {}
M.TranslatedModDescriptions = M.TranslatedModDescriptions or {}
M.TextCacheCount = M.TextCacheCount or 0
M.IdMapCount = M.IdMapCount or 0
M.ModMetaLoaded = M.ModMetaLoaded or false
M.KeyOwners = M.KeyOwners or {}
M.ModLangInfo = M.ModLangInfo or {}
M.OriginalTranslationTable = M.OriginalTranslationTable or {}
M.AppliedTranslationKeys = M.AppliedTranslationKeys or {}

local ORIG_NIL = {}

local function count_keys(t)
	if type(t) ~= "table" then return 0 end
	local n = 0
	for _ in pairs(t) do
		n = n + 1
	end
	return n
end

local function normalize_bool_map(tbl)
	local out = {}
	if type(tbl) == "table" then
		for k, v in pairs(tbl) do
			if v == true and type(k) == "string" and k ~= "" then
				out[k] = true
			end
		end
	end
	return out
end

function M.EnsureDataDir()
	if M.AsyncCreatePath then
		M.AsyncCreatePath(M.DataDir)
	end
end

function M.ReadJsonFile(path)
	if not M.AsyncFileToString then return nil, "Bridge indisponivel" end
	local err, content = M.AsyncFileToString(path)
	if err or not content or content == "" then
		return nil, tostring(err or "vazio")
	end
	return M.JsonDecode(content)
end

function M.WriteJsonFile(path, tbl, forceObject)
	if not M.AsyncStringToFile then return "Bridge indisponivel" end
	M.EnsureDataDir()
	if forceObject and type(tbl) == "table" then
		M.JsonObject(tbl)
	end
	local encoded = M.JsonEncode(tbl)
	return M.AsyncStringToFile(path, encoded)
end

function M.DefaultSettings()
	return {
		provider = "gemini",
		apiKey = "",
		apiKeys = { gemini = "" },
		model = "gemini-2.5-flash-lite",
		models = { gemini = "gemini-2.5-flash-lite" },
		customEndpoint = "http://localhost:8000/v1",
		targetLanguage = "auto",
		autoTranslate = true,
		scanScope = "active",
		excludedMods = {},
		selectedMods = {},
		forcedMods = {},
		ignoreTargetLanguage = true,
		ignoreGameLanguage = false,
		ignoredLanguages = {},
		lastSyncedScanScope = "active",
		lastSyncedIgnoreOption = "auto",
		useManualModTerms = true,
		lastSyncedUseManualModTerms = true,
		translateModDescriptions = true,
		autoTuneQuota = true,
		showHudBanner = true,
		detectedTier = "unknown",
		detectedTierSummary = "",
		tierSignature = "",
		batchSize = 35,
		minDelayMs = 1500,
		maxCharsPerBatch = 7500,
	}
end

function M.GetActiveApiKey(settings)
	local s = settings or M.Settings or M.DefaultSettings()
	local prov = string.lower(tostring(s.provider or "gemini"))
	if type(s.apiKeys) == "table" and type(s.apiKeys[prov]) == "string" and s.apiKeys[prov] ~= "" then
		return M.Trim(s.apiKeys[prov])
	end
	if type(s.apiKey) == "string" and s.apiKey ~= "" then
		return M.Trim(s.apiKey)
	end
	return ""
end

function M.SetActiveApiKey(key, providerOverride)
	local s = M.LoadSettings()
	local prov = string.lower(tostring(providerOverride or s.provider or "gemini"))
	local clean = M.Trim(tostring(key or ""))
	s.apiKeys = type(s.apiKeys) == "table" and s.apiKeys or {}
	s.apiKeys[prov] = clean
	if prov == string.lower(tostring(s.provider or "gemini")) then
		s.apiKey = clean
	end
	s.tierSignature = "" -- Força nova detecção Free vs Paga para a nova chave
	M.SaveSettings()
end

function M.GetActiveModel(settings)
	local s = settings or M.Settings or M.DefaultSettings()
	local prov = string.lower(tostring(s.provider or "gemini"))
	local meta = M.GetProviderMeta(prov)
	if type(s.model) == "string" and M.Trim(s.model) ~= "" then
		return M.Trim(s.model)
	end
	if type(s.models) == "table" and type(s.models[prov]) == "string" and M.Trim(s.models[prov]) ~= "" then
		return M.Trim(s.models[prov])
	end
	return meta.defaultModel
end

function M.SetActiveModel(modelName, providerOverride)
	local s = M.LoadSettings()
	local prov = string.lower(tostring(providerOverride or s.provider or "gemini"))
	local clean = M.Trim(tostring(modelName or ""))
	if clean == "" then return end
	s.models = type(s.models) == "table" and s.models or {}
	s.models[prov] = clean
	if prov == string.lower(tostring(s.provider or "gemini")) then
		s.model = clean
	end
	s.tierSignature = "" -- Recalibra lote/intervalo para o novo modelo (ex: flash-lite vs flash vs pro)
	M.SaveSettings()
end

function M.LoadSettings()
	if M.Settings then
		return M.Settings
	end

	local defaults = M.DefaultSettings()
	local disk = M.ReadJsonFile(M.SettingsPath)

	-- Fallback secundário via CurrentModStorageTable caso o arquivo JSON não exista ainda
	if type(disk) ~= "table" then
		local modStorage = rawget(_ENV, "CurrentModStorageTable")
		if type(modStorage) == "table" and type(modStorage.settingsBackup) == "table" then
			disk = modStorage.settingsBackup
		end
	end

	local hadLastSyncedScope = false
	local hadLastSyncedGlossary = false
	if type(disk) == "table" then
		hadLastSyncedScope = (disk.lastSyncedScanScope ~= nil)
		hadLastSyncedGlossary = (disk.lastSyncedUseManualModTerms ~= nil)
		for k, v in pairs(disk) do
			if v ~= nil then
				defaults[k] = v
			end
		end
	end

	defaults.apiKeys = type(defaults.apiKeys) == "table" and defaults.apiKeys or {}
	defaults.models = type(defaults.models) == "table" and defaults.models or {}
	defaults.excludedMods = normalize_bool_map(defaults.excludedMods)
	defaults.selectedMods = normalize_bool_map(defaults.selectedMods)
	defaults.forcedMods = normalize_bool_map(defaults.forcedMods)
	defaults.ignoredLanguages = normalize_bool_map(defaults.ignoredLanguages)
	defaults.ignoreTargetLanguage = (defaults.ignoreTargetLanguage ~= false)
	defaults.ignoreGameLanguage = (defaults.ignoreGameLanguage == true)
	defaults.useManualModTerms = (defaults.useManualModTerms ~= false)

	if M.NormalizeScanScope then
		defaults.scanScope = M.NormalizeScanScope(defaults.scanScope)
	elseif defaults.scanScope ~= "all" and defaults.scanScope ~= "selected" then
		defaults.scanScope = "active"
	end
	if not hadLastSyncedScope then
		defaults.lastSyncedScanScope = defaults.scanScope
	end
	if type(defaults.lastSyncedIgnoreOption) ~= "string" or defaults.lastSyncedIgnoreOption == "" then
		defaults.lastSyncedIgnoreOption = "auto"
	end
	if not hadLastSyncedGlossary then
		defaults.lastSyncedUseManualModTerms = defaults.useManualModTerms
	else
		defaults.lastSyncedUseManualModTerms = (defaults.lastSyncedUseManualModTerms ~= false)
	end

	local prov = string.lower(tostring(defaults.provider or "gemini"))
	defaults.provider = prov
	if type(defaults.apiKey) == "string" and defaults.apiKey ~= "" and (not defaults.apiKeys[prov] or defaults.apiKeys[prov] == "") then
		defaults.apiKeys[prov] = M.Trim(defaults.apiKey)
	elseif type(defaults.apiKeys[prov]) == "string" and defaults.apiKeys[prov] ~= "" and (not defaults.apiKey or defaults.apiKey == "") then
		defaults.apiKey = M.Trim(defaults.apiKeys[prov])
	end

	if type(defaults.model) == "string" and defaults.model ~= "" and (not defaults.models[prov] or defaults.models[prov] == "") then
		defaults.models[prov] = M.Trim(defaults.model)
	end

	M.Settings = defaults
	return M.Settings
end

function M.SaveSettings()
	if not M.Settings then return end
	M.Settings.excludedMods = normalize_bool_map(M.Settings.excludedMods)
	M.Settings.selectedMods = normalize_bool_map(M.Settings.selectedMods)
	M.Settings.forcedMods = normalize_bool_map(M.Settings.forcedMods)
	M.Settings.ignoredLanguages = normalize_bool_map(M.Settings.ignoredLanguages)

	M.JsonObject(M.Settings.apiKeys)
	M.JsonObject(M.Settings.models)
	M.JsonObject(M.Settings.excludedMods)
	M.JsonObject(M.Settings.selectedMods)
	M.JsonObject(M.Settings.forcedMods)
	M.JsonObject(M.Settings.ignoredLanguages)
	M.WriteJsonFile(M.SettingsPath, M.Settings, true)

	-- Salva backup compacto também no CurrentModStorageTable (limite 32 KB)
	local modStorage = rawget(_ENV, "CurrentModStorageTable")
	local writeModStorage = rawget(_ENV, "WriteModPersistentStorageTable")
	if type(modStorage) == "table" and type(writeModStorage) == "function" then
		modStorage.settingsBackup = {
			provider = M.Settings.provider,
			apiKey = M.Settings.apiKey,
			apiKeys = M.Settings.apiKeys,
			model = M.Settings.model,
			models = M.Settings.models,
			customEndpoint = M.Settings.customEndpoint,
			targetLanguage = M.Settings.targetLanguage,
			scanScope = M.Settings.scanScope,
			excludedMods = M.Settings.excludedMods,
			selectedMods = M.Settings.selectedMods,
			forcedMods = M.Settings.forcedMods,
			ignoreTargetLanguage = M.Settings.ignoreTargetLanguage,
			ignoreGameLanguage = M.Settings.ignoreGameLanguage,
			ignoredLanguages = M.Settings.ignoredLanguages,
			lastSyncedScanScope = M.Settings.lastSyncedScanScope,
			lastSyncedIgnoreOption = M.Settings.lastSyncedIgnoreOption,
			useManualModTerms = M.Settings.useManualModTerms,
			lastSyncedUseManualModTerms = M.Settings.lastSyncedUseManualModTerms,
			translateModDescriptions = M.Settings.translateModDescriptions,
			detectedTier = M.Settings.detectedTier,
			detectedTierSummary = M.Settings.detectedTierSummary,
			tierSignature = M.Settings.tierSignature,
			batchSize = M.Settings.batchSize,
			minDelayMs = M.Settings.minDelayMs,
			maxCharsPerBatch = M.Settings.maxCharsPerBatch,
		}
		pcall(writeModStorage)
	end
end

-- Sincroniza as opções nativas do menu Opções de Mods do JA3 com M.Settings
function M.SyncFromModOptions(fromApplyModOptions)
	local s = M.LoadSettings()
	local opts = rawget(_ENV, "CurrentModOptions")
	if not opts then
		return s, false, false
	end

	local changed = false
	local filtersChanged = false
	local prevLang = M.ResolveLanguage(s.targetLanguage).code

	local optAuto = opts.AutoTranslate
	if optAuto ~= nil and s.autoTranslate ~= optAuto then
		s.autoTranslate = optAuto
		changed = true
	end

	local optTarget = opts.TargetLanguage
	if type(optTarget) == "string" and optTarget ~= "" then
		local normTarget = M.IsAutoTargetLang(optTarget) and "auto" or optTarget
		if s.targetLanguage ~= normTarget then
			s.targetLanguage = normTarget
			changed = true
		end
	end

	local optProv = opts.AiProvider
	if type(optProv) == "string" and optProv ~= "" then
		local lowProv = string.lower(optProv)
		if s.provider ~= lowProv and M.Providers[lowProv] then
			s.provider = lowProv
			s.apiKey = (type(s.apiKeys) == "table" and s.apiKeys[lowProv]) or ""
			local savedModel = (type(s.models) == "table" and s.models[lowProv]) or M.Providers[lowProv].defaultModel
			s.model = savedModel
			s.tierSignature = ""
			changed = true
		end
	end

	local optModel = opts.AiModelPreset
	if type(optModel) == "string" and not M.IsAutoModelPreset(optModel) then
		if s.model ~= optModel then
			s.model = optModel
			s.models[s.provider] = optModel
			s.tierSignature = ""
			changed = true
		end
	end

	local optScope = opts.ScanScope
	if type(optScope) == "string" and optScope ~= "" then
		local normScope = M.NormalizeScanScope and M.NormalizeScanScope(optScope)
			or (M.IsAllModsScope(optScope) and "all" or (optScope == "selected" and "selected" or "active"))
		-- Só sobrescreve o escopo salvo no painel se o usuário realmente alterou ScanScope em Opções -> Mods
		if normScope ~= s.lastSyncedScanScope then
			s.lastSyncedScanScope = normScope
			if s.scanScope ~= normScope then
				s.scanScope = normScope
				filtersChanged = true
			end
			changed = true
		end
	end

	local optIgnore = opts.IgnoreModLanguage
	if type(optIgnore) == "string" and optIgnore ~= "" then
		local isAutoIgnore = (M.IsAutoIgnoreLang and M.IsAutoIgnoreLang(optIgnore)) or (optIgnore == "auto")
		if not isAutoIgnore and optIgnore ~= s.lastSyncedIgnoreOption then
			s.lastSyncedIgnoreOption = optIgnore
			if optIgnore == "game" then
				s.ignoreGameLanguage = true
				s.ignoreTargetLanguage = true
				s.ignoredLanguages = {}
			elseif optIgnore == "none" then
				s.ignoreGameLanguage = false
				s.ignoreTargetLanguage = true
				s.ignoredLanguages = {}
			else
				local resolvedIgnore = M.ResolveLanguage(optIgnore)
				s.ignoreGameLanguage = false
				s.ignoreTargetLanguage = true
				s.ignoredLanguages = {}
				if resolvedIgnore and resolvedIgnore.code then
					s.ignoredLanguages[resolvedIgnore.code] = true
				end
			end
			changed = true
			filtersChanged = true
		end
	end

	local optGlossary = opts.UseManualModTerms
	if optGlossary ~= nil then
		if fromApplyModOptions == true then
			if s.useManualModTerms ~= optGlossary or s.lastSyncedUseManualModTerms ~= optGlossary then
				s.useManualModTerms = optGlossary
				s.lastSyncedUseManualModTerms = optGlossary
				changed = true
				filtersChanged = true
			end
		else
			if optGlossary ~= s.lastSyncedUseManualModTerms then
				s.lastSyncedUseManualModTerms = optGlossary
				s.useManualModTerms = optGlossary
				changed = true
				filtersChanged = true
			elseif optGlossary ~= s.useManualModTerms then
				rawset(opts, "UseManualModTerms", s.useManualModTerms)
			end
		end
	end

	local optDesc = opts.TranslateModDescriptions
	if optDesc ~= nil and s.translateModDescriptions ~= optDesc then
		s.translateModDescriptions = optDesc
		changed = true
		filtersChanged = true
	end

	local optTune = opts.AutoTuneQuota
	if optTune ~= nil and s.autoTuneQuota ~= optTune then
		s.autoTuneQuota = optTune
		s.tierSignature = ""
		changed = true
	end

	local optHud = opts.ShowHudBanner
	if optHud ~= nil and s.showHudBanner ~= optHud then
		s.showHudBanner = optHud
		changed = true
	end

	if changed then
		M.SaveSettings()
	end

	local newLang = M.ResolveLanguage(s.targetLanguage).code
	return s, (prevLang ~= newLang), filtersChanged
end

-- ============================================================================
-- Metadados de Mods (Dono de cada chave + Idiomas detectados/oficiais)
-- e Avaliação Centralizada de Filtros de Mods e Idiomas Ignorados
-- ============================================================================

function M.LoadModMeta(forceReload)
	if M.ModMetaLoaded and not forceReload then
		return M.KeyOwners, M.ModLangInfo
	end
	M.ModMetaLoaded = true

	local disk = M.ReadJsonFile(M.ModMetaPath)
	if type(disk) == "table" then
		if type(disk.keyOwners) == "table" then
			for k, modId in pairs(disk.keyOwners) do
				if type(k) == "string" and type(modId) == "string" and modId ~= "" then
					M.KeyOwners[k] = modId
				end
			end
		end
		if type(disk.modLangs) == "table" then
			for modId, info in pairs(disk.modLangs) do
				if type(modId) == "string" and type(info) == "table" then
					local offMap = {}
					if type(info.official) == "table" then
						for ok, ov in pairs(info.official) do
							if type(ok) == "number" and type(ov) == "string" and ov ~= "" then
								offMap[ov] = true
							elseif type(ok) == "string" and ov == true then
								offMap[ok] = true
							end
						end
					end
					M.ModLangInfo[modId] = {
						source = type(info.source) == "string" and info.source or nil,
						official = offMap,
					}
				end
			end
		end
	end

	return M.KeyOwners, M.ModLangInfo
end

function M.SaveModMeta()
	local serializedLangs = M.JsonObject({})
	for modId, info in pairs(M.ModLangInfo) do
		if type(modId) == "string" and type(info) == "table" then
			local offMap = M.JsonObject({})
			if type(info.official) == "table" then
				for langCode, flag in pairs(info.official) do
					if flag == true and type(langCode) == "string" then
						offMap[langCode] = true
					end
				end
			end
			serializedLangs[modId] = M.JsonObject({
				source = info.source or "",
				official = offMap,
			})
		end
	end
	M.JsonObject(M.KeyOwners)
	M.WriteJsonFile(M.ModMetaPath, M.JsonObject({
		keyOwners = M.KeyOwners,
		modLangs = serializedLangs,
	}), true)
end

local function official_maps_equal(a, b)
	a = type(a) == "table" and a or {}
	b = type(b) == "table" and b or {}
	for k, v in pairs(a) do
		if v == true and b[k] ~= true then return false end
	end
	for k, v in pairs(b) do
		if v == true and a[k] ~= true then return false end
	end
	return true
end

function M.RegisterModScanMeta(reports)
	if type(reports) ~= "table" then return end
	M.LoadModMeta(false)

	local dirty = false
	for _, rep in ipairs(reports) do
		if type(rep) == "table" and type(rep.id) == "string" and rep.id ~= "" then
			local srcCode = type(rep.sourceLang) == "table" and rep.sourceLang.code or nil
			local offMap = normalize_bool_map(rep.officialLangs)
			local prev = M.ModLangInfo[rep.id]
			if not prev or prev.source ~= srcCode or not official_maps_equal(prev.official, offMap) then
				M.ModLangInfo[rep.id] = { source = srcCode, official = offMap }
				dirty = true
			end

			if type(rep.entries) == "table" then
				for _, e in ipairs(rep.entries) do
					if type(e) == "table" and type(e.key) == "string" and e.key ~= "" then
						if M.KeyOwners[e.key] ~= rep.id then
							M.KeyOwners[e.key] = rep.id
							dirty = true
						end
					end
				end
			end
		end
	end

	if dirty then
		M.SaveModMeta()
	end
end

function M.GetKeyOwnerModId(keyStr)
	if type(keyStr) ~= "string" or keyStr == "" then return nil end
	if keyStr:sub(1, 4) == "opt|" then
		return keyStr:match("^opt|([^|]+)|")
	elseif keyStr:sub(1, 5) == "desc|" then
		return keyStr:sub(6)
	end
	M.LoadModMeta(false)
	return M.KeyOwners[keyStr]
end

local function lang_matches_mod(checkMeta, sourceCode, officialMap)
	if type(checkMeta) ~= "table" or type(checkMeta.code) ~= "string" or checkMeta.code == "" then
		return false, false
	end
	if type(sourceCode) == "string" and sourceCode ~= "" then
		if M.LanguagesMatch(sourceCode, checkMeta.code, false) then
			return true, false
		end
	end
	if type(officialMap) == "table" then
		for offCode, isPresent in pairs(officialMap) do
			if isPresent == true and M.LanguagesMatch(offCode, checkMeta.code, true) then
				return true, true
			end
		end
	end
	return false, false
end

function M.EvaluateLanguageIgnore(sourceCode, officialMap, targetLangMeta, settings)
	local s = settings or M.LoadSettings()
	targetLangMeta = targetLangMeta or M.ResolveLanguage(s.targetLanguage)

	-- 1. Idioma destino da tradução (ativado por padrão)
	if s.ignoreTargetLanguage ~= false then
		local matched, byOfficial = lang_matches_mod(targetLangMeta, sourceCode, officialMap)
		if matched then
			return {
				ignored = true,
				reason = "target_lang",
				langMeta = targetLangMeta,
				byOfficial = byOfficial,
			}
		end
	end

	-- 2. Idioma atual do jogo (GetLanguage())
	if s.ignoreGameLanguage == true then
		local gameMeta = M.GetGameLanguage()
		local matched, byOfficial = lang_matches_mod(gameMeta, sourceCode, officialMap)
		if matched then
			return {
				ignored = true,
				reason = "game_lang",
				langMeta = gameMeta,
				byOfficial = byOfficial,
			}
		end
	end

	-- 3. Idiomas escolhidos pelo usuário para ignorar
	if type(s.ignoredLanguages) == "table" then
		for _, langMeta in ipairs(M.Languages) do
			if s.ignoredLanguages[langMeta.code] == true then
				local matched, byOfficial = lang_matches_mod(langMeta, sourceCode, officialMap)
				if matched then
					return {
						ignored = true,
						reason = "ignored_lang",
						langMeta = langMeta,
						byOfficial = byOfficial,
					}
				end
			end
		end
	end

	return { ignored = false }
end

function M.EvaluateModFilter(modId, sourceLangMeta, officialMap, targetLangMeta, settings)
	local s = settings or M.LoadSettings()
	targetLangMeta = targetLangMeta or M.ResolveLanguage(s.targetLanguage)
	modId = tostring(modId or "")

	if modId == "" then
		return { shouldTranslate = false, skipReason = "user_excluded" }
	end

	M.LoadModMeta(false)

	-- 1. Escolha manual de mods (escopo "selected" = allowlist; "active"/"all" = blocklist)
	if s.scanScope == "selected" then
		if not (type(s.selectedMods) == "table" and s.selectedMods[modId] == true) then
			return { shouldTranslate = false, skipReason = "not_selected" }
		end
	else
		if type(s.excludedMods) == "table" and s.excludedMods[modId] == true then
			return { shouldTranslate = false, skipReason = "user_excluded" }
		end
	end

	-- 2. Override explícito do usuário para forçar tradução deste mod mesmo que o idioma seja ignorado
	if type(s.forcedMods) == "table" and s.forcedMods[modId] == true then
		return { shouldTranslate = true, isForced = true }
	end

	-- 3. Regras de idioma ignorado (usa idioma detectado + loctables oficiais)
	local srcCode = (type(sourceLangMeta) == "table" and sourceLangMeta.code)
		or (type(sourceLangMeta) == "string" and sourceLangMeta)
		or nil
	local offMap = officialMap
	local cached = M.ModLangInfo[modId]
	if type(cached) == "table" then
		if not srcCode or srcCode == "" then
			srcCode = cached.source
		end
		if not offMap then
			offMap = cached.official
		end
	end

	local langEval = M.EvaluateLanguageIgnore(srcCode, offMap, targetLangMeta, s)
	if langEval.ignored then
		return {
			shouldTranslate = false,
			skipReason = langEval.reason,
			skipLangMeta = langEval.langMeta,
			skipByOfficialLoc = langEval.byOfficial,
		}
	end

	return { shouldTranslate = true }
end

function M.IsModAllowedForTranslation(modId, settings, targetLangMeta)
	local res = M.EvaluateModFilter(modId, nil, nil, targetLangMeta, settings)
	return res.shouldTranslate == true
end

-- ============================================================================
-- Cache de Traduções por Idioma (cache_<lang>.json + id_map_<lang>.json)
-- ============================================================================

function M.GetCacheFilePath(langCode)
	return M.DataDir .. "/cache_" .. tostring(langCode) .. ".json"
end

function M.GetIdMapFilePath(langCode)
	return M.DataDir .. "/id_map_" .. tostring(langCode) .. ".json"
end

function M.LoadLanguageDatabases(langCode, forceReload)
	langCode = langCode or M.ResolveLanguage(M.LoadSettings().targetLanguage).code
	if not forceReload and M.LoadedLangCode == langCode then
		return M.ActiveIdMap, M.ActiveTextCache
	end

	M.LoadModMeta(false)

	local textCache = M.ReadJsonFile(M.GetCacheFilePath(langCode))
	if type(textCache) ~= "table" then
		textCache = {}
	end

	local idMap = M.ReadJsonFile(M.GetIdMapFilePath(langCode))
	if type(idMap) ~= "table" then
		idMap = {}
	end

	M.LoadedLangCode = langCode
	M.ActiveTextCache = textCache
	M.ActiveIdMap = idMap
	M.TextCacheCount = count_keys(textCache)
	M.IdMapCount = count_keys(idMap)
	M.TranslatedModDescriptions = {}
	local s = M.LoadSettings()
	local targetMeta = M.ResolveLanguage(s.targetLanguage)
	for k, v in pairs(idMap) do
		if type(k) == "string" and k:sub(1, 5) == "desc|" and type(v) == "string" and v ~= "" then
			local modId = k:sub(6)
			if M.IsModAllowedForTranslation(modId, s, targetMeta) then
				M.TranslatedModDescriptions[modId] = v
			end
		end
	end

	M.Log("Banco de traducoes carregado (%s): %d textos em cache, %d IDs mapeados.",
		langCode, M.TextCacheCount, M.IdMapCount)
	return M.ActiveIdMap, M.ActiveTextCache
end

function M.RefreshGameUiTexts()
	local clearStyle = rawget(_ENV, "ClearTextStyleCache")
	if type(clearStyle) == "function" then
		pcall(clearStyle)
	end
	local term = rawget(_ENV, "terminal")
	local desktop = term and term.desktop
	local recUpdate = rawget(_ENV, "RecursiveUpdateTTexts")
	if desktop and type(recUpdate) == "function" then
		pcall(recUpdate, desktop)
	end
	local objMod = rawget(_ENV, "ObjModified")
	if type(objMod) == "function" then
		pcall(objMod, "PreGameButtons")
	end
end

-- Aplica uma chave "opt|<modId>|<optName>|<field>" ou "opt|<modId>|<optName>|Choice|<origChoice>" nas ModItemOption carregadas
local function apply_mod_option_entry(modsDict, key, translatedText)
	if type(modsDict) ~= "table" then return false end

	-- Caso 1: DisplayName ou Help
	local modId, optName, field = key:match("^opt|([^|]+)|([^|]+)|([^|]+)$")
	local choiceVal = nil
	if not modId then
		-- Caso 2: Escolhas de ModItemOptionChoice
		modId, optName, choiceVal = key:match("^opt|([^|]+)|([^|]+)|Choice|(.+)$")
	end

	if not modId or not optName then
		return false
	end

	local modDef = modsDict[modId]
	if not modDef then
		return false
	end

	-- Para choices, invalida o cache de propriedades do mod para o hook GetOptionMeta reconstruir a lista
	if choiceVal ~= nil then
		if type(modDef.options) == "table" and modDef.options.properties ~= nil then
			modDef.options.properties = nil
			return true
		end
		return false
	end

	local updated = false

	-- Função auxiliar para aplicar na opção
	local function update_option_item(item)
		if type(item) ~= "table" or item.name ~= optName then return end

		if field == "DisplayName" or field == "Help" then
			local curVal = rawget(item, field) or item[field]
			if type(curVal) == "string" then
				local origField = "__ja3tr_orig_" .. field
				if rawget(item, origField) == nil then
					rawset(item, origField, curVal)
				end
				if item[field] ~= translatedText then
					item[field] = translatedText
					updated = true
				end
			elseif curVal ~= nil then
				-- T(...) / Untranslated(...): preservado intacto para ser traduzido via hook GetOptionMeta
				updated = true
			end
		end
	end

	-- Aplica via GetOptionItems() ou modDef.items
	if type(modDef.GetOptionItems) == "function" then
		local ok, optItems = pcall(modDef.GetOptionItems, modDef)
		if ok and type(optItems) == "table" then
			for _, item in ipairs(optItems) do
				update_option_item(item)
			end
		end
	end

	if type(modDef.items) == "table" then
		for _, item in ipairs(modDef.items) do
			update_option_item(item)
		end
	end

	if updated and type(modDef.options) == "table" then
		modDef.options.properties = nil
	end
	return updated
end

-- Restaura o texto original de uma ModItemOption quando o mod passa a ser ignorado
local function revert_mod_option_entry(modsDict, key)
	if type(modsDict) ~= "table" then return false end
	local modId, optName, field = key:match("^opt|([^|]+)|([^|]+)|([^|]+)$")
	if not modId or not optName then
		-- Para choices, apenas invalida cache de propriedades do mod para o hook GetOptionMeta recriar
		local cModId = key:match("^opt|([^|]+)|")
		local cModDef = cModId and modsDict[cModId]
		if type(cModDef) == "table" and type(cModDef.options) == "table" then
			cModDef.options.properties = nil
			return true
		end
		return false
	end

	local modDef = modsDict[modId]
	if not modDef then
		return false
	end

	local reverted = false
	local function restore_option_item(item)
		if type(item) ~= "table" or item.name ~= optName then return end
		if field == "DisplayName" or field == "Help" then
			local origField = "__ja3tr_orig_" .. field
			local origVal = rawget(item, origField)
			if origVal ~= nil and item[field] ~= origVal then
				item[field] = origVal
				reverted = true
			end
		end
	end

	if type(modDef.GetOptionItems) == "function" then
		local ok, optItems = pcall(modDef.GetOptionItems, modDef)
		if ok and type(optItems) == "table" then
			for _, item in ipairs(optItems) do
				restore_option_item(item)
			end
		end
	end

	if type(modDef.items) == "table" then
		for _, item in ipairs(modDef.items) do
			restore_option_item(item)
		end
	end

	if reverted and type(modDef.options) == "table" then
		modDef.options.properties = nil
	end
	return reverted
end

local function apply_numeric_translation(transTable, numId, dstText)
	if M.OriginalTranslationTable[numId] == nil then
		local prev = transTable[numId]
		M.OriginalTranslationTable[numId] = (prev == nil) and ORIG_NIL or prev
	end
	if transTable[numId] ~= dstText then
		transTable[numId] = dstText
		return true
	end
	return false
end

local function revert_numeric_translation(transTable, numId)
	local orig = M.OriginalTranslationTable[numId]
	if orig == nil then
		return false
	end
	local targetVal = nil
	if orig ~= ORIG_NIL then
		targetVal = orig
	end
	if transTable[numId] ~= targetVal then
		transTable[numId] = targetVal
		return true
	end
	return false
end

-- Coleta chaves usadas por mods permitidos (evita reverter ID compartilhado entre um mod ignorado e um permitido)
local function collect_allowed_report_keys(s, targetMeta)
	local allowedKeys = {}
	if type(M.LastScanReports) == "table" then
		for _, rep in ipairs(M.LastScanReports) do
			if type(rep) == "table" and rep.id then
				local eval = M.EvaluateModFilter(rep.id, rep.sourceLang, rep.officialLangs, targetMeta, s)
				if eval.shouldTranslate and type(rep.entries) == "table" then
					for _, e in ipairs(rep.entries) do
						if type(e) == "table" and type(e.key) == "string" then
							allowedKeys[e.key] = true
						end
					end
				end
			end
		end
	end
	return allowedKeys
end

-- Injeta todas as traduções salvas permitidas em memória e reverte traduções de mods agora ignorados
function M.ApplySavedTranslationsToMemory(refreshUi)
	local s = M.LoadSettings()
	local targetMeta = M.ResolveLanguage(s.targetLanguage)
	local langCode = targetMeta.code
	local idMap = M.LoadLanguageDatabases(langCode, false)
	M.LoadModMeta(false)

	local transTable = rawget(_ENV, "TranslationTable")
	if type(transTable) ~= "table" then
		return 0
	end

	local modsDict = rawget(_ENV, "Mods")
	local allowedReportKeys = collect_allowed_report_keys(s, targetMeta)
	local appliedCount = 0
	local changedAny = false

	-- Reconstrói o mapa de descrições traduzidas respeitando os filtros ativos
	M.TranslatedModDescriptions = {}

	for k, v in pairs(idMap) do
		if type(v) == "string" and v ~= "" then
			local keyStr = tostring(k)
			local ownerModId = M.GetKeyOwnerModId(keyStr)
			local allowed = true
			if ownerModId and not allowedReportKeys[keyStr] then
				allowed = M.IsModAllowedForTranslation(ownerModId, s, targetMeta)
			end

			local numId = tonumber(keyStr)
			if allowed then
				if numId then
					if apply_numeric_translation(transTable, numId, v) then
						appliedCount = appliedCount + 1
						changedAny = true
					end
					M.AppliedTranslationKeys[keyStr] = true
				elseif keyStr:sub(1, 4) == "opt|" then
					if apply_mod_option_entry(modsDict, keyStr, v) then
						appliedCount = appliedCount + 1
						changedAny = true
					end
					M.AppliedTranslationKeys[keyStr] = true
				elseif keyStr:sub(1, 5) == "desc|" then
					local modId = keyStr:sub(6)
					if s.translateModDescriptions ~= false then
						M.TranslatedModDescriptions[modId] = v
						appliedCount = appliedCount + 1
						M.AppliedTranslationKeys[keyStr] = true
					else
						M.AppliedTranslationKeys[keyStr] = nil
					end
				end
			else
				-- Mod está ignorado pelos filtros atuais: reverte se estava aplicado anteriormente
				if M.AppliedTranslationKeys[keyStr] then
					if numId then
						if revert_numeric_translation(transTable, numId) then
							changedAny = true
						end
					elseif keyStr:sub(1, 4) == "opt|" then
						if revert_mod_option_entry(modsDict, keyStr) then
							changedAny = true
						end
					elseif keyStr:sub(1, 5) == "desc|" then
						changedAny = true
					end
					M.AppliedTranslationKeys[keyStr] = nil
				end
			end
		end
	end

	-- Garante também que chaves aplicadas antes mas ausentes no idMap atual (ex: troca de idioma) sejam revertidas
	for keyStr in pairs(M.AppliedTranslationKeys) do
		if idMap[keyStr] == nil then
			local numId = tonumber(keyStr)
			if numId then
				if revert_numeric_translation(transTable, numId) then
					changedAny = true
				end
			elseif keyStr:sub(1, 4) == "opt|" then
				if revert_mod_option_entry(modsDict, keyStr) then
					changedAny = true
				end
			elseif keyStr:sub(1, 5) == "desc|" then
				changedAny = true
			end
			M.AppliedTranslationKeys[keyStr] = nil
		end
	end

	-- Garante que subclasses tardias de ModItemOption estejam com o hook GetOptionMeta ativo
	if M.InstallOptionsHook then
		pcall(M.InstallOptionsHook)
	end

	-- Invalida cache de propriedades de opções dos mods para o hook GetOptionMeta refletir traduções ou reversões imediatamente
	if type(modsDict) == "table" then
		for modId, modDef in pairs(modsDict) do
			if type(modDef) == "table" and type(modDef.options) == "table" then
				if (appliedCount > 0 or changedAny) or not M.IsModAllowedForTranslation(modId, s, targetMeta) then
					modDef.options.properties = nil
				end
			end
		end
	end

	if refreshUi and (appliedCount > 0 or changedAny) then
		if M.ApplyModUiLocalization then
			pcall(M.ApplyModUiLocalization)
		end
		M.RefreshGameUiTexts()
	end

	return appliedCount
end

function M.ReapplyTranslationsWithCurrentFilters(refreshUi)
	return M.ApplySavedTranslationsToMemory(refreshUi)
end

-- Aplica e persiste imediatamente um lote recém-traduzido (ou recuperado do cache)
function M.CommitBatchTranslations(langCode, newIdPairs, newTextPairs, refreshUi, newKeyOwners)
	M.LoadLanguageDatabases(langCode, false)
	M.LoadModMeta(false)

	local s = M.LoadSettings()
	local targetMeta = M.ResolveLanguage(s.targetLanguage)
	local transTable = rawget(_ENV, "TranslationTable")
	local modsDict = rawget(_ENV, "Mods")
	local idDirty = false
	local textDirty = false
	local metaDirty = false

	if type(newKeyOwners) == "table" then
		for k, modId in pairs(newKeyOwners) do
			if type(k) == "string" and k ~= "" and type(modId) == "string" and modId ~= "" then
				if M.KeyOwners[k] ~= modId then
					M.KeyOwners[k] = modId
					metaDirty = true
				end
			end
		end
	end

	if type(newTextPairs) == "table" then
		for srcText, dstText in pairs(newTextPairs) do
			if type(srcText) == "string" and srcText ~= "" and type(dstText) == "string" and dstText ~= "" then
				if M.ActiveTextCache[srcText] == nil then
					M.TextCacheCount = M.TextCacheCount + 1
				end
				if M.ActiveTextCache[srcText] ~= dstText then
					M.ActiveTextCache[srcText] = dstText
					textDirty = true
				end
			end
		end
	end

	if type(newIdPairs) == "table" then
		for idKey, dstText in pairs(newIdPairs) do
			local keyStr = tostring(idKey)
			if keyStr ~= "" and type(dstText) == "string" and dstText ~= "" then
				if M.ActiveIdMap[keyStr] == nil then
					M.IdMapCount = M.IdMapCount + 1
				end
				if M.ActiveIdMap[keyStr] ~= dstText then
					M.ActiveIdMap[keyStr] = dstText
					idDirty = true
				end

				local ownerModId = M.GetKeyOwnerModId(keyStr)
				local allowed = (not ownerModId) or M.IsModAllowedForTranslation(ownerModId, s, targetMeta)
				if allowed then
					local numId = tonumber(keyStr)
					if numId and type(transTable) == "table" then
						apply_numeric_translation(transTable, numId, dstText)
						M.AppliedTranslationKeys[keyStr] = true
					elseif keyStr:sub(1, 4) == "opt|" then
						apply_mod_option_entry(modsDict, keyStr, dstText)
						M.AppliedTranslationKeys[keyStr] = true
					elseif keyStr:sub(1, 5) == "desc|" then
						if s.translateModDescriptions ~= false then
							M.TranslatedModDescriptions[keyStr:sub(6)] = dstText
							M.AppliedTranslationKeys[keyStr] = true
						end
					end
				end
			end
		end
	end

	if idDirty then
		M.WriteJsonFile(M.GetIdMapFilePath(langCode), M.ActiveIdMap, true)
	end
	if textDirty then
		M.WriteJsonFile(M.GetCacheFilePath(langCode), M.ActiveTextCache, true)
	end
	if metaDirty then
		M.SaveModMeta()
	end
	if refreshUi and (idDirty or textDirty) then
		if M.ApplyModUiLocalization then
			pcall(M.ApplyModUiLocalization)
		end
		M.RefreshGameUiTexts()
	end

	return idDirty or textDirty
end

-- Limpa o mapeamento de IDs do idioma atual (mantendo ou limpando o cache de textos)
function M.ClearLanguageCache(langCode, clearTextCacheToo)
	langCode = langCode or M.ResolveLanguage(M.LoadSettings().targetLanguage).code
	M.LoadLanguageDatabases(langCode, false)

	-- Restaura textos originais em TranslationTable
	local transTable = rawget(_ENV, "TranslationTable")
	if type(transTable) == "table" then
		for keyStr in pairs(M.AppliedTranslationKeys) do
			local numId = tonumber(keyStr)
			if numId then
				revert_numeric_translation(transTable, numId)
			end
		end
	end

	-- Restaura textos originais de ModItemOption antes de limpar
	local modsDict = rawget(_ENV, "Mods")
	if type(modsDict) == "table" then
		for _, modDef in pairs(modsDict) do
			if type(modDef) == "table" then
				if type(modDef.items) == "table" then
					for _, item in ipairs(modDef.items) do
						if type(item) == "table" then
							local origDisp = rawget(item, "__ja3tr_orig_DisplayName")
							if origDisp ~= nil then item.DisplayName = origDisp end
							local origHelp = rawget(item, "__ja3tr_orig_Help")
							if origHelp ~= nil then item.Help = origHelp end
						end
					end
				end
				if type(modDef.options) == "table" then
					modDef.options.properties = nil
				end
			end
		end
	end

	M.AppliedTranslationKeys = {}
	M.TranslatedModDescriptions = {}
	M.ActiveIdMap = {}
	M.IdMapCount = 0
	M.WriteJsonFile(M.GetIdMapFilePath(langCode), M.ActiveIdMap, true)

	if clearTextCacheToo then
		M.ActiveTextCache = {}
		M.TextCacheCount = 0
		M.WriteJsonFile(M.GetCacheFilePath(langCode), M.ActiveTextCache, true)
	end

	if M.ApplyModUiLocalization then
		pcall(M.ApplyModUiLocalization)
	end
	M.RefreshGameUiTexts()
end
