-- ============================================================================
-- JA3 Tradutor IA - 01b_UiLocalization.lua
-- Sistema de localização nativa da interface do próprio Mod: detecta o idioma
-- atual do Jagged Alliance 3 (GetLanguage()) e mantém 100% dos menus, botões,
-- opções de mod, HUD e diálogos no mesmo idioma do jogo em tempo real.
-- ============================================================================

local M = rawget(_ENV, "JA3TradutorIA")
if not M then
	M = {}
	rawset(_ENV, "JA3TradutorIA", M)
end

-- Mapeamento do valor interno de GetLanguage() do JA3 para nossa tabela de UI
local JA3_TO_UI_LANG = {
	Brazilian  = "pt",
	Portuguese = "pt",
	English    = "en",
	Spanish    = "es",
	Latam      = "es",
	French     = "fr",
	German     = "de",
	Russian    = "ru",
	Polish     = "pl",
	Indonesian = "id",
	Schinese   = "zh-CN",
	Tchinese   = "zh-TW",
	Italian    = "it",
	Japanese   = "ja",
	Koreana    = "ko",
	Turkish    = "tr",
	Ukrainian  = "uk",
}

local UI_STRINGS = {
	-- ========================================================================
	-- ENGLISH (Default / Fallback + GetLanguage() == "English")
	-- ========================================================================
	["en"] = {
		menu_button = "AI TRANSLATOR",
		hud_brand = "JA3 AI TRANSLATOR",
		mod_title = "JA3 AI Translator (Background Auto-Translator)",
		mod_desc = "Automatically detects installed/active Jagged Alliance 3 mods, identifies each mod's source language, and translates all texts in the background directly inside the game using AI (Google Gemini, OpenAI, OpenRouter, Groq, DeepSeek, Ollama, or LM Studio) without any external executable.\n\n• Automatically saves and restores all translations across sessions.\n• Automatically detects Free vs Paid API keys and tunes batch size & delay to prevent 429 quota errors.\n• In-game shortcut: press Ctrl+Shift+T (or click 'AI TRANSLATOR' in Mod Manager / Pause Menu).",
		mod_changes = "100% native in-game background translator, multi-language UI synced with game language, and automatic Free/Paid quota calibration.",

		opt_auto_name = "Auto-Translate in Background",
		opt_auto_help = "When enabled, automatically detects and translates pending mod texts in the background as soon as the mod is enabled or the game starts.",
		opt_lang_name = "Target Translation Language",
		opt_lang_help = "Choose which language mods will be translated into inside the game.",
		opt_choice_auto_lang = "Auto (Game Language)",
		opt_prov_name = "AI Provider",
		opt_prov_help = "AI engine used for translation. Press Ctrl+Shift+T (or click 'AI TRANSLATOR') to paste your API Key.",
		opt_model_name = "AI Model",
		opt_model_help = "Select 'Auto (Saved in Panel)' to use the model chosen in Ctrl+Shift+T, or pick a preset model directly.",
		opt_choice_auto_model = "Auto (Saved in Panel)",
		opt_scope_name = "Mods to Translate",
		opt_scope_help = "'Active Mods Only' translates mods enabled in your current profile. 'All Installed Mods' also pre-translates inactive mods.",
		opt_choice_scope_active = "Active Mods Only",
		opt_choice_scope_all = "All Installed Mods",
		opt_quota_name = "Auto-Tune Quota (Free vs Paid Key)",
		opt_quota_help = "Automatically detects whether your API key is Free Tier or Paid Tier and calibrates batch size and request delay to avoid HTTP 429 errors.",
		opt_desc_name = "Translate Mod Descriptions in MODS Menu",
		opt_desc_help = "Translates the titles and descriptions of mods in the in-game Mod Manager into your language.",
		opt_hud_name = "Show On-Screen Progress Indicator",
		opt_hud_help = "Displays a compact non-intrusive bar in the top-right corner while translating in the background and hides automatically when done.",

		badge_free = "[FREE TIER]",
		badge_paid = "[PAID TIER]",
		badge_local = "[LOCAL AI]",
		badge_invalid = "[INVALID KEY]",
		badge_auto = "[AUTO]",

		tier_free_fmt = "Free Tier • Batch: %d • Delay: %.1fs",
		tier_paid_fmt = "Paid Tier • High Speed • Batch: %d • Delay: %.2fs",
		tier_local_fmt = "Local Offline AI • No Quota Limit (Batch: %d)",
		tier_invalid = "Invalid or rejected API Key",
		tier_missing_key = "API Key not configured (Press Ctrl+Shift+T)",
		tier_unknown = "Waiting for automatic quota detection",
		provider_no_key_tag = " [No API Key]",

		btn_ok = "OK",
		btn_yes = "Yes",
		btn_cancel = "Cancel",
		key_not_set = "Not configured",
		key_set_short = "Configured (••••)",
		key_set_masked_fmt = "Configured (%s••••%s)",
		state_on = "Enabled",
		state_hidden = "Hidden",
		state_active = "Active",
		state_inactive = "Inactive",
		state_idle = "Ready",
		state_translating = "Translating...",

		status_init = "Initializing...",
		status_paused = "Paused",
		status_paused_user = "Paused by user",
		status_restarting = "Restarting scan...",
		status_switching_lang = "Switching target language...",
		status_clearing_cache = "Clearing cache...",
		hud_paused_detail_fmt = "%s (Ctrl+Shift+T to resume)",
		status_auto_off_fmt = "Auto-translate disabled (%d saved texts applied)",
		status_scanning = "Scanning installed mods...",
		hud_scanning_detail = "Checking mod texts and original languages...",
		status_no_mods = "No other translatable mods active right now",
		hud_no_mods_title = "No Pending Mods",
		hud_no_mods_detail = "Enable mods in Mod Manager and they will be translated automatically.",
		status_done_fmt = "100%% Translated (%d active texts in %s)",
		hud_all_done_title = "Mods 100% Translated!",
		hud_all_done_detail_fmt = "%d texts applied in %s.",
		status_need_key_fmt = "%d pending texts • Set API Key (Ctrl+Shift+T)",
		hud_need_key_title = "API Key Required",
		hud_need_key_detail_fmt = "%d new texts found! Press Ctrl+Shift+T to paste your API Key.",
		status_calibrating = "Checking API quota (Free vs Paid)...",
		hud_calibrating_title = "Calibrating API Quota...",
		hud_calibrating_detail_fmt = "%d new texts to translate into %s...",
		status_invalid_key = "Invalid API Key • Press Ctrl+Shift+T to fix",
		hud_invalid_key_title = "Invalid API Key",
		hud_invalid_key_detail = "Key rejected by provider. Press Ctrl+Shift+T to update.",
		status_batch_fmt = "%s: batch %d/%d (%d%%)",
		hud_batch_detail_fmt = "%s -> %s • Batch %d/%d (%d/%d texts)",
		hud_saved_live_fmt = "Saved live! %d/%d texts translated into %s",
		hud_paused_quota_title = "Translation Paused",
		hud_finished_title = "Translation Complete!",
		hud_finished_detail_fmt = "All active mods are translated into %s (%d saved texts).",

		err_429_daily = "Daily free quota reached on this model. Press Ctrl+Shift+T to switch model (e.g. gemini-2.5-flash <-> gemini-2.5-flash-lite).",
		wait_429_rpm_fmt = "Per-minute limit (429) • Auto-resuming in %ds...",
		wait_retry_fmt = "Reconnecting to AI (attempt %d/4)...",
		err_invalid_key_http_fmt = "Invalid or unauthorized API Key (%s). Check Ctrl+Shift+T.",

		panel_title_fmt = "JA3 AI TRANSLATOR v%s — Background Panel (Ctrl+Shift+T)",
		menu_1_pause_fmt = "1. [PAUSE] Pause Background Translation (%s)",
		menu_1_start = "1. [START] Translate / Scan Mods in Background Now",
		menu_2_status_fmt = "2. [STATUS] %s | Cache: %d texts",
		menu_3_key_fmt = "3. [API KEY] Paste or Change API Key (%s)",
		menu_4_prov_fmt = "4. [PROVIDER] AI Engine: %s",
		menu_5_model_fmt = "5. [MODEL] AI Model: %s (Fetch from API)",
		menu_6_lang_fmt = "6. [LANGUAGE] Target Language: %s -> %s",
		menu_7_quota_fmt = "7. [QUOTA] %s",
		menu_8_mods = "8. [MODS] View Detected Mods, Source Language & Progress",
		menu_9_hud_fmt = "9. [HUD] Corner Progress Banner: %s",
		menu_desc_fmt = "10. [MOD DESCRIPTIONS] Translate Descriptions in MODS Menu: %s",
		menu_11_retranslate = "11. [RE-TRANSLATE] Rescan / Clear Language Cache",
		menu_0_close = "0. Close Panel (Translation continues in background)",

		dlg_status_title = "JA3 AI Translator Status",
		dlg_status_body_fmt = "Current State: %s\nProvider: %s\nActive Model: %s\nAPI Key: %s\nQuota Profile: %s\nCurrent Calibration: Batch = %d texts | Min delay = %d ms\nEffective Target Language: %s (%s)\nSaved on Disk: %d unique texts (%d in-game IDs)",

		dlg_key_title_fmt = "API Key — %s",
		dlg_key_placeholder = "Paste your API Key here with Ctrl+V",
		dlg_key_desc_fmt = "Press Ctrl+V to paste your API key (%s). It is stored locally in AppData/JA3TradutorIA.",
		hud_validating_key_title = "Validating API Key...",
		hud_validating_key_detail = "Automatically detecting Free vs Paid tier...",
		dlg_key_saved_title = "API Key Saved & Calibrated",
		dlg_key_saved_body_fmt = "Provider: %s\nKey: %s\nResult: %s\n\n%s",
		dlg_key_saved_ok = "Background auto-translation will now start!",
		dlg_key_saved_check = "Please verify that your API key was pasted correctly.",

		dlg_prov_title = "Choose AI Provider",
		dlg_endpoint_title = "OpenAI-Compatible Endpoint",
		dlg_endpoint_desc = "Enter the base URL (e.g. http://localhost:8000/v1):",

		hud_fetching_models_title = "Fetching models...",
		hud_fetching_models_detail_fmt = "Querying available models from %s...",
		dlg_model_title_fmt = "Select or Type AI Model (%s)",

		dlg_lang_title = "Target Translation Language",

		hud_testing_api_title = "Testing API...",
		hud_testing_api_detail = "Checking Free vs Paid tier...",
		dlg_quota_title = "API Quota Diagnostics",
		dlg_quota_body_fmt = "Provider: %s\nModel: %s\nResult: %s\nCalibrated Batch: %d texts per request\nAnti-429 Delay: %d ms between requests",

		dlg_mods_title = "Detected Mods & Progress",
		dlg_mods_empty_fmt = "No other translatable mods were found in the current scope (%s).\n\nEnable Steam Workshop or AppData/Mods mods and they will be detected automatically!",
		dlg_mods_header_fmt = "Target Language: %s (%s)\nSaved Global Cache: %d unique texts | %d applied IDs\n------------------------------------------------------------",
		dlg_mods_native_lang = "Already in target language",
		dlg_mods_item_fmt = "%d. %s [%s]\n   Detected language: %s -> %s",

		hud_enabled_title = "HUD Enabled",
		hud_enabled_detail = "The compact progress bar will appear during translations.",

		dlg_retranslate_title = "Rescan / Clear Language Cache",
		dlg_retranslate_confirm_fmt = "Do you want to clear ALL saved cache for '%s' and re-translate from scratch?\n\n(Choose 'Cancel' to simply rescan for new texts while keeping existing translations.)",
	},

	-- ========================================================================
	-- PORTUGUÊS (GetLanguage() == "Brazilian" | "Portuguese")
	-- ========================================================================
	["pt"] = {
		menu_button = "TRADUTOR IA",
		hud_brand = "JA3 TRADUTOR IA",
		mod_title = "JA3 Tradutor IA (Auto-Tradutor em Background)",
		mod_desc = "Detecta automaticamente os mods instalados/ativos do Jagged Alliance 3, identifica o idioma original de cada mod e traduz todos os textos em segundo plano diretamente dentro do jogo usando IA (Google Gemini, OpenAI, OpenRouter, Groq, DeepSeek, Ollama ou LM Studio), sem depender de nenhum executável externo.\n\n• Salva e restaura todas as traduções automaticamente entre sessões.\n• Detecta automaticamente se sua chave API é Gratuita ou Paga e calibra lote e intervalo contra erro 429.\n• Atalho no jogo: pressione Ctrl+Shift+T (ou clique em 'TRADUTOR IA' no Gerenciador de Mods / Pausa).",
		mod_changes = "Mod 100% nativo em background, interface sincronizada automaticamente com o idioma do jogo e calibração de cota Free/Paga.",

		opt_auto_name = "Traduzir Automaticamente em Background",
		opt_auto_help = "Quando ativado, detecta e traduz automaticamente em segundo plano todos os textos pendentes dos mods assim que o mod é ativado ou o jogo inicia.",
		opt_lang_name = "Idioma Destino da Tradução",
		opt_lang_help = "Escolha para qual idioma os mods serão traduzidos dentro do jogo.",
		opt_choice_auto_lang = "Auto (Idioma do Jogo)",
		opt_prov_name = "Provedor de IA",
		opt_prov_help = "Motor de IA usado na tradução. Pressione Ctrl+Shift+T (ou clique em 'TRADUTOR IA') para colar sua API Key.",
		opt_model_name = "Modelo de IA",
		opt_model_help = "Escolha 'Auto (Salvo no Painel)' para manter o modelo escolhido em Ctrl+Shift+T, ou selecione diretamente um modelo.",
		opt_choice_auto_model = "Auto (Salvo no Painel)",
		opt_scope_name = "Quais Mods Traduzir",
		opt_scope_help = "'Apenas Mods Ativos' traduz somente os mods habilitados no perfil atual. 'Todos os Mods Instalados' pré-traduz também os inativos.",
		opt_choice_scope_active = "Apenas Mods Ativos",
		opt_choice_scope_all = "Todos os Mods Instalados",
		opt_quota_name = "Auto-Ajuste de Cota (Chave Gratuita vs Paga)",
		opt_quota_help = "Detecta automaticamente se sua chave API é Gratuita (Free Tier) ou Paga e calibra lote e intervalo para não estourar a cota (Erro 429).",
		opt_desc_name = "Traduzir Descrições dos Mods no Menu MODS",
		opt_desc_help = "Traduz os títulos e descrições dos mods exibidos no menu de Mods do jogo para o seu idioma.",
		opt_hud_name = "Mostrar Indicador de Progresso na Tela",
		opt_hud_help = "Exibe uma barra discreta no canto superior direito enquanto traduz em segundo plano e oculta automaticamente ao concluir.",

		badge_free = "[COTA GRATUITA]",
		badge_paid = "[COTA PAGA]",
		badge_local = "[IA LOCAL]",
		badge_invalid = "[CHAVE INVÁLIDA]",
		badge_auto = "[AUTO]",

		tier_free_fmt = "Chave Gratuita (Free Tier) • Lote: %d • Intervalo: %.1fs",
		tier_paid_fmt = "Chave Paga (Paid Tier) • Alta Velocidade • Lote: %d • Intervalo: %.2fs",
		tier_local_fmt = "IA Local Offline • Sem limite de cota (Lote: %d)",
		tier_invalid = "API Key inválida ou recusada pelo provedor",
		tier_missing_key = "API Key não configurada (Pressione Ctrl+Shift+T)",
		tier_unknown = "Aguardando detecção automática de cota",
		provider_no_key_tag = " [Sem API Key]",

		btn_ok = "OK",
		btn_yes = "Sim",
		btn_cancel = "Cancelar",
		key_not_set = "Não configurada",
		key_set_short = "Configurada (••••)",
		key_set_masked_fmt = "Configurada (%s••••%s)",
		state_on = "Ativado",
		state_hidden = "Oculto",
		state_active = "Ativo",
		state_inactive = "Inativo",
		state_idle = "Pronto",
		state_translating = "Traduzindo...",

		status_init = "Inicializando...",
		status_paused = "Pausado",
		status_paused_user = "Pausado pelo usuário",
		status_restarting = "Reiniciando verificação...",
		status_switching_lang = "Trocando idioma destino...",
		status_clearing_cache = "Limpando cache...",
		hud_paused_detail_fmt = "%s (Ctrl+Shift+T para retomar)",
		status_auto_off_fmt = "Auto-tradução desativada (%d textos salvos aplicados)",
		status_scanning = "Escaneando mods instalados...",
		hud_scanning_detail = "Verificando textos e idiomas originais...",
		status_no_mods = "Nenhum outro mod traduzível ativo no momento",
		hud_no_mods_title = "Nenhum mod pendente",
		hud_no_mods_detail = "Ative mods no Gerenciador e eles serão traduzidos automaticamente.",
		status_done_fmt = "100%% Traduzido (%d textos ativos em %s)",
		hud_all_done_title = "Mods 100% Traduzidos!",
		hud_all_done_detail_fmt = "%d textos aplicados em %s.",
		status_need_key_fmt = "%d textos pendentes • Configure sua API Key (Ctrl+Shift+T)",
		hud_need_key_title = "API Key Necessária",
		hud_need_key_detail_fmt = "%d textos novos encontrados! Pressione Ctrl+Shift+T para colar sua API Key.",
		status_calibrating = "Verificando cota da API (Gratuita vs Paga)...",
		hud_calibrating_title = "Calibrando Cota da API...",
		hud_calibrating_detail_fmt = "%d textos novos para traduzir para %s...",
		status_invalid_key = "API Key inválida • Pressione Ctrl+Shift+T para corrigir",
		hud_invalid_key_title = "API Key Inválida",
		hud_invalid_key_detail = "Sua chave foi recusada pelo provedor. Pressione Ctrl+Shift+T para atualizar.",
		status_batch_fmt = "%s: lote %d/%d (%d%%)",
		hud_batch_detail_fmt = "%s -> %s • Lote %d/%d (%d/%d textos)",
		hud_saved_live_fmt = "Salvo ao vivo! %d/%d textos traduzidos em %s",
		hud_paused_quota_title = "Tradução Pausada",
		hud_finished_title = "Tradução Concluída!",
		hud_finished_detail_fmt = "Todos os mods ativos estão traduzidos em %s (%d textos salvos).",

		err_429_daily = "Cota diária gratuita atingida neste modelo. Pressione Ctrl+Shift+T para trocar de modelo (ex: gemini-2.5-flash <-> gemini-2.5-flash-lite).",
		wait_429_rpm_fmt = "Limite por minuto (429) • Retomando automaticamente em %ds...",
		wait_retry_fmt = "Reconectando à IA (tentativa %d/4)...",
		err_invalid_key_http_fmt = "API Key inválida ou sem permissão (%s). Verifique em Ctrl+Shift+T.",

		panel_title_fmt = "JA3 TRADUTOR IA v%s — Painel em Background (Ctrl+Shift+T)",
		menu_1_pause_fmt = "1. [PAUSAR] Pausar Tradução em Background (%s)",
		menu_1_start = "1. [INICIAR] Traduzir / Verificar Mods em Background Agora",
		menu_2_status_fmt = "2. [STATUS] %s | Cache: %d textos",
		menu_3_key_fmt = "3. [API KEY] Colar ou Alterar Chave API (%s)",
		menu_4_prov_fmt = "4. [PROVEDOR] Motor de IA: %s",
		menu_5_model_fmt = "5. [MODELO] Modelo de IA: %s (Listar da API)",
		menu_6_lang_fmt = "6. [IDIOMA] Idioma Destino: %s -> %s",
		menu_7_quota_fmt = "7. [COTA IA] %s",
		menu_8_mods = "8. [MODS] Ver Mods Detectados, Idioma Original e Progresso",
		menu_9_hud_fmt = "9. [HUD] Indicador no Canto da Tela: %s",
		menu_desc_fmt = "10. [DESCRIÇÕES] Traduzir Descrições no Menu MODS: %s",
		menu_11_retranslate = "11. [RE-TRADUZIR] Re-verificar / Limpar Cache do Idioma",
		menu_0_close = "0. Fechar Painel (A tradução continua rodando em segundo plano)",

		dlg_status_title = "Status do JA3 Tradutor IA",
		dlg_status_body_fmt = "Estado Atual: %s\nProvedor: %s\nModelo Ativo: %s\nChave API: %s\nPerfil de Cota: %s\nCalibração Atual: Lote = %d textos | Intervalo mínimo = %d ms\nIdioma Destino Efetivo: %s (%s)\nSalvo em Disco: %d textos únicos (%d IDs no jogo)",

		dlg_key_title_fmt = "API Key — %s",
		dlg_key_placeholder = "Cole sua API Key aqui com Ctrl+V",
		dlg_key_desc_fmt = "Pressione Ctrl+V para colar sua chave de API (%s). Ela ficará salva localmente em AppData/JA3TradutorIA.",
		hud_validating_key_title = "Validando API Key...",
		hud_validating_key_detail = "Detectando automaticamente se a chave é Gratuita ou Paga...",
		dlg_key_saved_title = "API Key Salva e Calibrada",
		dlg_key_saved_body_fmt = "Provedor: %s\nChave: %s\nResultado: %s\n\n%s",
		dlg_key_saved_ok = "A tradução automática em segundo plano será iniciada!",
		dlg_key_saved_check = "Verifique se a chave foi colada corretamente.",

		dlg_prov_title = "Escolha o Provedor de IA",
		dlg_endpoint_title = "Endpoint OpenAI-Compatible",
		dlg_endpoint_desc = "Informe a URL base (ex: http://localhost:8000/v1):",

		hud_fetching_models_title = "Consultando modelos...",
		hud_fetching_models_detail_fmt = "Buscando lista de modelos disponíveis em %s...",
		dlg_model_title_fmt = "Escolha ou Digite o Modelo de IA (%s)",

		dlg_lang_title = "Idioma Destino da Tradução",

		hud_testing_api_title = "Testando API...",
		hud_testing_api_detail = "Verificando cota Gratuita vs Paga...",
		dlg_quota_title = "Diagnóstico de Cota da API",
		dlg_quota_body_fmt = "Provedor: %s\nModelo: %s\nDiagnóstico: %s\nLote Calibrado: %d textos por requisição\nIntervalo Anti-429: %d ms entre requisições",

		dlg_mods_title = "Mods Detectados e Progresso",
		dlg_mods_empty_fmt = "Nenhum outro mod traduzível foi encontrado no escopo atual (%s).\n\nAtive mods da Steam Workshop ou em AppData/Mods e eles serão detectados automaticamente!",
		dlg_mods_header_fmt = "Idioma Destino: %s (%s)\nCache Global Salvo: %d textos únicos | %d IDs aplicados\n------------------------------------------------------------",
		dlg_mods_native_lang = "Já está no idioma destino",
		dlg_mods_item_fmt = "%d. %s [%s]\n   Idioma detectado: %s -> %s",

		hud_enabled_title = "HUD Ativado",
		hud_enabled_detail = "O indicador discreto será exibido durante as traduções.",

		dlg_retranslate_title = "Re-verificar / Limpar Cache do Idioma",
		dlg_retranslate_confirm_fmt = "Deseja limpar TODO o cache salvo de '%s' e traduzir do zero pela IA?\n\n(Escolha 'Cancelar' se quiser apenas re-escanear novos textos mantendo tudo que já foi traduzido.)",
	},

	-- ========================================================================
	-- ESPAÑOL (GetLanguage() == "Spanish" | "Latam")
	-- ========================================================================
	["es"] = {
		menu_button = "TRADUCTOR IA",
		hud_brand = "JA3 TRADUCTOR IA",
		mod_title = "JA3 Traductor IA (Auto-Traductor en Segundo Plano)",
		mod_desc = "Detecta automáticamente los mods instalados/activos de Jagged Alliance 3, identifica el idioma original de cada mod y traduce todos los textos en segundo plano dentro del juego usando IA (Google Gemini, OpenAI, OpenRouter, Groq, DeepSeek, Ollama o LM Studio), sin ejecutables externos.\n\n• Guarda y restaura todas las traducciones automáticamente.\n• Detecta claves API Gratuitas vs de Pago para evitar errores 429.\n• Atajo en el juego: pulsa Ctrl+Shift+T (o haz clic en 'TRADUCTOR IA').",
		mod_changes = "Traductor nativo en segundo plano con interfaz sincronizada con el idioma del juego.",
		opt_auto_name = "Traducir Automáticamente en Segundo Plano",
		opt_auto_help = "Detecta y traduce automáticamente en segundo plano los textos pendientes de tus mods.",
		opt_lang_name = "Idioma de Destino",
		opt_lang_help = "Elige a qué idioma se traducirán los mods dentro del juego.",
		opt_choice_auto_lang = "Auto (Idioma del Juego)",
		opt_prov_name = "Proveedor de IA",
		opt_prov_help = "Motor de IA usado para traducir. Pulsa Ctrl+Shift+T para pegar tu API Key.",
		opt_model_name = "Modelo de IA",
		opt_model_help = "Elige 'Auto (Guardado en Panel)' o selecciona directamente un modelo.",
		opt_choice_auto_model = "Auto (Guardado en Panel)",
		opt_scope_name = "Mods a Traducir",
		opt_scope_help = "'Solo Mods Activos' traduce los mods habilitados. 'Todos los Mods Instalados' incluye los inactivos.",
		opt_choice_scope_active = "Solo Mods Activos",
		opt_choice_scope_all = "Todos los Mods Instalados",
		opt_quota_name = "Auto-Ajuste de Cuota (Gratis vs Pago)",
		opt_quota_help = "Detecta si tu clave API es Gratuita o de Pago y ajusta lote e intervalo contra errores 429.",
		opt_desc_name = "Traducir Descripciones de Mods en Menú MODS",
		opt_desc_help = "Traduce los títulos y descripciones de mods en el Administrador de Mods del juego a tu idioma.",
		opt_hud_name = "Mostrar Indicador de Progreso en Pantalla",
		opt_hud_help = "Muestra una barra discreta arriba a la derecha mientras traduce en segundo plano.",
		badge_free = "[CUOTA GRATIS]",
		badge_paid = "[CUOTA PAGA]",
		badge_local = "[IA LOCAL]",
		badge_invalid = "[CLAVE INVÁLIDA]",
		badge_auto = "[AUTO]",
		tier_free_fmt = "Clave Gratuita • Lote: %d • Intervalo: %.1fs",
		tier_paid_fmt = "Clave de Pago • Alta Velocidad • Lote: %d • Intervalo: %.2fs",
		tier_local_fmt = "IA Local sin Conexión • Sin límite (Lote: %d)",
		tier_invalid = "Clave API inválida o rechazada",
		tier_missing_key = "Clave API no configurada (Pulsa Ctrl+Shift+T)",
		tier_unknown = "Esperando detección automática de cuota",
		provider_no_key_tag = " [Sin API Key]",
		btn_ok = "OK", btn_yes = "Sí", btn_cancel = "Cancelar",
		key_not_set = "No configurada", key_set_short = "Configurada (••••)", key_set_masked_fmt = "Configurada (%s••••%s)",
		state_on = "Activado", state_hidden = "Oculto", state_active = "Activo", state_inactive = "Inactivo", state_idle = "Listo", state_translating = "Traduciendo...",
		status_init = "Inicializando...", status_paused = "En pausa", status_paused_user = "Pausado por el usuario",
		status_restarting = "Reiniciando escaneo...", status_switching_lang = "Cambiando idioma...", status_clearing_cache = "Limpiando caché...",
		hud_paused_detail_fmt = "%s (Ctrl+Shift+T para reanudar)",
		status_auto_off_fmt = "Auto-traducción desactivada (%d textos aplicados)",
		status_scanning = "Escaneando mods instalados...", hud_scanning_detail = "Verificando textos e idiomas originales...",
		status_no_mods = "No hay otros mods traducibles activos", hud_no_mods_title = "Sin mods pendientes", hud_no_mods_detail = "Activa mods en el Gestor y se traducirán automáticamente.",
		status_done_fmt = "100%% Traducido (%d textos activos en %s)", hud_all_done_title = "¡Mods 100% Traducidos!", hud_all_done_detail_fmt = "%d textos aplicados en %s.",
		status_need_key_fmt = "%d textos pendientes • Configura tu API Key (Ctrl+Shift+T)", hud_need_key_title = "API Key Necesaria", hud_need_key_detail_fmt = "¡%d textos nuevos! Pulsa Ctrl+Shift+T para pegar tu API Key.",
		status_calibrating = "Verificando cuota de API (Gratis vs Pago)...", hud_calibrating_title = "Calibrando Cuota API...", hud_calibrating_detail_fmt = "%d textos nuevos para traducir a %s...",
		status_invalid_key = "API Key inválida • Pulsa Ctrl+Shift+T", hud_invalid_key_title = "API Key Inválida", hud_invalid_key_detail = "Clave rechazada por el proveedor. Pulsa Ctrl+Shift+T.",
		status_batch_fmt = "%s: lote %d/%d (%d%%)", hud_batch_detail_fmt = "%s -> %s • Lote %d/%d (%d/%d textos)",
		hud_saved_live_fmt = "¡Guardado en vivo! %d/%d textos traducidos a %s",
		hud_paused_quota_title = "Traducción en Pausa", hud_finished_title = "¡Traducción Completada!", hud_finished_detail_fmt = "Todos los mods activos traducidos a %s (%d textos).",
		err_429_daily = "Cuota diaria alcanzada en este modelo. Pulsa Ctrl+Shift+T para cambiar de modelo.",
		wait_429_rpm_fmt = "Límite por minuto (429) • Reanudando en %ds...", wait_retry_fmt = "Reconectando a la IA (intento %d/4)...",
		err_invalid_key_http_fmt = "Clave API inválida o sin permiso (%s). Revisa Ctrl+Shift+T.",
		panel_title_fmt = "JA3 TRADUCTOR IA v%s — Panel en Segundo Plano (Ctrl+Shift+T)",
		menu_1_pause_fmt = "1. [PAUSAR] Pausar Traducción en Segundo Plano (%s)",
		menu_1_start = "1. [INICIAR] Traducir / Verificar Mods Ahora",
		menu_2_status_fmt = "2. [ESTADO] %s | Caché: %d textos",
		menu_3_key_fmt = "3. [API KEY] Pegar o Cambiar Clave API (%s)",
		menu_4_prov_fmt = "4. [PROVEEDOR] Motor de IA: %s",
		menu_5_model_fmt = "5. [MODELO] Modelo de IA: %s (Consultar API)",
		menu_6_lang_fmt = "6. [IDIOMA] Idioma Destino: %s -> %s",
		menu_7_quota_fmt = "7. [CUOTA IA] %s",
		menu_8_mods = "8. [MODS] Ver Mods Detectados, Idioma Original y Progreso",
		menu_9_hud_fmt = "9. [HUD] Indicador en Pantalla: %s",
		menu_desc_fmt = "10. [DESCRIPCIONES] Traducir Descripciones en Menú MODS: %s",
		menu_11_retranslate = "11. [RE-TRADUCIR] Re-escanear / Limpiar Caché del Idioma",
		menu_0_close = "0. Cerrar Panel (La traducción sigue en segundo plano)",
		dlg_status_title = "Estado de JA3 Traductor IA",
		dlg_status_body_fmt = "Estado: %s\nProveedor: %s\nModelo: %s\nClave API: %s\nCuota: %s\nCalibración: Lote = %d textos | Intervalo = %d ms\nIdioma Destino: %s (%s)\nGuardado en Disco: %d textos únicos (%d IDs)",
		dlg_key_title_fmt = "API Key — %s", dlg_key_placeholder = "Pega tu API Key aquí con Ctrl+V", dlg_key_desc_fmt = "Pulsa Ctrl+V para pegar tu clave (%s). Se guardará en AppData/JA3TradutorIA.",
		hud_validating_key_title = "Validando API Key...", hud_validating_key_detail = "Detectando cuota Gratuita vs Pago...",
		dlg_key_saved_title = "API Key Guardada y Calibrada", dlg_key_saved_body_fmt = "Proveedor: %s\nClave: %s\nResultado: %s\n\n%s",
		dlg_key_saved_ok = "¡La traducción automática comenzará ahora!", dlg_key_saved_check = "Verifica que la clave se haya pegado correctamente.",
		dlg_prov_title = "Elegir Proveedor de IA", dlg_endpoint_title = "Endpoint Compatible con OpenAI", dlg_endpoint_desc = "Introduce la URL base (ej: http://localhost:8000/v1):",
		hud_fetching_models_title = "Consultando modelos...", hud_fetching_models_detail_fmt = "Buscando modelos disponibles en %s...", dlg_model_title_fmt = "Elige o Escribe el Modelo de IA (%s)",
		dlg_lang_title = "Idioma de Destino",
		hud_testing_api_title = "Probando API...", hud_testing_api_detail = "Verificando cuota Gratuita vs Pago...",
		dlg_quota_title = "Diagnóstico de Cuota API", dlg_quota_body_fmt = "Proveedor: %s\nModelo: %s\nResultado: %s\nLote Calibrado: %d textos\nIntervalo Anti-429: %d ms",
		dlg_mods_title = "Mods Detectados y Progreso",
		dlg_mods_empty_fmt = "No se encontraron otros mods traducibles (%s).",
		dlg_mods_header_fmt = "Idioma Destino: %s (%s)\nCaché Global: %d textos únicos | %d IDs aplicados\n------------------------------------------------------------",
		dlg_mods_native_lang = "Ya está en el idioma destino", dlg_mods_item_fmt = "%d. %s [%s]\n   Idioma detectado: %s -> %s",
		hud_enabled_title = "HUD Activado", hud_enabled_detail = "El indicador se mostrará durante las traducciones.",
		dlg_retranslate_title = "Re-escanear / Limpiar Caché", dlg_retranslate_confirm_fmt = "¿Deseas borrar TODA la caché guardada de '%s' y retraducir desde cero?\n\n(Elige 'Cancelar' para solo buscar textos nuevos manteniendo lo ya traducido.)",
	},

	-- ========================================================================
	-- FRANÇAIS (GetLanguage() == "French")
	-- ========================================================================
	["fr"] = {
		menu_button = "TRADUCTEUR IA",
		hud_brand = "JA3 TRADUCTEUR IA",
		mod_title = "JA3 Traducteur IA (Auto-Traducteur en Arrière-Plan)",
		mod_desc = "Détecte automatiquement les mods installés/actifs de Jagged Alliance 3, identifie leur langue d'origine et traduit tous les textes en arrière-plan directement dans le jeu via l'IA (Gemini, OpenAI, OpenRouter, Groq, DeepSeek, Ollama, LM Studio) sans exécutable externe.\n\n• Sauvegarde et restauration automatiques.\n• Détection automatique des clés API Gratuites vs Payantes (anti-429).\n• Raccourci en jeu : Ctrl+Shift+T (ou bouton 'TRADUCTEUR IA').",
		mod_changes = "Traducteur natif en arrière-plan avec interface synchronisée sur la langue du jeu.",
		opt_auto_name = "Traduire Automatiquement en Arrière-Plan",
		opt_auto_help = "Traduit automatiquement en arrière-plan tous les textes en attente dès l'activation.",
		opt_lang_name = "Langue Cible",
		opt_lang_help = "Choisissez la langue dans laquelle traduire les mods.",
		opt_choice_auto_lang = "Auto (Langue du Jeu)",
		opt_prov_name = "Fournisseur d'IA",
		opt_prov_help = "Moteur d'IA utilisé. Appuyez sur Ctrl+Shift+T pour coller votre clé API.",
		opt_model_name = "Modèle d'IA",
		opt_model_help = "Choisissez 'Auto (Enregistré dans le Panneau)' ou sélectionnez un modèle.",
		opt_choice_auto_model = "Auto (Enregistré dans le Panneau)",
		opt_scope_name = "Mods à Traduire",
		opt_scope_help = "'Mods Actifs Uniquement' ou 'Tous les Mods Installés'.",
		opt_choice_scope_active = "Mods Actifs Uniquement",
		opt_choice_scope_all = "Tous les Mods Installés",
		opt_quota_name = "Calibrage Auto du Quota (Gratuit vs Payant)",
		opt_quota_help = "Détecte si la clé API est Gratuite ou Payante et ajuste les lots pour éviter l'erreur 429.",
		opt_desc_name = "Traduire les Descriptions des Mods dans le Menu MODS",
		opt_desc_help = "Traduit les titres et descriptions des mods dans le Gestionnaire de Mods du jeu dans votre langue.",
		opt_hud_name = "Afficher l'Indicateur de Progression à l'Écran",
		opt_hud_help = "Affiche une barre discrète en haut à droite pendant la traduction.",
		badge_free = "[QUOTA GRATUIT]", badge_paid = "[QUOTA PAYANT]", badge_local = "[IA LOCALE]", badge_invalid = "[CLÉ INVALIDE]", badge_auto = "[AUTO]",
		tier_free_fmt = "Clé Gratuite • Lot : %d • Délai : %.1fs",
		tier_paid_fmt = "Clé Payante • Haute Vitesse • Lot : %d • Délai : %.2fs",
		tier_local_fmt = "IA Locale Hors-Ligne • Sans limite (Lot : %d)",
		tier_invalid = "Clé API invalide ou refusée",
		tier_missing_key = "Clé API non configurée (Ctrl+Shift+T)",
		tier_unknown = "En attente de détection du quota",
		provider_no_key_tag = " [Sans Clé API]",
		btn_ok = "OK", btn_yes = "Oui", btn_cancel = "Annuler",
		key_not_set = "Non configurée", key_set_short = "Configurée (••••)", key_set_masked_fmt = "Configurée (%s••••%s)",
		state_on = "Activé", state_hidden = "Masqué", state_active = "Actif", state_inactive = "Inactif", state_idle = "Prêt", state_translating = "Traduction...",
		status_init = "Initialisation...", status_paused = "En pause", status_paused_user = "Mis en pause par l'utilisateur",
		status_restarting = "Redémarrage de l'analyse...", status_switching_lang = "Changement de langue...", status_clearing_cache = "Nettoyage du cache...",
		hud_paused_detail_fmt = "%s (Ctrl+Shift+T pour reprendre)",
		status_auto_off_fmt = "Auto-traduction désactivée (%d textes appliqués)",
		status_scanning = "Analyse des mods installés...", hud_scanning_detail = "Vérification des textes et langues d'origine...",
		status_no_mods = "Aucun autre mod traduisible actif", hud_no_mods_title = "Aucun mod en attente", hud_no_mods_detail = "Activez des mods dans le Gestionnaire pour les traduire automatiquement.",
		status_done_fmt = "100%% Traduit (%d textes actifs en %s)", hud_all_done_title = "Mods 100% Traduits !", hud_all_done_detail_fmt = "%d textes appliqués en %s.",
		status_need_key_fmt = "%d textes en attente • Clé API requise (Ctrl+Shift+T)", hud_need_key_title = "Clé API Requise", hud_need_key_detail_fmt = "%d nouveaux textes ! Appuyez sur Ctrl+Shift+T pour coller votre clé API.",
		status_calibrating = "Vérification du quota API...", hud_calibrating_title = "Calibrage du Quota API...", hud_calibrating_detail_fmt = "%d nouveaux textes à traduire en %s...",
		status_invalid_key = "Clé API invalide • Appuyez sur Ctrl+Shift+T", hud_invalid_key_title = "Clé API Invalide", hud_invalid_key_detail = "Clé refusée. Appuyez sur Ctrl+Shift+T pour la corriger.",
		status_batch_fmt = "%s : lot %d/%d (%d%%)", hud_batch_detail_fmt = "%s -> %s • Lot %d/%d (%d/%d textes)",
		hud_saved_live_fmt = "Sauvegardé en direct ! %d/%d textes traduits en %s",
		hud_paused_quota_title = "Traduction en Pause", hud_finished_title = "Traduction Terminée !", hud_finished_detail_fmt = "Tous les mods actifs sont traduits en %s (%d textes).",
		err_429_daily = "Quota quotidien atteint sur ce modèle. Appuyez sur Ctrl+Shift+T pour changer de modèle.",
		wait_429_rpm_fmt = "Limite par minute (429) • Reprise dans %ds...", wait_retry_fmt = "Reconnexion à l'IA (tentative %d/4)...",
		err_invalid_key_http_fmt = "Clé API invalide (%s). Vérifiez via Ctrl+Shift+T.",
		panel_title_fmt = "JA3 TRADUCTEUR IA v%s — Panneau en Arrière-Plan (Ctrl+Shift+T)",
		menu_1_pause_fmt = "1. [PAUSE] Mettre en Pause la Traduction (%s)",
		menu_1_start = "1. [DÉMARRER] Traduire / Analyser les Mods Maintenant",
		menu_2_status_fmt = "2. [STATUT] %s | Cache : %d textes",
		menu_3_key_fmt = "3. [CLÉ API] Coller ou Modifier la Clé API (%s)",
		menu_4_prov_fmt = "4. [FOURNISSEUR] Moteur d'IA : %s",
		menu_5_model_fmt = "5. [MODÈLE] Modèle d'IA : %s (Lister via API)",
		menu_6_lang_fmt = "6. [LANGUE] Langue Cible : %s -> %s",
		menu_7_quota_fmt = "7. [QUOTA IA] %s",
		menu_8_mods = "8. [MODS] Voir les Mods Détectés, Langues et Progression",
		menu_9_hud_fmt = "9. [HUD] Indicateur à l'Écran : %s",
		menu_desc_fmt = "10. [DESCRIPTIONS] Traduire les Descriptions dans le Menu MODS : %s",
		menu_11_retranslate = "11. [RE-TRADUIRE] Réanalyser / Vider le Cache de la Langue",
		menu_0_close = "0. Fermer le Panneau (La traduction continue en arrière-plan)",
		dlg_status_title = "Statut de JA3 Traducteur IA",
		dlg_status_body_fmt = "État : %s\nFournisseur : %s\nModèle : %s\nClé API : %s\nQuota : %s\nCalibrage : Lot = %d textes | Délai = %d ms\nLangue Cible : %s (%s)\nSauvegardé : %d textes uniques (%d IDs)",
		dlg_key_title_fmt = "Clé API — %s", dlg_key_placeholder = "Collez votre clé API ici avec Ctrl+V", dlg_key_desc_fmt = "Appuyez sur Ctrl+V pour coller votre clé (%s).",
		hud_validating_key_title = "Validation de la clé API...", hud_validating_key_detail = "Détection du quota Gratuit vs Payant...",
		dlg_key_saved_title = "Clé API Enregistrée", dlg_key_saved_body_fmt = "Fournisseur : %s\nClé : %s\nRésultat : %s\n\n%s",
		dlg_key_saved_ok = "La traduction automatique démarre !", dlg_key_saved_check = "Vérifiez que la clé a été collée correctement.",
		dlg_prov_title = "Choisir le Fournisseur d'IA", dlg_endpoint_title = "Endpoint Compatible OpenAI", dlg_endpoint_desc = "Entrez l'URL de base (ex: http://localhost:8000/v1) :",
		hud_fetching_models_title = "Récupération des modèles...", hud_fetching_models_detail_fmt = "Consultation des modèles sur %s...", dlg_model_title_fmt = "Choisir ou Saisir le Modèle (%s)",
		dlg_lang_title = "Langue Cible de Traduction",
		hud_testing_api_title = "Test de l'API...", hud_testing_api_detail = "Vérification Gratuit vs Payant...",
		dlg_quota_title = "Diagnostic du Quota API", dlg_quota_body_fmt = "Fournisseur : %s\nModèle : %s\nRésultat : %s\nLot Calibré : %d textes\nDélai Anti-429 : %d ms",
		dlg_mods_title = "Mods Détectés et Progression",
		dlg_mods_empty_fmt = "Aucun autre mod traduisible trouvé (%s).",
		dlg_mods_header_fmt = "Langue Cible : %s (%s)\nCache Global : %d textes uniques | %d IDs appliqués\n------------------------------------------------------------",
		dlg_mods_native_lang = "Déjà dans la langue cible", dlg_mods_item_fmt = "%d. %s [%s]\n   Langue détectée : %s -> %s",
		hud_enabled_title = "HUD Activé", hud_enabled_detail = "L'indicateur s'affichera pendant les traductions.",
		dlg_retranslate_title = "Réanalyser / Vider le Cache", dlg_retranslate_confirm_fmt = "Voulez-vous vider TOUT le cache enregistré pour '%s' et tout retraduire ?\n\n(Choisissez 'Annuler' pour simplement rechercher les nouveaux textes.)",
	},

	-- ========================================================================
	-- DEUTSCH (GetLanguage() == "German")
	-- ========================================================================
	["de"] = {
		menu_button = "KI-ÜBERSETZER",
		hud_brand = "JA3 KI-ÜBERSETZER",
		mod_title = "JA3 KI-Übersetzer (Hintergrund-Auto-Übersetzer)",
		mod_desc = "Erkennt automatisch installierte/aktive Mods für Jagged Alliance 3, bestimmt deren Ausgangssprache und übersetzt alle Texte im Hintergrund direkt im Spiel per KI (Gemini, OpenAI, OpenRouter, Groq, DeepSeek, Ollama, LM Studio) ohne externe EXE-Datei.\n\n• Speichert und lädt alle Übersetzungen automatisch.\n• Erkennt Gratis- vs. Bezahl-API-Keys gegen Fehler 429.\n• Tastenkürzel im Spiel: Ctrl+Shift+T (oder Schaltfläche 'KI-ÜBERSETZER').",
		mod_changes = "Nativer Hintergrund-Übersetzer mit automatisch an die Spielsprache angepasster Oberfläche.",
		opt_auto_name = "Automatisch im Hintergrund übersetzen",
		opt_auto_help = "Erkennt und übersetzt ausstehende Mod-Texte automatisch im Hintergrund.",
		opt_lang_name = "Zielsprache der Übersetzung",
		opt_lang_help = "Wähle die Sprache, in die Mods im Spiel übersetzt werden sollen.",
		opt_choice_auto_lang = "Auto (Spielsprache)",
		opt_prov_name = "KI-Anbieter",
		opt_prov_help = "Verwendete KI-Engine. Drücke Ctrl+Shift+T zum Einfügen deines API-Keys.",
		opt_model_name = "KI-Modell",
		opt_model_help = "Wähle 'Auto (Im Panel gespeichert)' oder direkt ein Modell.",
		opt_choice_auto_model = "Auto (Im Panel gespeichert)",
		opt_scope_name = "Zu übersetzende Mods",
		opt_scope_help = "'Nur aktive Mods' oder 'Alle installierten Mods'.",
		opt_choice_scope_active = "Nur aktive Mods",
		opt_choice_scope_all = "Alle installierten Mods",
		opt_quota_name = "Auto-Kontingent (Gratis- vs. Bezahl-Key)",
		opt_quota_help = "Erkennt automatisch Free- vs. Paid-Tier und passt Paketgröße und Intervall gegen Fehler 429 an.",
		opt_desc_name = "Mod-Beschreibungen im MODS-Menü übersetzen",
		opt_desc_help = "Übersetzt Titel und Beschreibungen von Mods im In-Game-Mod-Manager in deine Sprache.",
		opt_hud_name = "Fortschrittsanzeige auf dem Bildschirm",
		opt_hud_help = "Zeigt oben rechts eine dezente Leiste während der Hintergrundübersetzung an.",
		badge_free = "[GRATIS-TARIF]", badge_paid = "[BEZAHL-TARIF]", badge_local = "[LOKALE KI]", badge_invalid = "[UNGÜLTIGER KEY]", badge_auto = "[AUTO]",
		tier_free_fmt = "Gratis-Tarif • Paket: %d • Intervall: %.1fs",
		tier_paid_fmt = "Bezahl-Tarif • Schnellmodus • Paket: %d • Intervall: %.2fs",
		tier_local_fmt = "Lokale Offline-KI • Kein Limit (Paket: %d)",
		tier_invalid = "Ungültiger oder abgelehnter API-Key",
		tier_missing_key = "Kein API-Key hinterlegt (Ctrl+Shift+T drücken)",
		tier_unknown = "Warte auf automatische Kontingenterkennung",
		provider_no_key_tag = " [Kein API-Key nötig]",
		btn_ok = "OK", btn_yes = "Ja", btn_cancel = "Abbrechen",
		key_not_set = "Nicht konfiguriert", key_set_short = "Konfiguriert (••••)", key_set_masked_fmt = "Konfiguriert (%s••••%s)",
		state_on = "Aktiviert", state_hidden = "Ausgeblendet", state_active = "Aktiv", state_inactive = "Inaktiv", state_idle = "Bereit", state_translating = "Übersetze...",
		status_init = "Initialisiere...", status_paused = "Pausiert", status_paused_user = "Vom Benutzer pausiert",
		status_restarting = "Scan wird neu gestartet...", status_switching_lang = "Zielsprache wird gewechselt...", status_clearing_cache = "Cache wird geleert...",
		hud_paused_detail_fmt = "%s (Ctrl+Shift+T zum Fortsetzen)",
		status_auto_off_fmt = "Auto-Übersetzung deaktiviert (%d Texte geladen)",
		status_scanning = "Scanne installierte Mods...", hud_scanning_detail = "Prüfe Mod-Texte und Ausgangssprachen...",
		status_no_mods = "Keine weiteren übersetzbaren Mods aktiv", hud_no_mods_title = "Keine ausstehenden Mods", hud_no_mods_detail = "Aktiviere Mods im Mod-Manager für automatische Übersetzung.",
		status_done_fmt = "100%% Übersetzt (%d aktive Texte auf %s)", hud_all_done_title = "Mods zu 100% übersetzt!", hud_all_done_detail_fmt = "%d Texte auf %s angewendet.",
		status_need_key_fmt = "%d Texte offen • API-Key eingeben (Ctrl+Shift+T)", hud_need_key_title = "API-Key erforderlich", hud_need_key_detail_fmt = "%d neue Texte! Drücke Ctrl+Shift+T zum Einfügen deines API-Keys.",
		status_calibrating = "Prüfe API-Kontingent (Gratis vs. Bezahlt)...", hud_calibrating_title = "Kalibriere API-Kontingent...", hud_calibrating_detail_fmt = "%d neue Texte werden nach %s übersetzt...",
		status_invalid_key = "Ungültiger API-Key • Ctrl+Shift+T drücken", hud_invalid_key_title = "Ungültiger API-Key", hud_invalid_key_detail = "API-Key abgelehnt. Bitte über Ctrl+Shift+T aktualisieren.",
		status_batch_fmt = "%s: Paket %d/%d (%d%%)", hud_batch_detail_fmt = "%s -> %s • Paket %d/%d (%d/%d Texte)",
		hud_saved_live_fmt = "Live gespeichert! %d/%d Texte nach %s übersetzt",
		hud_paused_quota_title = "Übersetzung pausiert", hud_finished_title = "Übersetzung abgeschlossen!", hud_finished_detail_fmt = "Alle aktiven Mods wurden nach %s übersetzt (%d Texte).",
		err_429_daily = "Tageslimit für dieses Modell erreicht. Drücke Ctrl+Shift+T für Modellwechsel.",
		wait_429_rpm_fmt = "Minutenlimit (429) • Automatische Fortsetzung in %ds...", wait_retry_fmt = "Verbinde erneut mit KI (Versuch %d/4)...",
		err_invalid_key_http_fmt = "Ungültiger API-Key (%s). Prüfe Ctrl+Shift+T.",
		panel_title_fmt = "JA3 KI-ÜBERSETZER v%s — Hintergrund-Panel (Ctrl+Shift+T)",
		menu_1_pause_fmt = "1. [PAUSE] Hintergrundübersetzung pausieren (%s)",
		menu_1_start = "1. [START] Mods jetzt im Hintergrund prüfen / übersetzen",
		menu_2_status_fmt = "2. [STATUS] %s | Cache: %d Texte",
		menu_3_key_fmt = "3. [API-KEY] API-Key einfügen oder ändern (%s)",
		menu_4_prov_fmt = "4. [ANBIETER] KI-Engine: %s",
		menu_5_model_fmt = "5. [MODELL] KI-Modell: %s (Von API abrufen)",
		menu_6_lang_fmt = "6. [SPRACHE] Zielsprache: %s -> %s",
		menu_7_quota_fmt = "7. [KONTINGENT] %s",
		menu_8_mods = "8. [MODS] Erkannte Mods, Ausgangssprache & Fortschritt",
		menu_9_hud_fmt = "9. [HUD] Fortschrittsanzeige oben rechts: %s",
		menu_desc_fmt = "10. [BESCHREIBUNGEN] Mod-Beschreibungen im MODS-Menü: %s",
		menu_11_retranslate = "11. [NEU ÜBERSETZEN] Neu scannen / Sprach-Cache leeren",
		menu_0_close = "0. Panel schließen (Übersetzung läuft im Hintergrund weiter)",
		dlg_status_title = "JA3 KI-Übersetzer Status",
		dlg_status_body_fmt = "Status: %s\nAnbieter: %s\nModell: %s\nAPI-Key: %s\nTarif: %s\nKalibrierung: Paket = %d Texte | Intervall = %d ms\nZielsprache: %s (%s)\nGespeichert: %d Einzeltexte (%d Spiel-IDs)",
		dlg_key_title_fmt = "API-Key — %s", dlg_key_placeholder = "API-Key hier mit Ctrl+V einfügen", dlg_key_desc_fmt = "Drücke Ctrl+V zum Einfügen deines Keys (%s).",
		hud_validating_key_title = "Prüfe API-Key...", hud_validating_key_detail = "Erkenne Gratis- vs. Bezahl-Tarif...",
		dlg_key_saved_title = "API-Key gespeichert & kalibriert", dlg_key_saved_body_fmt = "Anbieter: %s\nKey: %s\nErgebnis: %s\n\n%s",
		dlg_key_saved_ok = "Hintergrundübersetzung startet jetzt!", dlg_key_saved_check = "Bitte prüfe, ob der API-Key korrekt eingefügt wurde.",
		dlg_prov_title = "KI-Anbieter wählen", dlg_endpoint_title = "OpenAI-kompatibler Endpoint", dlg_endpoint_desc = "Basis-URL eingeben (z. B. http://localhost:8000/v1):",
		hud_fetching_models_title = "Lade Modelle...", hud_fetching_models_detail_fmt = "Frage verfügbare Modelle von %s ab...", dlg_model_title_fmt = "KI-Modell wählen oder eingeben (%s)",
		dlg_lang_title = "Zielsprache der Übersetzung",
		hud_testing_api_title = "Teste API...", hud_testing_api_detail = "Prüfe Gratis- vs. Bezahl-Tarif...",
		dlg_quota_title = "API-Kontingent Diagnose", dlg_quota_body_fmt = "Anbieter: %s\nModell: %s\nErgebnis: %s\nPaketgröße: %d Texte\nAnti-429-Intervall: %d ms",
		dlg_mods_title = "Erkannte Mods & Fortschritt",
		dlg_mods_empty_fmt = "Keine anderen übersetzbaren Mods im aktuellen Bereich (%s) gefunden.",
		dlg_mods_header_fmt = "Zielsprache: %s (%s)\nGlobaler Cache: %d Einzeltexte | %d IDs angewendet\n------------------------------------------------------------",
		dlg_mods_native_lang = "Bereits in Zielsprache", dlg_mods_item_fmt = "%d. %s [%s]\n   Erkannte Sprache: %s -> %s",
		hud_enabled_title = "HUD Aktiviert", hud_enabled_detail = "Die Fortschrittsleiste wird beim Übersetzen angezeigt.",
		dlg_retranslate_title = "Neu scannen / Cache leeren", dlg_retranslate_confirm_fmt = "Möchtest du den gesamten Cache für '%s' löschen und komplett neu übersetzen?\n\n('Abbrechen' wählen, um nur nach neuen Texten zu suchen.)",
	},

	-- ========================================================================
	-- РУССКИЙ (GetLanguage() == "Russian" | "Ukrainian")
	-- ========================================================================
	["ru"] = {
		menu_button = "ИИ-ПЕРЕВОДЧИК",
		hud_brand = "JA3 ИИ-ПЕРЕВОДЧИК",
		mod_title = "JA3 ИИ-Переводчик (Фоновый автоперевод модов)",
		mod_desc = "Автоматически обнаруживает установленные и активные моды Jagged Alliance 3, определяет исходный язык каждого мода и переводит все тексты в фоновом режиме прямо внутри игры с помощью ИИ (Google Gemini, OpenAI, OpenRouter, Groq, DeepSeek, Ollama, LM Studio) без внешних .exe файлов.\n\n• Автосохранение и мгновенное восстановление переводов.\n• Автоопределение бесплатного или платного ключа API (защита от ошибки 429).\n• Горячая клавиша в игре: Ctrl+Shift+T (или кнопка «ИИ-ПЕРЕВОДЧИК»).",
		mod_changes = "Полностью нативный фоновый переводчик с интерфейсом на языке игры.",
		opt_auto_name = "Автоперевод в фоновом режиме",
		opt_auto_help = "Автоматически находит и переводит тексты модов в фоне при запуске игры или включении мода.",
		opt_lang_name = "Целевой язык перевода",
		opt_lang_help = "Выберите язык, на который будут переводиться моды.",
		opt_choice_auto_lang = "Авто (Язык игры)",
		opt_prov_name = "Провайдер ИИ",
		opt_prov_help = "Движок ИИ для перевода. Нажмите Ctrl+Shift+T, чтобы вставить API-ключ.",
		opt_model_name = "Модель ИИ",
		opt_model_help = "Выберите «Авто (Из панели)» или укажите модель напрямую.",
		opt_choice_auto_model = "Авто (Из панели)",
		opt_scope_name = "Какие моды переводить",
		opt_scope_help = "«Только активные моды» или «Все установленные моды».",
		opt_choice_scope_active = "Только активные моды",
		opt_choice_scope_all = "Все установленные моды",
		opt_quota_name = "Автонастройка квоты (Бесплатный / Платный ключ)",
		opt_quota_help = "Определяет тип ключа API (Free/Paid) и подбирает размер пакета и паузу без ошибки 429.",
		opt_desc_name = "Переводить описания модов в меню МОДЫ",
		opt_desc_help = "Переводит названия и описания модов в игровом менеджере модов на ваш язык.",
		opt_hud_name = "Показывать индикатор прогресса на экране",
		opt_hud_help = "Показывает компактную панель в правом верхнем углу во время перевода.",
		badge_free = "[БЕСПЛАТНЫЙ]", badge_paid = "[ПЛАТНЫЙ]", badge_local = "[ЛОКАЛЬНЫЙ ИИ]", badge_invalid = "[НЕВЕРНЫЙ КЛЮЧ]", badge_auto = "[АВТО]",
		tier_free_fmt = "Бесплатный тариф • Пакет: %d • Пауза: %.1fс",
		tier_paid_fmt = "Платный тариф • Высокая скорость • Пакет: %d • Пауза: %.2fс",
		tier_local_fmt = "Локальный ИИ • Без лимитов (Пакет: %d)",
		tier_invalid = "Недействительный или отклонённый API-ключ",
		tier_missing_key = "API-ключ не задан (Нажмите Ctrl+Shift+T)",
		tier_unknown = "Ожидание проверки квоты API",
		provider_no_key_tag = " [Без ключа]",
		btn_ok = "ОК", btn_yes = "Да", btn_cancel = "Отмена",
		key_not_set = "Не задан", key_set_short = "Задан (••••)", key_set_masked_fmt = "Задан (%s••••%s)",
		state_on = "Включён", state_hidden = "Скрыт", state_active = "Активен", state_inactive = "Неактивен", state_idle = "Готов", state_translating = "Перевод...",
		status_init = "Инициализация...", status_paused = "Пауза", status_paused_user = "Приостановлено пользователем",
		status_restarting = "Перезапуск сканирования...", status_switching_lang = "Смена языка...", status_clearing_cache = "Очистка кэша...",
		hud_paused_detail_fmt = "%s (Ctrl+Shift+T для продолжения)",
		status_auto_off_fmt = "Автоперевод выключен (применено %d сохранённых строк)",
		status_scanning = "Сканирование модов...", hud_scanning_detail = "Проверка текстов и исходного языка модов...",
		status_no_mods = "Нет других активных модов для перевода", hud_no_mods_title = "Нет модов в очереди", hud_no_mods_detail = "Включите моды в Менеджере модов для автоперевода.",
		status_done_fmt = "100%% Переведено (%d строк на %s)", hud_all_done_title = "Моды переведены на 100%!", hud_all_done_detail_fmt = "Применено %d строк (%s).",
		status_need_key_fmt = "Ожидает %d строк • Укажите API-ключ (Ctrl+Shift+T)", hud_need_key_title = "Требуется API-ключ", hud_need_key_detail_fmt = "Найдено %d новых строк! Нажмите Ctrl+Shift+T для ввода API-ключа.",
		status_calibrating = "Проверка квоты API (Free / Paid)...", hud_calibrating_title = "Калибровка квоты API...", hud_calibrating_detail_fmt = "%d новых строк для перевода на %s...",
		status_invalid_key = "Неверный API-ключ • Нажмите Ctrl+Shift+T", hud_invalid_key_title = "Неверный API-ключ", hud_invalid_key_detail = "Ключ отклонён провайдером. Обновите через Ctrl+Shift+T.",
		status_batch_fmt = "%s: пакет %d/%d (%d%%)", hud_batch_detail_fmt = "%s -> %s • Пакет %d/%d (%d/%d строк)",
		hud_saved_live_fmt = "Сохранено! Переведено %d/%d строк (%s)",
		hud_paused_quota_title = "Перевод приостановлен", hud_finished_title = "Перевод завершён!", hud_finished_detail_fmt = "Все активные моды переведены на %s (%d строк).",
		err_429_daily = "Дневная квота модели исчерпана. Нажмите Ctrl+Shift+T для смены модели.",
		wait_429_rpm_fmt = "Лимит в минуту (429) • Продолжение через %dс...", wait_retry_fmt = "Переподключение к ИИ (попытка %d/4)...",
		err_invalid_key_http_fmt = "Неверный API-ключ (%s). Проверьте в Ctrl+Shift+T.",
		panel_title_fmt = "JA3 ИИ-ПЕРЕВОДЧИК v%s — Панель управления (Ctrl+Shift+T)",
		menu_1_pause_fmt = "1. [ПАУЗА] Приостановить фоновый перевод (%s)",
		menu_1_start = "1. [СТАРТ] Перевести / Проверить моды сейчас",
		menu_2_status_fmt = "2. [СТАТУС] %s | Кэш: %d строк",
		menu_3_key_fmt = "3. [API-КЛЮЧ] Вставить или изменить ключ (%s)",
		menu_4_prov_fmt = "4. [ПРОВАЙДЕР] Движок ИИ: %s",
		menu_5_model_fmt = "5. [МОДЕЛЬ] Модель ИИ: %s (Загрузить список)",
		menu_6_lang_fmt = "6. [ЯЗЫК] Целевой язык: %s -> %s",
		menu_7_quota_fmt = "7. [КВОТА API] %s",
		menu_8_mods = "8. [МОДЫ] Список модов, исходный язык и прогресс",
		menu_9_hud_fmt = "9. [HUD] Индикатор в углу экрана: %s",
		menu_desc_fmt = "10. [ОПИСАНИЯ] Переводить описания в меню МОДЫ: %s",
		menu_11_retranslate = "11. [ПЕРЕПЕРЕВОД] Пересканировать / Очистить кэш языка",
		menu_0_close = "0. Закрыть панель (Перевод продолжится в фоне)",
		dlg_status_title = "Статус JA3 ИИ-Переводчика",
		dlg_status_body_fmt = "Состояние: %s\nПровайдер: %s\nМодель: %s\nAPI-ключ: %s\nТариф: %s\nКалибровка: Пакет = %d строк | Интервал = %d мс\nЦелевой язык: %s (%s)\nСохранено на диске: %d уникальных строк (%d ID)",
		dlg_key_title_fmt = "API-ключ — %s", dlg_key_placeholder = "Вставьте API-ключ с помощью Ctrl+V", dlg_key_desc_fmt = "Нажмите Ctrl+V для вставки ключа (%s).",
		hud_validating_key_title = "Проверка API-ключа...", hud_validating_key_detail = "Определение бесплатного / платного тарифа...",
		dlg_key_saved_title = "API-ключ сохранён и настроен", dlg_key_saved_body_fmt = "Провайдер: %s\nКлюч: %s\nРезультат: %s\n\n%s",
		dlg_key_saved_ok = "Фоновый перевод запускается!", dlg_key_saved_check = "Проверьте правильность введённого ключа.",
		dlg_prov_title = "Выберите провайдера ИИ", dlg_endpoint_title = "OpenAI-совместимый Endpoint", dlg_endpoint_desc = "Введите базовый URL (например http://localhost:8000/v1):",
		hud_fetching_models_title = "Загрузка моделей...", hud_fetching_models_detail_fmt = "Запрос доступных моделей у %s...", dlg_model_title_fmt = "Выберите или введите модель ИИ (%s)",
		dlg_lang_title = "Целевой язык перевода",
		hud_testing_api_title = "Проверка API...", hud_testing_api_detail = "Тест квоты Free vs Paid...",
		dlg_quota_title = "Диагностика квоты API", dlg_quota_body_fmt = "Провайдер: %s\nМодель: %s\nРезультат: %s\nРазмер пакета: %d строк\nИнтервал Anti-429: %d мс",
		dlg_mods_title = "Обнаруженные моды и прогресс",
		dlg_mods_empty_fmt = "Другие переводимые моды не найдены (%s).",
		dlg_mods_header_fmt = "Целевой язык: %s (%s)\nГлобальный кэш: %d строк | %d ID применено\n------------------------------------------------------------",
		dlg_mods_native_lang = "Уже на целевом языке", dlg_mods_item_fmt = "%d. %s [%s]\n   Исходный язык: %s -> %s",
		hud_enabled_title = "HUD Включён", hud_enabled_detail = "Индикатор прогресса будет отображаться при переводе.",
		dlg_retranslate_title = "Пересканировать / Очистить кэш", dlg_retranslate_confirm_fmt = "Удалить ВЕСЬ сохранённый кэш для «%s» и перевести заново?\n\n(Нажмите «Отмена», чтобы просто найти новые строки, сохранив готовый перевод.)",
	},

	-- ========================================================================
	-- POLSKI (GetLanguage() == "Polish")
	-- ========================================================================
	["pl"] = {
		menu_button = "TŁUMACZ AI",
		hud_brand = "JA3 TŁUMACZ AI",
		mod_title = "JA3 Tłumacz AI (Automatyczne tłumaczenie w tle)",
		mod_desc = "Automatycznie wykrywa zainstalowane/aktywne mody do Jagged Alliance 3, rozpoznaje ich język źródłowy i tłumaczy wszystkie teksty w tle bezpośrednio w grze przy użyciu AI (Gemini, OpenAI, OpenRouter, Groq, DeepSeek, Ollama, LM Studio) bez zewnętrznych plików .exe.\n\n• Automatyczny zapis i przywracanie tłumaczeń.\n• Wykrywanie darmowego vs płatnego klucza API (ochrona przed błędem 429).\n• Skrót w grze: Ctrl+Shift+T (lub przycisk 'TŁUMACZ AI').",
		mod_changes = "Natywny tłumacz w tle z interfejsem dopasowanym do języka gry.",
		opt_auto_name = "Automatyczne tłumaczenie w tle",
		opt_auto_help = "Automatycznie wykrywa i tłumaczy teksty modów w tle.",
		opt_lang_name = "Docelowy język tłumaczenia",
		opt_lang_help = "Wybierz język, na który mają być tłumaczone mody.",
		opt_choice_auto_lang = "Auto (Język gry)",
		opt_prov_name = "Dostawca AI",
		opt_prov_help = "Silnik AI. Naciśnij Ctrl+Shift+T, aby wkleić klucz API.",
		opt_model_name = "Model AI",
		opt_model_help = "Wybierz 'Auto (Zapisany w panelu)' lub wskaż model.",
		opt_choice_auto_model = "Auto (Zapisany w panelu)",
		opt_scope_name = "Które mody tłumaczyć",
		opt_scope_help = "'Tylko aktywne mody' lub 'Wszystkie zainstalowane mody'.",
		opt_choice_scope_active = "Tylko aktywne mody",
		opt_choice_scope_all = "Wszystkie zainstalowane mody",
		opt_quota_name = "Auto-kalibracja limitu (Klucz Darmowy vs Płatny)",
		opt_quota_help = "Automatycznie wykrywa typ klucza API i dobiera wielkość paczki oraz odstęp przeciw błędom 429.",
		opt_desc_name = "Tłumacz opisy modów w menu MODS",
		opt_desc_help = "Tłumaczy tytuły i opisy modów w menedżerze modów na Twój język.",
		opt_hud_name = "Pokaż pasek postępu na ekranie",
		opt_hud_help = "Wyświetla dyskretny wskaźnik w prawym górnym rogu podczas tłumaczenia.",
		badge_free = "[DARMOWY]", badge_paid = "[PŁATNY]", badge_local = "[LOKALNE AI]", badge_invalid = "[BŁĘDNY KLUCZ]", badge_auto = "[AUTO]",
		tier_free_fmt = "Klucz Darmowy • Paczka: %d • Odstęp: %.1fs",
		tier_paid_fmt = "Klucz Płatny • Szybki tryb • Paczka: %d • Odstęp: %.2fs",
		tier_local_fmt = "Lokalne AI Offline • Bez limitu (Paczka: %d)",
		tier_invalid = "Nieprawidłowy lub odrzucony klucz API",
		tier_missing_key = "Brak klucza API (Naciśnij Ctrl+Shift+T)",
		tier_unknown = "Oczekiwanie na wykrycie limitu API",
		provider_no_key_tag = " [Bez klucza API]",
		btn_ok = "OK", btn_yes = "Tak", btn_cancel = "Anuluj",
		key_not_set = "Nie skonfigurowano", key_set_short = "Skonfigurowano (••••)", key_set_masked_fmt = "Skonfigurowano (%s••••%s)",
		state_on = "Włączony", state_hidden = "Ukryty", state_active = "Aktywny", state_inactive = "Nieaktywny", state_idle = "Gotowy", state_translating = "Tłumaczenie...",
		status_init = "Inicjalizacja...", status_paused = "Wstrzymano", status_paused_user = "Wstrzymano przez gracza",
		status_restarting = "Ponowne skanowanie...", status_switching_lang = "Zmiana języka...", status_clearing_cache = "Czyszczenie pamięci...",
		hud_paused_detail_fmt = "%s (Ctrl+Shift+T aby wznowić)",
		status_auto_off_fmt = "Auto-tłumaczenie wyłączone (%d zapisanych tekstów)",
		status_scanning = "Skanowanie modów...", hud_scanning_detail = "Sprawdzanie tekstów i języków źródłowych...",
		status_no_mods = "Brak innych aktywnych modów do przetłumaczenia", hud_no_mods_title = "Brak modów", hud_no_mods_detail = "Włącz mody w Menedżerze modów, aby przetłumaczyć je automatycznie.",
		status_done_fmt = "100%% Przetłumaczono (%d tekstów: %s)", hud_all_done_title = "Mody przetłumaczone w 100%!", hud_all_done_detail_fmt = "Zastosowano %d tekstów (%s).",
		status_need_key_fmt = "%d tekstów oczekuje • Podaj klucz API (Ctrl+Shift+T)", hud_need_key_title = "Wymagany klucz API", hud_need_key_detail_fmt = "Wykryto %d nowych tekstów! Naciśnij Ctrl+Shift+T, aby wkleić klucz API.",
		status_calibrating = "Sprawdzanie limitu API...", hud_calibrating_title = "Kalibracja limitu API...", hud_calibrating_detail_fmt = "%d nowych tekstów do tłumaczenia na %s...",
		status_invalid_key = "Błędny klucz API • Naciśnij Ctrl+Shift+T", hud_invalid_key_title = "Błędny klucz API", hud_invalid_key_detail = "Klucz odrzucony. Zaktualizuj go przez Ctrl+Shift+T.",
		status_batch_fmt = "%s: paczka %d/%d (%d%%)", hud_batch_detail_fmt = "%s -> %s • Paczka %d/%d (%d/%d tekstów)",
		hud_saved_live_fmt = "Zapisano na żywo! %d/%d tekstów na %s",
		hud_paused_quota_title = "Tłumaczenie wstrzymane", hud_finished_title = "Tłumaczenie ukończone!", hud_finished_detail_fmt = "Wszystkie aktywne mody przetłumaczone na %s (%d tekstów).",
		err_429_daily = "Osiągnięto dzienny limit tego modelu. Naciśnij Ctrl+Shift+T, aby zmienić model.",
		wait_429_rpm_fmt = "Limit minutowy (429) • Wznowienie za %ds...", wait_retry_fmt = "Ponowne łączenie z AI (próba %d/4)...",
		err_invalid_key_http_fmt = "Nieprawidłowy klucz API (%s). Sprawdź Ctrl+Shift+T.",
		panel_title_fmt = "JA3 TŁUMACZ AI v%s — Panel w tle (Ctrl+Shift+T)",
		menu_1_pause_fmt = "1. [PAUZA] Wstrzymaj tłumaczenie w tle (%s)",
		menu_1_start = "1. [START] Tłumacz / Skanuj mody teraz",
		menu_2_status_fmt = "2. [STATUS] %s | Pamięć: %d tekstów",
		menu_3_key_fmt = "3. [KLUCZ API] Wklej lub zmień klucz API (%s)",
		menu_4_prov_fmt = "4. [DOSTAWCA] Silnik AI: %s",
		menu_5_model_fmt = "5. [MODEL] Model AI: %s (Pobierz z API)",
		menu_6_lang_fmt = "6. [JĘZYK] Język docelowy: %s -> %s",
		menu_7_quota_fmt = "7. [LIMIT API] %s",
		menu_8_mods = "8. [MODY] Wykryte mody, język źródłowy i postęp",
		menu_9_hud_fmt = "9. [HUD] Wskaźnik w rogu ekranu: %s",
		menu_desc_fmt = "10. [OPISY] Tłumacz opisy w menu MODS: %s",
		menu_11_retranslate = "11. [PRZETŁUMACZ PONOWNIE] Skanuj / Wyczyść pamięć języka",
		menu_0_close = "0. Zamknij panel (Tłumaczenie trwa dalej w tle)",
		dlg_status_title = "Status JA3 Tłumacza AI",
		dlg_status_body_fmt = "Stan: %s\nDostawca: %s\nModel: %s\nKlucz API: %s\nProfil limitu: %s\nKalibracja: Paczka = %d tekstów | Odstęp = %d ms\nJęzyk docelowy: %s (%s)\nZapisano na dysku: %d unikalnych tekstów (%d ID)",
		dlg_key_title_fmt = "Klucz API — %s", dlg_key_placeholder = "Wklej klucz API tutaj (Ctrl+V)", dlg_key_desc_fmt = "Naciśnij Ctrl+V, aby wkleić klucz (%s).",
		hud_validating_key_title = "Weryfikacja klucza API...", hud_validating_key_detail = "Wykrywanie limitu Darmowy vs Płatny...",
		dlg_key_saved_title = "Klucz API zapisany", dlg_key_saved_body_fmt = "Dostawca: %s\nKlucz: %s\nWynik: %s\n\n%s",
		dlg_key_saved_ok = "Tłumaczenie w tle zostanie uruchomione!", dlg_key_saved_check = "Sprawdź, czy klucz został poprawnie wklejony.",
		dlg_prov_title = "Wybierz dostawcę AI", dlg_endpoint_title = "Endpoint zgodny z OpenAI", dlg_endpoint_desc = "Podaj bazowy URL (np. http://localhost:8000/v1):",
		hud_fetching_models_title = "Pobieranie modeli...", hud_fetching_models_detail_fmt = "Pobieranie listy modeli z %s...", dlg_model_title_fmt = "Wybierz lub wpisz model AI (%s)",
		dlg_lang_title = "Docelowy język tłumaczenia",
		hud_testing_api_title = "Testowanie API...", hud_testing_api_detail = "Sprawdzanie Darmowy vs Płatny...",
		dlg_quota_title = "Diagnostyka limitu API", dlg_quota_body_fmt = "Dostawca: %s\nModel: %s\nWynik: %s\nRozmiar paczki: %d tekstów\nOdstęp Anti-429: %d ms",
		dlg_mods_title = "Wykryte mody i postęp",
		dlg_mods_empty_fmt = "Nie znaleziono innych modów do tłumaczenia (%s).",
		dlg_mods_header_fmt = "Język docelowy: %s (%s)\nZapisana pamięć: %d unikalnych tekstów | %d ID\n------------------------------------------------------------",
		dlg_mods_native_lang = "Już w języku docelowym", dlg_mods_item_fmt = "%d. %s [%s]\n   Wykryty język: %s -> %s",
		hud_enabled_title = "HUD Włączony", hud_enabled_detail = "Pasek postępu będzie widoczny podczas tłumaczenia.",
		dlg_retranslate_title = "Skanuj / Wyczyść pamięć", dlg_retranslate_confirm_fmt = "Czy chcesz wyczyścić CAŁĄ pamięć tłumaczeń dla '%s' i przetłumaczyć od nowa?\n\n(Wybierz 'Anuluj', aby tylko doskanować nowe teksty.)",
	},

	-- ========================================================================
	-- BAHASA INDONESIA (GetLanguage() == "Indonesian")
	-- ========================================================================
	["id"] = {
		menu_button = "PENERJEMAH AI",
		hud_brand = "JA3 PENERJEMAH AI",
		mod_title = "JA3 Penerjemah AI (Auto-Terjemahan Latar Belakang)",
		mod_desc = "Mendeteksi otomatis mod Jagged Alliance 3 yang terpasang/aktif, mengenali bahasa asli setiap mod, dan menerjemahkan semua teks di latar belakang langsung di dalam game menggunakan AI tanpa file .exe eksternal.\n\n• Menyimpan & memulihkan terjemahan secara otomatis.\n• Deteksi otomatis API Key Gratis vs Berbayar (anti-error 429).\n• Pintasan dalam game: Ctrl+Shift+T (atau tombol 'PENERJEMAH AI').",
		mod_changes = "Penerjemah latar belakang asli dengan antarmuka mengikuti bahasa game.",
		opt_auto_name = "Terjemahkan Otomatis di Latar Belakang",
		opt_auto_help = "Secara otomatis mendeteksi dan menerjemahkan teks mod di latar belakang.",
		opt_lang_name = "Bahasa Tujuan Terjemahan",
		opt_lang_help = "Pilih bahasa tujuan terjemahan mod di dalam game.",
		opt_choice_auto_lang = "Otomatis (Bahasa Game)",
		opt_prov_name = "Penyedia AI",
		opt_prov_help = "Mesin AI yang digunakan. Tekan Ctrl+Shift+T untuk menempelkan API Key.",
		opt_model_name = "Model AI",
		opt_model_help = "Pilih 'Otomatis (Tersimpan di Panel)' atau pilih model langsung.",
		opt_choice_auto_model = "Otomatis (Tersimpan di Panel)",
		opt_scope_name = "Mod yang Diterjemahkan",
		opt_scope_help = "'Hanya Mod Aktif' atau 'Semua Mod Terpasang'.",
		opt_choice_scope_active = "Hanya Mod Aktif",
		opt_choice_scope_all = "Semua Mod Terpasang",
		opt_quota_name = "Kalibrasi Kuota Otomatis (Gratis vs Berbayar)",
		opt_quota_help = "Mendeteksi API key Gratis atau Berbayar dan mengatur ukuran batch & jeda agar bebas error 429.",
		opt_desc_name = "Terjemahkan Deskripsi Mod di Menu MODS",
		opt_desc_help = "Menerjemahkan judul dan deskripsi mod di Manajer Mod dalam game ke bahasa Anda.",
		opt_hud_name = "Tampilkan Indikator Progres di Layar",
		opt_hud_help = "Menampilkan bar kecil di kanan atas saat menerjemahkan di latar belakang.",
		badge_free = "[KUOTA GRATIS]", badge_paid = "[BERBAYAR]", badge_local = "[AI LOKAL]", badge_invalid = "[KEY TIDAK VALID]", badge_auto = "[AUTO]",
		tier_free_fmt = "Kuota Gratis • Batch: %d • Jeda: %.1fd",
		tier_paid_fmt = "Kuota Berbayar • Cepat • Batch: %d • Jeda: %.2fd",
		tier_local_fmt = "AI Lokal Offline • Tanpa Batas (Batch: %d)",
		tier_invalid = "API Key tidak valid atau ditolak",
		tier_missing_key = "API Key belum diatur (Tekan Ctrl+Shift+T)",
		tier_unknown = "Menunggu deteksi kuota otomatis",
		provider_no_key_tag = " [Tanpa API Key]",
		btn_ok = "OK", btn_yes = "Ya", btn_cancel = "Batal",
		key_not_set = "Belum diatur", key_set_short = "Tersimpan (••••)", key_set_masked_fmt = "Tersimpan (%s••••%s)",
		state_on = "Aktif", state_hidden = "Tersembunyi", state_active = "Aktif", state_inactive = "Nonaktif", state_idle = "Siap", state_translating = "Menerjemahkan...",
		status_init = "Menginisialisasi...", status_paused = "Dijeda", status_paused_user = "Dijeda oleh pengguna",
		status_restarting = "Memulai ulang pemindaian...", status_switching_lang = "Mengganti bahasa...", status_clearing_cache = "Menghapus cache...",
		hud_paused_detail_fmt = "%s (Ctrl+Shift+T untuk lanjut)",
		status_auto_off_fmt = "Terjemahan otomatis nonaktif (%d teks diterapkan)",
		status_scanning = "Memindai mod terpasang...", hud_scanning_detail = "Memeriksa teks dan bahasa asli mod...",
		status_no_mods = "Tidak ada mod lain yang perlu diterjemahkan", hud_no_mods_title = "Tidak ada mod tertunda", hud_no_mods_detail = "Aktifkan mod di Mod Manager untuk diterjemahkan otomatis.",
		status_done_fmt = "100%% Diterjemahkan (%d teks aktif dalam %s)", hud_all_done_title = "Mod 100% Diterjemahkan!", hud_all_done_detail_fmt = "%d teks diterapkan dalam %s.",
		status_need_key_fmt = "%d teks tertunda • Atur API Key (Ctrl+Shift+T)", hud_need_key_title = "API Key Diperlukan", hud_need_key_detail_fmt = "%d teks baru ditemukan! Tekan Ctrl+Shift+T untuk menempel API Key.",
		status_calibrating = "Memeriksa kuota API...", hud_calibrating_title = "Kalibrasi Kuota API...", hud_calibrating_detail_fmt = "%d teks baru akan diterjemahkan ke %s...",
		status_invalid_key = "API Key tidak valid • Tekan Ctrl+Shift+T", hud_invalid_key_title = "API Key Tidak Valid", hud_invalid_key_detail = "API Key ditolak penyedia. Perbarui lewat Ctrl+Shift+T.",
		status_batch_fmt = "%s: batch %d/%d (%d%%)", hud_batch_detail_fmt = "%s -> %s • Batch %d/%d (%d/%d teks)",
		hud_saved_live_fmt = "Tersimpan langsung! %d/%d teks ke %s",
		hud_paused_quota_title = "Terjemahan Dijeda", hud_finished_title = "Terjemahan Selesai!", hud_finished_detail_fmt = "Semua mod aktif telah diterjemahkan ke %s (%d teks).",
		err_429_daily = "Kuota harian model ini habis. Tekan Ctrl+Shift+T untuk mengganti model.",
		wait_429_rpm_fmt = "Batas per menit (429) • Lanjut otomatis dalam %dd...", wait_retry_fmt = "Menghubungkan ulang ke AI (percobaan %d/4)...",
		err_invalid_key_http_fmt = "API Key tidak valid (%s). Periksa Ctrl+Shift+T.",
		panel_title_fmt = "JA3 PENERJEMAH AI v%s — Panel Latar Belakang (Ctrl+Shift+T)",
		menu_1_pause_fmt = "1. [JEDA] Jeda Terjemahan Latar Belakang (%s)",
		menu_1_start = "1. [MULAI] Terjemahkan / Pindai Mod Sekarang",
		menu_2_status_fmt = "2. [STATUS] %s | Cache: %d teks",
		menu_3_key_fmt = "3. [API KEY] Tempel atau Ubah API Key (%s)",
		menu_4_prov_fmt = "4. [PENYEDIA] Mesin AI: %s",
		menu_5_model_fmt = "5. [MODEL] Model AI: %s (Ambil dari API)",
		menu_6_lang_fmt = "6. [BAHASA] Bahasa Tujuan: %s -> %s",
		menu_7_quota_fmt = "7. [KUOTA AI] %s",
		menu_8_mods = "8. [MOD] Lihat Mod Terdeteksi, Bahasa Asli & Progres",
		menu_9_hud_fmt = "9. [HUD] Indikator Sudut Layar: %s",
		menu_desc_fmt = "10. [DESKRIPSI] Terjemahkan Deskripsi di Menu MODS: %s",
		menu_11_retranslate = "11. [TERJEMAH ULANG] Pindai Ulang / Hapus Cache Bahasa",
		menu_0_close = "0. Tutup Panel (Terjemahan tetap berjalan di latar belakang)",
		dlg_status_title = "Status JA3 Penerjemah AI",
		dlg_status_body_fmt = "Status: %s\nPenyedia: %s\nModel: %s\nAPI Key: %s\nKuota: %s\nKalibrasi: Batch = %d teks | Jeda = %d ms\nBahasa Tujuan: %s (%s)\nTersimpan di Disk: %d teks unik (%d ID)",
		dlg_key_title_fmt = "API Key — %s", dlg_key_placeholder = "Tempel API Key di sini dengan Ctrl+V", dlg_key_desc_fmt = "Tekan Ctrl+V untuk menempel API Key (%s).",
		hud_validating_key_title = "Memvalidasi API Key...", hud_validating_key_detail = "Mendeteksi kuota Gratis vs Berbayar...",
		dlg_key_saved_title = "API Key Disimpan", dlg_key_saved_body_fmt = "Penyedia: %s\nKey: %s\nHasil: %s\n\n%s",
		dlg_key_saved_ok = "Terjemahan latar belakang dimulai!", dlg_key_saved_check = "Pastikan API Key sudah ditempel dengan benar.",
		dlg_prov_title = "Pilih Penyedia AI", dlg_endpoint_title = "Endpoint Kompatibel OpenAI", dlg_endpoint_desc = "Masukkan URL dasar (mis. http://localhost:8000/v1):",
		hud_fetching_models_title = "Mengambil model...", hud_fetching_models_detail_fmt = "Mengambil daftar model dari %s...", dlg_model_title_fmt = "Pilih atau Ketik Model AI (%s)",
		dlg_lang_title = "Bahasa Tujuan Terjemahan",
		hud_testing_api_title = "Menguji API...", hud_testing_api_detail = "Memeriksa Gratis vs Berbayar...",
		dlg_quota_title = "Diagnostik Kuota API", dlg_quota_body_fmt = "Penyedia: %s\nModel: %s\nHasil: %s\nBatch: %d teks\nJeda Anti-429: %d ms",
		dlg_mods_title = "Mod Terdeteksi & Progres",
		dlg_mods_empty_fmt = "Tidak ada mod lain yang ditemukan (%s).",
		dlg_mods_header_fmt = "Bahasa Tujuan: %s (%s)\nCache Global: %d teks unik | %d ID diterapkan\n------------------------------------------------------------",
		dlg_mods_native_lang = "Sudah dalam bahasa tujuan", dlg_mods_item_fmt = "%d. %s [%s]\n   Bahasa asli: %s -> %s",
		hud_enabled_title = "HUD Aktif", hud_enabled_detail = "Indikator progres akan tampil saat menerjemahkan.",
		dlg_retranslate_title = "Pindai Ulang / Hapus Cache", dlg_retranslate_confirm_fmt = "Hapus SEMUA cache tersimpan untuk '%s' dan terjemahkan ulang dari awal?\n\n(Pilih 'Batal' untuk hanya memindai teks baru.)",
	},

	-- ========================================================================
	-- 简体中文 (GetLanguage() == "Schinese")
	-- ========================================================================
	["zh-CN"] = {
		menu_button = "AI 模组翻译器",
		hud_brand = "JA3 AI 模组翻译器",
		mod_title = "JA3 AI 模组翻译器（后台自动翻译）",
		mod_desc = "自动检测《铁血联盟3》已安装/已启用的模组，识别模组原始语言，并在游戏内后台通过 AI（Google Gemini、OpenAI、OpenRouter、Groq、DeepSeek、Ollama、LM Studio）直接实时翻译所有文本，无需任何外部 exe 程序。\n\n• 自动保存并在启动时瞬间恢复所有已翻译内容。\n• 自动识别免费版与付费版 API Key，智能调节批次与间隔防止 429 超限。\n• 游戏内快捷键：Ctrl+Shift+T（或点击菜单中的“AI 模组翻译器”）。",
		mod_changes = "纯原生游戏内后台自动翻译，界面自动跟随游戏语言，支持免费/付费配额自适应。",
		opt_auto_name = "后台自动翻译模组",
		opt_auto_help = "启用后，进入游戏或启用模组时自动在后台检测并翻译未翻译的模组文本。",
		opt_lang_name = "目标翻译语言",
		opt_lang_help = "选择将模组翻译为哪种目标语言。",
		opt_choice_auto_lang = "自动（跟随游戏语言）",
		opt_prov_name = "AI 服务商",
		opt_prov_help = "翻译使用的 AI 引擎。按 Ctrl+Shift+T 粘贴您的 API Key。",
		opt_model_name = "AI 模型",
		opt_model_help = "选择“自动（使用面板保存的模型）”或直接指定常用模型。",
		opt_choice_auto_model = "自动（使用面板保存的模型）",
		opt_scope_name = "翻译模组范围",
		opt_scope_help = "“仅已启用模组”只翻译当前生效模组；“所有已安装模组”还会预翻译未启用模组。",
		opt_choice_scope_active = "仅已启用模组",
		opt_choice_scope_all = "所有已安装模组",
		opt_quota_name = "自动配额校准（免费 vs 付费 Key）",
		opt_quota_help = "自动检测 API Key 为免费层还是付费层，并自动调整每批条数与请求间隔以避免 429 错误。",
		opt_desc_name = "翻译 MODS 菜单中的模组描述",
		opt_desc_help = "将游戏内模组管理器中的模组标题和描述翻译为您的语言。",
		opt_hud_name = "显示右上角后台进度条",
		opt_hud_help = "后台翻译时在屏幕右上角显示精简进度提示，完成后自动隐藏。",
		badge_free = "[免费配额]", badge_paid = "[付费配额]", badge_local = "[本地 AI]", badge_invalid = "[密钥无效]", badge_auto = "[自动]",
		tier_free_fmt = "免费配额 (Free Tier) • 每批: %d • 间隔: %.1f秒",
		tier_paid_fmt = "付费配额 (Paid Tier) • 高速模式 • 每批: %d • 间隔: %.2f秒",
		tier_local_fmt = "本地离线 AI • 无配额限制（每批: %d）",
		tier_invalid = "API Key 无效或被拒绝",
		tier_missing_key = "未配置 API Key（请按 Ctrl+Shift+T）",
		tier_unknown = "等待自动检测 API 配额",
		provider_no_key_tag = " [免密钥]",
		btn_ok = "确定", btn_yes = "是", btn_cancel = "取消",
		key_not_set = "未设置", key_set_short = "已设置 (••••)", key_set_masked_fmt = "已设置 (%s••••%s)",
		state_on = "已开启", state_hidden = "已隐藏", state_active = "已启用", state_inactive = "未启用", state_idle = "就绪", state_translating = "翻译中...",
		status_init = "正在初始化...", status_paused = "已暂停", status_paused_user = "用户已暂停",
		status_restarting = "正在重新扫描...", status_switching_lang = "正在切换目标语言...", status_clearing_cache = "正在清理缓存...",
		hud_paused_detail_fmt = "%s（按 Ctrl+Shift+T 继续）",
		status_auto_off_fmt = "自动翻译已关闭（已加载 %d 条缓存译文）",
		status_scanning = "正在扫描已安装模组...", hud_scanning_detail = "正在检查模组文本并识别源语言...",
		status_no_mods = "当前没有其他需要翻译的模组", hud_no_mods_title = "无待翻译模组", hud_no_mods_detail = "在模组管理器中启用模组后将自动后台翻译。",
		status_done_fmt = "100%% 已翻译（%d 条文本已生效 · %s）", hud_all_done_title = "模组已 100% 翻译完成！", hud_all_done_detail_fmt = "已应用 %d 条译文（%s）。",
		status_need_key_fmt = "%d 条待翻译 • 请按 Ctrl+Shift+T 设置 API Key", hud_need_key_title = "需要配置 API Key", hud_need_key_detail_fmt = "发现 %d 条新文本！请按 Ctrl+Shift+T 粘贴 API Key。",
		status_calibrating = "正在检测 API 配额（免费 vs 付费）...", hud_calibrating_title = "正在校准 API 配额...", hud_calibrating_detail_fmt = "准备将 %d 条新文本翻译为 %s...",
		status_invalid_key = "API Key 无效 • 请按 Ctrl+Shift+T 修改", hud_invalid_key_title = "API Key 无效", hud_invalid_key_detail = "密钥被服务商拒绝，请按 Ctrl+Shift+T 更新。",
		status_batch_fmt = "%s：批次 %d/%d (%d%%)", hud_batch_detail_fmt = "%s -> %s • 批次 %d/%d（%d/%d 条）",
		hud_saved_live_fmt = "实时已保存！%d/%d 条已翻译为 %s",
		hud_paused_quota_title = "翻译已暂停", hud_finished_title = "翻译全部完成！", hud_finished_detail_fmt = "所有启用模组已翻译为 %s（共保存 %d 条）。",
		err_429_daily = "当前模型今日免费额度已用尽。请按 Ctrl+Shift+T 切换模型。",
		wait_429_rpm_fmt = "触发每分钟限速 (429) • %d 秒后自动继续...", wait_retry_fmt = "正在重连 AI（第 %d/4 次）...",
		err_invalid_key_http_fmt = "API Key 无效或无权限 (%s)，请按 Ctrl+Shift+T 检查。",
		panel_title_fmt = "JA3 AI 模组翻译器 v%s — 后台控制面板 (Ctrl+Shift+T)",
		menu_1_pause_fmt = "1. [暂停] 暂停后台翻译（%s）",
		menu_1_start = "1. [开始] 立即在后台扫描并翻译模组",
		menu_2_status_fmt = "2. [状态] %s | 已缓存：%d 条",
		menu_3_key_fmt = "3. [API KEY] 粘贴或修改密钥（%s）",
		menu_4_prov_fmt = "4. [服务商] AI 引擎：%s",
		menu_5_model_fmt = "5. [模型] AI 模型：%s（从 API 获取列表）",
		menu_6_lang_fmt = "6. [语言] 目标语言：%s -> %s",
		menu_7_quota_fmt = "7. [配额检测] %s",
		menu_8_mods = "8. [模组报告] 查看已检测模组、源语言与翻译进度",
		menu_9_hud_fmt = "9. [HUD 提示] 右上角进度指示器：%s",
		menu_desc_fmt = "10. [模组描述] 翻译 MODS 菜单中的模组描述：%s",
		menu_11_retranslate = "11. [重新翻译] 重新扫描 / 清空当前语言缓存",
		menu_0_close = "0. 关闭面板（翻译将在后台继续运行）",
		dlg_status_title = "JA3 AI 模组翻译器状态",
		dlg_status_body_fmt = "当前状态：%s\nAI 服务商：%s\n当前模型：%s\nAPI Key：%s\n配额类型：%s\n当前参数：每批 = %d 条 | 最小间隔 = %d ms\n实际目标语言：%s (%s)\n磁盘已保存：%d 条唯一译文（%d 个游戏 ID）",
		dlg_key_title_fmt = "API Key — %s", dlg_key_placeholder = "按 Ctrl+V 在此粘贴您的 API Key", dlg_key_desc_fmt = "请按 Ctrl+V 粘贴密钥 (%s)，将安全保存在 AppData/JA3TradutorIA。",
		hud_validating_key_title = "正在验证 API Key...", hud_validating_key_detail = "正在自动识别免费版 / 付费版配额...",
		dlg_key_saved_title = "API Key 已保存并完成校准", dlg_key_saved_body_fmt = "服务商：%s\n密钥：%s\n检测结果：%s\n\n%s",
		dlg_key_saved_ok = "后台自动翻译即将开始！", dlg_key_saved_check = "请检查密钥是否粘贴正确。",
		dlg_prov_title = "选择 AI 服务商", dlg_endpoint_title = "OpenAI 兼容接口地址", dlg_endpoint_desc = "请输入基础 URL（例如 http://localhost:8000/v1）：",
		hud_fetching_models_title = "正在查询模型...", hud_fetching_models_detail_fmt = "正在从 %s 获取可用模型列表...", dlg_model_title_fmt = "选择或输入 AI 模型 (%s)",
		dlg_lang_title = "选择目标翻译语言",
		hud_testing_api_title = "正在测试 API...", hud_testing_api_detail = "正在检测免费 / 付费配额...",
		dlg_quota_title = "API 配额诊断结果", dlg_quota_body_fmt = "服务商：%s\n模型：%s\n诊断：%s\n每批数量：%d 条\n防 429 间隔：%d ms",
		dlg_mods_title = "已检测模组与翻译进度",
		dlg_mods_empty_fmt = "当前范围（%s）未发现其他可翻译模组。",
		dlg_mods_header_fmt = "目标语言：%s (%s)\n全局缓存：%d 条唯一译文 | %d 个已应用 ID\n------------------------------------------------------------",
		dlg_mods_native_lang = "已为目标语言", dlg_mods_item_fmt = "%d. %s [%s]\n   识别语言：%s -> %s",
		hud_enabled_title = "HUD 已开启", hud_enabled_detail = "后台翻译时将在右上角显示进度。",
		dlg_retranslate_title = "重新扫描 / 清空缓存", dlg_retranslate_confirm_fmt = "确定要清空“%s”的全部已保存译文并从头重新翻译吗？\n\n（点击“取消”则保留现有译文，仅扫描新增文本。）",
	},

	-- ========================================================================
	-- 繁體中文 (GetLanguage() == "Tchinese")
	-- ========================================================================
	["zh-TW"] = {
		menu_button = "AI 模組翻譯器",
		hud_brand = "JA3 AI 模組翻譯器",
		mod_title = "JA3 AI 模組翻譯器（背景自動翻譯）",
		mod_desc = "自動偵測《鐵血聯盟3》已安裝/已啟用的模組，識別原始語言，並在遊戲內背景透過 AI（Google Gemini、OpenAI、OpenRouter、Groq、DeepSeek、Ollama、LM Studio）直接即時翻譯所有文本，無需任何外部執行檔。\n\n• 自動儲存並在啟動時瞬間還原所有譯文。\n• 自動識別免費版與付費版 API Key，智慧調整批次與間隔防止 429 錯誤。\n• 遊戲內快捷鍵：Ctrl+Shift+T（或點擊選單中的「AI 模組翻譯器」）。",
		mod_changes = "純原生遊戲內背景自動翻譯，介面自動跟隨遊戲語言，支援免費/付費配額自動校準。",
		opt_auto_name = "背景自動翻譯模組",
		opt_auto_help = "啟用後，進入遊戲或啟用模組時自動在背景偵測並翻譯未翻譯的模組文本。",
		opt_lang_name = "目標翻譯語言",
		opt_lang_help = "選擇將模組翻譯為哪種目標語言。",
		opt_choice_auto_lang = "自動（跟隨遊戲語言）",
		opt_prov_name = "AI 供應商",
		opt_prov_help = "翻譯使用的 AI 引擎。按 Ctrl+Shift+T 貼上您的 API Key。",
		opt_model_name = "AI 模型",
		opt_model_help = "選擇「自動（使用面板儲存的模型）」或直接指定模型。",
		opt_choice_auto_model = "自動（使用面板儲存的模型）",
		opt_scope_name = "翻譯模組範圍",
		opt_scope_help = "「僅已啟用模組」或「所有已安裝模組」。",
		opt_choice_scope_active = "僅已啟用模組",
		opt_choice_scope_all = "所有已安裝模組",
		opt_quota_name = "自動配額校準（免費 vs 付費 Key）",
		opt_quota_help = "自動偵測免費或付費 API Key，調整批次與間隔避免 429 錯誤。",
		opt_desc_name = "翻譯 MODS 選單中的模組描述",
		opt_desc_help = "將遊戲內模組管理器中的模組標題和描述翻譯為您的語言。",
		opt_hud_name = "顯示右上角背景進度條",
		opt_hud_help = "背景翻譯時於右上角顯示精簡進度提示，完成後自動隱藏。",
		badge_free = "[免費配額]", badge_paid = "[付費配額]", badge_local = "[本機 AI]", badge_invalid = "[金鑰無效]", badge_auto = "[自動]",
		tier_free_fmt = "免費配額 (Free Tier) • 每批: %d • 間隔: %.1f秒",
		tier_paid_fmt = "付費配額 (Paid Tier) • 高速模式 • 每批: %d • 間隔: %.2f秒",
		tier_local_fmt = "本機離線 AI • 無配額限制（每批: %d）",
		tier_invalid = "API Key 無效或遭拒絕",
		tier_missing_key = "尚未設定 API Key（請按 Ctrl+Shift+T）",
		tier_unknown = "等待自動偵測 API 配額",
		provider_no_key_tag = " [免金鑰]",
		btn_ok = "確定", btn_yes = "是", btn_cancel = "取消",
		key_not_set = "未設定", key_set_short = "已設定 (••••)", key_set_masked_fmt = "已設定 (%s••••%s)",
		state_on = "已開啟", state_hidden = "已隱藏", state_active = "已啟用", state_inactive = "未啟用", state_idle = "就緒", state_translating = "翻譯中...",
		status_init = "正在初始化...", status_paused = "已暫停", status_paused_user = "使用者已暫停",
		status_restarting = "正在重新掃描...", status_switching_lang = "正在切換目標語言...", status_clearing_cache = "正在清除快取...",
		hud_paused_detail_fmt = "%s（按 Ctrl+Shift+T 繼續）",
		status_auto_off_fmt = "自動翻譯已關閉（已套用 %d 筆快取譯文）",
		status_scanning = "正在掃描已安裝模組...", hud_scanning_detail = "正在檢查模組文本與原始語言...",
		status_no_mods = "目前沒有其他需要翻譯的模組", hud_no_mods_title = "無待翻譯模組", hud_no_mods_detail = "在模組管理器啟用模組後將自動背景翻譯。",
		status_done_fmt = "100%% 已翻譯（%d 筆文本已生效 · %s）", hud_all_done_title = "模組已 100% 翻譯完成！", hud_all_done_detail_fmt = "已套用 %d 筆譯文（%s）。",
		status_need_key_fmt = "%d 筆待翻譯 • 請按 Ctrl+Shift+T 設定 API Key", hud_need_key_title = "需要設定 API Key", hud_need_key_detail_fmt = "發現 %d 筆新文本！請按 Ctrl+Shift+T 貼上 API Key。",
		status_calibrating = "正在偵測 API 配額（免費 vs 付費）...", hud_calibrating_title = "正在校準 API 配額...", hud_calibrating_detail_fmt = "準備將 %d 筆新文本翻譯為 %s...",
		status_invalid_key = "API Key 無效 • 請按 Ctrl+Shift+T 修改", hud_invalid_key_title = "API Key 無效", hud_invalid_key_detail = "金鑰遭拒絕，請按 Ctrl+Shift+T 更新。",
		status_batch_fmt = "%s：批次 %d/%d (%d%%)", hud_batch_detail_fmt = "%s -> %s • 批次 %d/%d（%d/%d 筆）",
		hud_saved_live_fmt = "即時已儲存！%d/%d 筆已翻譯為 %s",
		hud_paused_quota_title = "翻譯已暫停", hud_finished_title = "翻譯全部完成！", hud_finished_detail_fmt = "所有啟用模組已翻譯為 %s（共儲存 %d 筆）。",
		err_429_daily = "此模型今日免費額度已用盡，請按 Ctrl+Shift+T 切換模型。",
		wait_429_rpm_fmt = "每分鐘限速 (429) • %d 秒後自動繼續...", wait_retry_fmt = "正在重連 AI（第 %d/4 次）...",
		err_invalid_key_http_fmt = "API Key 無效或無權限 (%s)，請按 Ctrl+Shift+T 檢查。",
		panel_title_fmt = "JA3 AI 模組翻譯器 v%s — 背景控制面板 (Ctrl+Shift+T)",
		menu_1_pause_fmt = "1. [暫停] 暫停背景翻譯（%s）",
		menu_1_start = "1. [開始] 立即在背景掃描並翻譯模組",
		menu_2_status_fmt = "2. [狀態] %s | 已快取：%d 筆",
		menu_3_key_fmt = "3. [API KEY] 貼上或修改金鑰（%s）",
		menu_4_prov_fmt = "4. [供應商] AI 引擎：%s",
		menu_5_model_fmt = "5. [模型] AI 模型：%s（從 API 取得清單）",
		menu_6_lang_fmt = "6. [語言] 目標語言：%s -> %s",
		menu_7_quota_fmt = "7. [配額偵測] %s",
		menu_8_mods = "8. [模組報告] 查看已偵測模組、原始語言與進度",
		menu_9_hud_fmt = "9. [HUD 提示] 右上角進度指示器：%s",
		menu_desc_fmt = "10. [模組描述] 翻譯 MODS 選單中的模組描述：%s",
		menu_11_retranslate = "11. [重新翻譯] 重新掃描 / 清除目前語言快取",
		menu_0_close = "0. 關閉面板（翻譯將在背景繼續執行）",
		dlg_status_title = "JA3 AI 模組翻譯器狀態",
		dlg_status_body_fmt = "目前狀態：%s\nAI 供應商：%s\n目前模型：%s\nAPI Key：%s\n配額類型：%s\n目前參數：每批 = %d 筆 | 最小間隔 = %d ms\n實際目標語言：%s (%s)\n磁碟已儲存：%d 筆唯一譯文（%d 個遊戲 ID）",
		dlg_key_title_fmt = "API Key — %s", dlg_key_placeholder = "按 Ctrl+V 在此貼上您的 API Key", dlg_key_desc_fmt = "請按 Ctrl+V 貼上金鑰 (%s)，將儲存於 AppData/JA3TradutorIA。",
		hud_validating_key_title = "正在驗證 API Key...", hud_validating_key_detail = "正在自動識別免費版 / 付費版配額...",
		dlg_key_saved_title = "API Key 已儲存並完成校準", dlg_key_saved_body_fmt = "供應商：%s\n金鑰：%s\n偵測結果：%s\n\n%s",
		dlg_key_saved_ok = "背景自動翻譯即將開始！", dlg_key_saved_check = "請確認金鑰是否貼上正確。",
		dlg_prov_title = "選擇 AI 供應商", dlg_endpoint_title = "OpenAI 相容介面網址", dlg_endpoint_desc = "請輸入基礎 URL（例如 http://localhost:8000/v1）：",
		hud_fetching_models_title = "正在查詢模型...", hud_fetching_models_detail_fmt = "正在從 %s 取得可用模型清單...", dlg_model_title_fmt = "選擇或輸入 AI 模型 (%s)",
		dlg_lang_title = "選擇目標翻譯語言",
		hud_testing_api_title = "正在測試 API...", hud_testing_api_detail = "正在偵測免費 / 付費配額...",
		dlg_quota_title = "API 配額診斷結果", dlg_quota_body_fmt = "供應商：%s\n模型：%s\n診斷：%s\n每批數量：%d 筆\n防 429 間隔：%d ms",
		dlg_mods_title = "已偵測模組與翻譯進度",
		dlg_mods_empty_fmt = "目前範圍（%s）未發現其他可翻譯模組。",
		dlg_mods_header_fmt = "目標語言：%s (%s)\n全域快取：%d 筆唯一譯文 | %d 個已套用 ID\n------------------------------------------------------------",
		dlg_mods_native_lang = "已為目標語言", dlg_mods_item_fmt = "%d. %s [%s]\n   識別語言：%s -> %s",
		hud_enabled_title = "HUD 已開啟", hud_enabled_detail = "背景翻譯時將於右上角顯示進度。",
		dlg_retranslate_title = "重新掃描 / 清除快取", dlg_retranslate_confirm_fmt = "確定要清除「%s」的全部已儲存譯文並從頭重新翻譯嗎？\n\n（點擊「取消」則保留現有譯文，僅掃描新增文本。）",
	},
}

-- ============================================================================
-- Strings adicionais (Seleção de Mods & Idiomas Ignorados) para todos os 10 idiomas
-- ============================================================================
local FILTER_UI_STRINGS = {
	["en"] = {
		opt_scope_help = "'Active Mods Only' or 'All Installed Mods' translate mods except ignored ones. 'Selected Mods Only' translates only mods picked in Ctrl+Shift+T.",
		opt_choice_scope_selected = "Selected Mods Only (Ctrl+Shift+T)",
		opt_ignore_lang_name = "Ignore Mods Already in Language",
		opt_ignore_lang_help = "Skip mods already in the game's language or a chosen language. Press Ctrl+Shift+T to ignore multiple languages at once.",
		opt_choice_ignore_auto = "Auto (Saved in Panel)",
		opt_choice_ignore_game = "Game Language",
		opt_choice_ignore_none = "Target Language Only",

		status_all_skipped_fmt = "No mods to translate (%d skipped by filters)",
		hud_all_skipped_title = "All Mods Skipped by Filters",
		hud_all_skipped_detail_fmt = "%d mods ignored by your mod/language filters. Press Ctrl+Shift+T to adjust.",

		menu_8_mods_fmt = "8. [MODS] Choose Mods & Progress (%s)",
		menu_9_ignore_langs_fmt = "9. [IGNORE LANGS] Skip Mods in Language: %s",
		menu_10_hud_fmt = "10. [HUD] Corner Progress Banner: %s",
		menu_11_desc_fmt = "11. [MOD DESCRIPTIONS] Translate Descriptions in MODS Menu: %s",
		menu_12_retranslate = "12. [RE-TRANSLATE] Rescan / Clear Language Cache",
		dlg_status_filters_fmt = "\nMods Filter: %s\nIgnored Languages: %s",

		dlg_mods_picker_title = "Choose Mods to Translate (Click a mod to toggle)",
		mods_picker_mode_fmt = "[MODE] Translation Scope: %s (Click to change)",
		mods_picker_enable_all = "[+] Enable All Listed Mods",
		mods_picker_pick_manual = "[-] Uncheck All (Choose Manually)",
		mods_picker_show_inactive_fmt = "[LIST] Show Inactive Installed Mods: %s",
		mods_picker_view_report = "[i] View Detailed Progress Report",
		mods_picker_back = "0. Back (Apply changes)",
		dlg_mods_scope_title = "Choose Mod Translation Mode",
		dlg_force_mod_title = "Force-Translate Ignored Mod?",
		dlg_force_mod_confirm_fmt = "Mod '%s' is skipped by language rules (%s).\n\nDo you want to force-translate this mod anyway?",

		mod_status_user_ignored = "Ignored by user",
		mod_status_not_selected = "Not selected",
		mod_status_target_lang_fmt = "Already in target lang (%s)",
		mod_status_game_lang_fmt = "Ignored: Game lang (%s)",
		mod_status_ignored_lang_fmt = "Ignored lang (%s)",
		mod_status_official_tag = "official",
		mod_status_forced_fmt = "Forced: %s",

		mods_summary_active = "Active Mods",
		mods_summary_active_ignored_fmt = "Active (%d ignored)",
		mods_summary_all = "All Installed",
		mods_summary_all_ignored_fmt = "All (%d ignored)",
		mods_summary_selected_fmt = "Manual: %d selected",

		dlg_ignore_langs_title = "Ignore Mods Already in Language (Click to toggle)",
		ignore_game_lang_item_fmt = "[%s] Game Language (%s)",
		ignore_target_lang_item_fmt = "[%s] Target Language (%s)",
		ignore_clear_all = "[-] Reset to Target Language Only",
		ignore_summary_target_only = "Target Only",
		ignore_summary_none = "None",
		ignore_summary_game_fmt = "Game (%s)",
	},
	["pt"] = {
		opt_scope_help = "'Apenas Mods Ativos' ou 'Todos os Mods Instalados' traduz todos exceto os ignorados. 'Apenas Mods Selecionados' traduz só os marcados em Ctrl+Shift+T.",
		opt_choice_scope_selected = "Apenas Mods Selecionados (Ctrl+Shift+T)",
		opt_ignore_lang_name = "Ignorar Mods Já no Idioma",
		opt_ignore_lang_help = "Ignora mods que já estejam no idioma do jogo ou em um idioma escolhido. Pressione Ctrl+Shift+T para ignorar vários idiomas ao mesmo tempo.",
		opt_choice_ignore_auto = "Auto (Salvo no Painel)",
		opt_choice_ignore_game = "Idioma do Jogo",
		opt_choice_ignore_none = "Apenas Idioma Destino",

		status_all_skipped_fmt = "Nenhum mod pendente (%d ignorados pelos filtros)",
		hud_all_skipped_title = "Todos os Mods Ignorados pelos Filtros",
		hud_all_skipped_detail_fmt = "%d mods ignorados pelos filtros de mods/idiomas. Pressione Ctrl+Shift+T para ajustar.",

		menu_8_mods_fmt = "8. [MODS] Escolher Mods & Progresso (%s)",
		menu_9_ignore_langs_fmt = "9. [IGNORAR IDIOMAS] Ignorar Mods no Idioma: %s",
		menu_10_hud_fmt = "10. [HUD] Indicador no Canto da Tela: %s",
		menu_11_desc_fmt = "11. [DESCRIÇÕES] Traduzir Descrições no Menu MODS: %s",
		menu_12_retranslate = "12. [RE-TRADUZIR] Re-verificar / Limpar Cache do Idioma",
		dlg_status_filters_fmt = "\nFiltro de Mods: %s\nIdiomas Ignorados: %s",

		dlg_mods_picker_title = "Escolher Mods para Traduzir (Clique para alternar)",
		mods_picker_mode_fmt = "[MODO] Escopo: %s (Clique para mudar)",
		mods_picker_enable_all = "[+] Ativar Todos os Mods Listados",
		mods_picker_pick_manual = "[-] Desmarcar Todos (Escolher Manualmente)",
		mods_picker_show_inactive_fmt = "[LISTA] Mostrar Mods Inativos Instalados: %s",
		mods_picker_view_report = "[i] Ver Relatório Detalhado de Progresso",
		mods_picker_back = "0. Voltar (Aplicar alterações)",
		dlg_mods_scope_title = "Escolha o Modo de Seleção de Mods",
		dlg_force_mod_title = "Forçar Tradução de Mod Ignorado?",
		dlg_force_mod_confirm_fmt = "O mod '%s' está ignorado pelas regras de idioma (%s).\n\nDeseja forçar a tradução deste mod mesmo assim?",

		mod_status_user_ignored = "Ignorado pelo usuário",
		mod_status_not_selected = "Não selecionado",
		mod_status_target_lang_fmt = "Já no idioma destino (%s)",
		mod_status_game_lang_fmt = "Ignorado: Idioma do jogo (%s)",
		mod_status_ignored_lang_fmt = "Idioma ignorado (%s)",
		mod_status_official_tag = "oficial",
		mod_status_forced_fmt = "Forçado: %s",

		mods_summary_active = "Mods Ativos",
		mods_summary_active_ignored_fmt = "Ativos (%d ignorados)",
		mods_summary_all = "Todos Instalados",
		mods_summary_all_ignored_fmt = "Todos (%d ignorados)",
		mods_summary_selected_fmt = "Manual: %d selecionados",

		dlg_ignore_langs_title = "Ignorar Mods Já no Idioma (Clique para alternar)",
		ignore_game_lang_item_fmt = "[%s] Idioma do Jogo (%s)",
		ignore_target_lang_item_fmt = "[%s] Idioma Destino (%s)",
		ignore_clear_all = "[-] Restaurar para Apenas Idioma Destino",
		ignore_summary_target_only = "Apenas Destino",
		ignore_summary_none = "Nenhum",
		ignore_summary_game_fmt = "Jogo (%s)",
	},
	["es"] = {
		opt_scope_help = "'Solo Mods Activos' o 'Todos' traduce todos salvo los ignorados. 'Solo Mods Seleccionados' traduce solo los elegidos en Ctrl+Shift+T.",
		opt_choice_scope_selected = "Solo Mods Seleccionados (Ctrl+Shift+T)",
		opt_ignore_lang_name = "Ignorar Mods Ya en Idioma",
		opt_ignore_lang_help = "Omite mods que ya estén en el idioma del juego o en un idioma elegido. Pulsa Ctrl+Shift+T para ignorar varios idiomas.",
		opt_choice_ignore_auto = "Auto (Guardado en Panel)",
		opt_choice_ignore_game = "Idioma del Juego",
		opt_choice_ignore_none = "Solo Idioma Destino",

		status_all_skipped_fmt = "Sin mods por traducir (%d omitidos por filtros)",
		hud_all_skipped_title = "Mods Omitidos por Filtros",
		hud_all_skipped_detail_fmt = "%d mods ignorados por tus filtros de mods/idiomas. Pulsa Ctrl+Shift+T para ajustar.",

		menu_8_mods_fmt = "8. [MODS] Elegir Mods y Progreso (%s)",
		menu_9_ignore_langs_fmt = "9. [IGNORAR IDIOMAS] Omitir Mods en Idioma: %s",
		menu_10_hud_fmt = "10. [HUD] Indicador en Pantalla: %s",
		menu_11_desc_fmt = "11. [DESCRIPCIONES] Traducir Descripciones en Menú MODS: %s",
		menu_12_retranslate = "12. [RE-TRADUCIR] Re-escanear / Limpiar Caché del Idioma",
		dlg_status_filters_fmt = "\nFiltro de Mods: %s\nIdiomas Ignorados: %s",

		dlg_mods_picker_title = "Elegir Mods para Traducir (Clic para alternar)",
		mods_picker_mode_fmt = "[MODO] Alcance: %s (Clic para cambiar)",
		mods_picker_enable_all = "[+] Activar Todos los Mods Listados",
		mods_picker_pick_manual = "[-] Desmarcar Todos (Elegir Manualmente)",
		mods_picker_show_inactive_fmt = "[LISTA] Mostrar Mods Inactivos Instalados: %s",
		mods_picker_view_report = "[i] Ver Informe Detallado de Progreso",
		mods_picker_back = "0. Volver (Aplicar cambios)",
		dlg_mods_scope_title = "Elegir Modo de Selección de Mods",
		dlg_force_mod_title = "¿Forzar Traducción del Mod?",
		dlg_force_mod_confirm_fmt = "El mod '%s' está omitido por reglas de idioma (%s).\n\n¿Deseas forzar su traducción igualmente?",

		mod_status_user_ignored = "Ignorado por usuario",
		mod_status_not_selected = "No seleccionado",
		mod_status_target_lang_fmt = "Ya en idioma destino (%s)",
		mod_status_game_lang_fmt = "Ignorado: Idioma del juego (%s)",
		mod_status_ignored_lang_fmt = "Idioma ignorado (%s)",
		mod_status_official_tag = "oficial",
		mod_status_forced_fmt = "Forzado: %s",

		mods_summary_active = "Mods Activos",
		mods_summary_active_ignored_fmt = "Activos (%d ignorados)",
		mods_summary_all = "Todos Instalados",
		mods_summary_all_ignored_fmt = "Todos (%d ignorados)",
		mods_summary_selected_fmt = "Manual: %d seleccionados",

		dlg_ignore_langs_title = "Ignorar Mods Ya en Idioma (Clic para alternar)",
		ignore_game_lang_item_fmt = "[%s] Idioma del Juego (%s)",
		ignore_target_lang_item_fmt = "[%s] Idioma Destino (%s)",
		ignore_clear_all = "[-] Restablecer a Solo Idioma Destino",
		ignore_summary_target_only = "Solo Destino",
		ignore_summary_none = "Ninguno",
		ignore_summary_game_fmt = "Juego (%s)",
	},
	["fr"] = {
		opt_scope_help = "'Mods Actifs' ou 'Tous' traduit tout sauf les mods ignorés. 'Mods Sélectionnés' traduit uniquement ceux choisis dans Ctrl+Shift+T.",
		opt_choice_scope_selected = "Mods Sélectionnés Uniquement (Ctrl+Shift+T)",
		opt_ignore_lang_name = "Ignorer les Mods Déjà dans la Langue",
		opt_ignore_lang_help = "Ignore les mods déjà dans la langue du jeu ou dans une langue choisie. Appuyez sur Ctrl+Shift+T pour en ignorer plusieurs.",
		opt_choice_ignore_auto = "Auto (Enregistré dans le Panneau)",
		opt_choice_ignore_game = "Langue du Jeu",
		opt_choice_ignore_none = "Langue Cible Uniquement",

		status_all_skipped_fmt = "Aucun mod à traduire (%d ignorés par les filtres)",
		hud_all_skipped_title = "Mods Ignorés par les Filtres",
		hud_all_skipped_detail_fmt = "%d mods ignorés par vos filtres de mods/langues. Appuyez sur Ctrl+Shift+T.",

		menu_8_mods_fmt = "8. [MODS] Choisir les Mods & Progression (%s)",
		menu_9_ignore_langs_fmt = "9. [IGNORER LANGUES] Ignorer les Mods en : %s",
		menu_10_hud_fmt = "10. [HUD] Indicateur à l'Écran : %s",
		menu_11_desc_fmt = "11. [DESCRIPTIONS] Traduire les Descriptions dans MODS : %s",
		menu_12_retranslate = "12. [RE-TRADUIRE] Réanalyser / Vider le Cache de la Langue",
		dlg_status_filters_fmt = "\nFiltre de Mods : %s\nLangues Ignorées : %s",

		dlg_mods_picker_title = "Choisir les Mods à Traduire (Cliquez pour basculer)",
		mods_picker_mode_fmt = "[MODE] Portée : %s (Cliquer pour changer)",
		mods_picker_enable_all = "[+] Activer Tous les Mods Listés",
		mods_picker_pick_manual = "[-] Tout Décocher (Choix Manuel)",
		mods_picker_show_inactive_fmt = "[LISTE] Afficher les Mods Inactifs : %s",
		mods_picker_view_report = "[i] Voir le Rapport Détaillé",
		mods_picker_back = "0. Retour (Appliquer)",
		dlg_mods_scope_title = "Choisir le Mode de Sélection des Mods",
		dlg_force_mod_title = "Forcer la Traduction du Mod ?",
		dlg_force_mod_confirm_fmt = "Le mod '%s' est ignoré par les règles de langue (%s).\n\nVoulez-vous quand même forcer sa traduction ?",

		mod_status_user_ignored = "Ignoré par l'utilisateur",
		mod_status_not_selected = "Non sélectionné",
		mod_status_target_lang_fmt = "Déjà en langue cible (%s)",
		mod_status_game_lang_fmt = "Ignoré : Langue du jeu (%s)",
		mod_status_ignored_lang_fmt = "Langue ignorée (%s)",
		mod_status_official_tag = "officiel",
		mod_status_forced_fmt = "Forcé : %s",

		mods_summary_active = "Mods Actifs",
		mods_summary_active_ignored_fmt = "Actifs (%d ignorés)",
		mods_summary_all = "Tous Installés",
		mods_summary_all_ignored_fmt = "Tous (%d ignorés)",
		mods_summary_selected_fmt = "Manuel : %d sélectionnés",

		dlg_ignore_langs_title = "Ignorer les Mods Déjà dans la Langue (Cliquez)",
		ignore_game_lang_item_fmt = "[%s] Langue du Jeu (%s)",
		ignore_target_lang_item_fmt = "[%s] Langue Cible (%s)",
		ignore_clear_all = "[-] Réinitialiser à Langue Cible Uniquement",
		ignore_summary_target_only = "Cible Uniquement",
		ignore_summary_none = "Aucune",
		ignore_summary_game_fmt = "Jeu (%s)",
	},
	["de"] = {
		opt_scope_help = "'Nur aktive Mods' oder 'Alle' übersetzt alle außer ignorierten. 'Nur ausgewählte Mods' übersetzt nur in Ctrl+Shift+T gewählte Mods.",
		opt_choice_scope_selected = "Nur ausgewählte Mods (Ctrl+Shift+T)",
		opt_ignore_lang_name = "Mods in Sprache ignorieren",
		opt_ignore_lang_help = "Überspringt Mods, die bereits in der Spielsprache oder einer gewählten Sprache sind. Ctrl+Shift+T unterstützt mehrere Sprachen.",
		opt_choice_ignore_auto = "Auto (Im Panel gespeichert)",
		opt_choice_ignore_game = "Spielsprache",
		opt_choice_ignore_none = "Nur Zielsprache",

		status_all_skipped_fmt = "Keine Mods zu übersetzen (%d durch Filter übersprungen)",
		hud_all_skipped_title = "Mods durch Filter übersprungen",
		hud_all_skipped_detail_fmt = "%d Mods durch Mod-/Sprachfilter ignoriert. Drücke Ctrl+Shift+T zum Anpassen.",

		menu_8_mods_fmt = "8. [MODS] Mods auswählen & Fortschritt (%s)",
		menu_9_ignore_langs_fmt = "9. [SPRACHEN IGNORIEREN] Ignorierte Sprachen: %s",
		menu_10_hud_fmt = "10. [HUD] Fortschrittsanzeige oben rechts: %s",
		menu_11_desc_fmt = "11. [BESCHREIBUNGEN] Mod-Beschreibungen im MODS-Menü: %s",
		menu_12_retranslate = "12. [NEU ÜBERSETZEN] Neu scannen / Sprach-Cache leeren",
		dlg_status_filters_fmt = "\nMod-Filter: %s\nIgnorierte Sprachen: %s",

		dlg_mods_picker_title = "Mods zum Übersetzen wählen (Klick zum Umschalten)",
		mods_picker_mode_fmt = "[MODUS] Bereich: %s (Klick zum Ändern)",
		mods_picker_enable_all = "[+] Alle gelisteten Mods aktivieren",
		mods_picker_pick_manual = "[-] Alle abwählen (Manuelle Auswahl)",
		mods_picker_show_inactive_fmt = "[LISTE] Inaktive installierte Mods zeigen: %s",
		mods_picker_view_report = "[i] Detaillierten Fortschrittsbericht anzeigen",
		mods_picker_back = "0. Zurück (Änderungen anwenden)",
		dlg_mods_scope_title = "Mod-Auswahlmodus wählen",
		dlg_force_mod_title = "Übersetzung erzwingen?",
		dlg_force_mod_confirm_fmt = "Mod '%s' wird durch Sprachregeln übersprungen (%s).\n\nÜbersetzung trotzdem erzwingen?",

		mod_status_user_ignored = "Vom Benutzer ignoriert",
		mod_status_not_selected = "Nicht ausgewählt",
		mod_status_target_lang_fmt = "Bereits in Zielsprache (%s)",
		mod_status_game_lang_fmt = "Ignoriert: Spielsprache (%s)",
		mod_status_ignored_lang_fmt = "Ignorierte Sprache (%s)",
		mod_status_official_tag = "offiziell",
		mod_status_forced_fmt = "Erzwungen: %s",

		mods_summary_active = "Aktive Mods",
		mods_summary_active_ignored_fmt = "Aktiv (%d ignoriert)",
		mods_summary_all = "Alle installiert",
		mods_summary_all_ignored_fmt = "Alle (%d ignoriert)",
		mods_summary_selected_fmt = "Manuell: %d gewählt",

		dlg_ignore_langs_title = "Mods in Sprache ignorieren (Klick zum Umschalten)",
		ignore_game_lang_item_fmt = "[%s] Spielsprache (%s)",
		ignore_target_lang_item_fmt = "[%s] Zielsprache (%s)",
		ignore_clear_all = "[-] Zurücksetzen auf Nur Zielsprache",
		ignore_summary_target_only = "Nur Zielsprache",
		ignore_summary_none = "Keine",
		ignore_summary_game_fmt = "Spiel (%s)",
	},
	["ru"] = {
		opt_scope_help = "«Только активные» или «Все» переводят моды кроме исключённых. «Только выбранные» переводит только отмеченные в Ctrl+Shift+T.",
		opt_choice_scope_selected = "Только выбранные моды (Ctrl+Shift+T)",
		opt_ignore_lang_name = "Игнорировать моды на языке",
		opt_ignore_lang_help = "Пропускает моды, уже переведённые на язык игры или выбранный язык. Через Ctrl+Shift+T можно выбрать несколько языков.",
		opt_choice_ignore_auto = "Авто (Из панели)",
		opt_choice_ignore_game = "Язык игры",
		opt_choice_ignore_none = "Только целевой язык",

		status_all_skipped_fmt = "Нет модов для перевода (%d пропущено фильтрами)",
		hud_all_skipped_title = "Моды пропущены фильтрами",
		hud_all_skipped_detail_fmt = "%d модов пропущено фильтрами модов/языков. Нажмите Ctrl+Shift+T для настройки.",

		menu_8_mods_fmt = "8. [МОДЫ] Выбор модов и прогресс (%s)",
		menu_9_ignore_langs_fmt = "9. [ИГНОР ЯЗЫКОВ] Пропускать моды на языке: %s",
		menu_10_hud_fmt = "10. [HUD] Индикатор в углу экрана: %s",
		menu_11_desc_fmt = "11. [ОПИСАНИЯ] Переводить описания в меню МОДЫ: %s",
		menu_12_retranslate = "12. [ПЕРЕПЕРЕВОД] Пересканировать / Очистить кэш языка",
		dlg_status_filters_fmt = "\nФильтр модов: %s\nИгнорируемые языки: %s",

		dlg_mods_picker_title = "Выберите моды для перевода (Нажмите для переключения)",
		mods_picker_mode_fmt = "[РЕЖИМ] Область: %s (Нажмите для смены)",
		mods_picker_enable_all = "[+] Включить все моды в списке",
		mods_picker_pick_manual = "[-] Снять все отметки (Выбрать вручную)",
		mods_picker_show_inactive_fmt = "[СПИСОК] Показывать неактивные моды: %s",
		mods_picker_view_report = "[i] Подробный отчёт о прогрессе",
		mods_picker_back = "0. Назад (Применить изменения)",
		dlg_mods_scope_title = "Режим выбора модов",
		dlg_force_mod_title = "Принудительно перевести мод?",
		dlg_force_mod_confirm_fmt = "Мод «%s» пропущен правилами языка (%s).\n\nВсё равно принудительно перевести этот мод?",

		mod_status_user_ignored = "Игнорируется игроком",
		mod_status_not_selected = "Не выбран",
		mod_status_target_lang_fmt = "Уже на целевом языке (%s)",
		mod_status_game_lang_fmt = "Пропущен: Язык игры (%s)",
		mod_status_ignored_lang_fmt = "Игнорируемый язык (%s)",
		mod_status_official_tag = "официальный",
		mod_status_forced_fmt = "Принудительно: %s",

		mods_summary_active = "Активные моды",
		mods_summary_active_ignored_fmt = "Активные (%d игнор.)",
		mods_summary_all = "Все установленные",
		mods_summary_all_ignored_fmt = "Все (%d игнор.)",
		mods_summary_selected_fmt = "Вручную: %d выбрано",

		dlg_ignore_langs_title = "Игнорировать моды на языке (Нажмите для переключения)",
		ignore_game_lang_item_fmt = "[%s] Язык игры (%s)",
		ignore_target_lang_item_fmt = "[%s] Целевой язык (%s)",
		ignore_clear_all = "[-] Сбросить (Только целевой язык)",
		ignore_summary_target_only = "Только целевой",
		ignore_summary_none = "Нет",
		ignore_summary_game_fmt = "Игра (%s)",
	},
	["pl"] = {
		opt_scope_help = "'Tylko aktywne' lub 'Wszystkie' tłumaczy mody oprócz zignorowanych. 'Tylko wybrane mody' tłumaczy tylko wybrane w Ctrl+Shift+T.",
		opt_choice_scope_selected = "Tylko wybrane mody (Ctrl+Shift+T)",
		opt_ignore_lang_name = "Ignoruj mody już w języku",
		opt_ignore_lang_help = "Pomija mody już w języku gry lub wybranym języku. Ctrl+Shift+T pozwala ignorować wiele języków naraz.",
		opt_choice_ignore_auto = "Auto (Zapisany w panelu)",
		opt_choice_ignore_game = "Język gry",
		opt_choice_ignore_none = "Tylko język docelowy",

		status_all_skipped_fmt = "Brak modów do tłumaczenia (%d pominiętych przez filtry)",
		hud_all_skipped_title = "Mody pominięte przez filtry",
		hud_all_skipped_detail_fmt = "%d modów zignorowanych przez filtry. Naciśnij Ctrl+Shift+T, aby zmienić.",

		menu_8_mods_fmt = "8. [MODY] Wybierz mody i postęp (%s)",
		menu_9_ignore_langs_fmt = "9. [IGNORUJ JĘZYKI] Pomiń mody w języku: %s",
		menu_10_hud_fmt = "10. [HUD] Wskaźnik w rogu ekranu: %s",
		menu_11_desc_fmt = "11. [OPISY] Tłumacz opisy w menu MODS: %s",
		menu_12_retranslate = "12. [PRZETŁUMACZ PONOWNIE] Skanuj / Wyczyść pamięć języka",
		dlg_status_filters_fmt = "\nFiltr modów: %s\nIgnorowane języki: %s",

		dlg_mods_picker_title = "Wybierz mody do tłumaczenia (Kliknij, aby przełączyć)",
		mods_picker_mode_fmt = "[TRYB] Zakres: %s (Kliknij, aby zmienić)",
		mods_picker_enable_all = "[+] Włącz wszystkie mody z listy",
		mods_picker_pick_manual = "[-] Odznacz wszystkie (Wybór ręczny)",
		mods_picker_show_inactive_fmt = "[LISTA] Pokaż nieaktywne mody: %s",
		mods_picker_view_report = "[i] Zobacz szczegółowy raport postępu",
		mods_picker_back = "0. Wróć (Zastosuj zmiany)",
		dlg_mods_scope_title = "Wybierz tryb wyboru modów",
		dlg_force_mod_title = "Wymusić tłumaczenie moda?",
		dlg_force_mod_confirm_fmt = "Mod '%s' jest pomijany przez filtr języka (%s).\n\nCzy mimo to wymusić jego tłumaczenie?",

		mod_status_user_ignored = "Ignorowany przez gracza",
		mod_status_not_selected = "Nie wybrany",
		mod_status_target_lang_fmt = "Już w języku docelowym (%s)",
		mod_status_game_lang_fmt = "Pominięty: Język gry (%s)",
		mod_status_ignored_lang_fmt = "Ignorowany język (%s)",
		mod_status_official_tag = "oficjalny",
		mod_status_forced_fmt = "Wymuszony: %s",

		mods_summary_active = "Aktywne mody",
		mods_summary_active_ignored_fmt = "Aktywne (%d zignor.)",
		mods_summary_all = "Wszystkie",
		mods_summary_all_ignored_fmt = "Wszystkie (%d zignor.)",
		mods_summary_selected_fmt = "Ręcznie: %d wybr.",

		dlg_ignore_langs_title = "Ignoruj mody w języku (Kliknij, aby przełączyć)",
		ignore_game_lang_item_fmt = "[%s] Język gry (%s)",
		ignore_target_lang_item_fmt = "[%s] Język docelowy (%s)",
		ignore_clear_all = "[-] Przywróć tylko język docelowy",
		ignore_summary_target_only = "Tylko docelowy",
		ignore_summary_none = "Brak",
		ignore_summary_game_fmt = "Gra (%s)",
	},
	["id"] = {
		opt_scope_help = "'Hanya Mod Aktif' atau 'Semua' menerjemahkan mod kecuali yang diabaikan. 'Hanya Mod Terpilih' hanya menerjemahkan pilihan di Ctrl+Shift+T.",
		opt_choice_scope_selected = "Hanya Mod Terpilih (Ctrl+Shift+T)",
		opt_ignore_lang_name = "Abaikan Mod dalam Bahasa",
		opt_ignore_lang_help = "Lewati mod yang sudah dalam bahasa game atau bahasa pilihan. Tekan Ctrl+Shift+T untuk mengabaikan beberapa bahasa sekaligus.",
		opt_choice_ignore_auto = "Otomatis (Tersimpan di Panel)",
		opt_choice_ignore_game = "Bahasa Game",
		opt_choice_ignore_none = "Hanya Bahasa Tujuan",

		status_all_skipped_fmt = "Tidak ada mod untuk diterjemahkan (%d dilewati filter)",
		hud_all_skipped_title = "Semua Mod Dilewati Filter",
		hud_all_skipped_detail_fmt = "%d mod diabaikan oleh filter mod/bahasa Anda. Tekan Ctrl+Shift+T untuk mengatur.",

		menu_8_mods_fmt = "8. [MOD] Pilih Mod & Progres (%s)",
		menu_9_ignore_langs_fmt = "9. [ABAIKAN BAHASA] Lewati Mod Berbahasa: %s",
		menu_10_hud_fmt = "10. [HUD] Indikator Sudut Layar: %s",
		menu_11_desc_fmt = "11. [DESKRIPSI] Terjemahkan Deskripsi di Menu MODS: %s",
		menu_12_retranslate = "12. [TERJEMAH ULANG] Pindai Ulang / Hapus Cache Bahasa",
		dlg_status_filters_fmt = "\nFilter Mod: %s\nBahasa Diabaikan: %s",

		dlg_mods_picker_title = "Pilih Mod untuk Diterjemahkan (Klik untuk ubah)",
		mods_picker_mode_fmt = "[MODE] Cakupan: %s (Klik untuk ganti)",
		mods_picker_enable_all = "[+] Aktifkan Semua Mod di Daftar",
		mods_picker_pick_manual = "[-] Hapus Semua Centang (Pilih Manual)",
		mods_picker_show_inactive_fmt = "[DAFTAR] Tampilkan Mod Nonaktif Terpasang: %s",
		mods_picker_view_report = "[i] Lihat Laporan Progres Lengkap",
		mods_picker_back = "0. Kembali (Terapkan perubahan)",
		dlg_mods_scope_title = "Pilih Mode Seleksi Mod",
		dlg_force_mod_title = "Paksa Terjemahkan Mod?",
		dlg_force_mod_confirm_fmt = "Mod '%s' dilewati oleh aturan bahasa (%s).\n\nTetap paksa terjemahkan mod ini?",

		mod_status_user_ignored = "Diabaikan pengguna",
		mod_status_not_selected = "Tidak dipilih",
		mod_status_target_lang_fmt = "Sudah dalam bahasa tujuan (%s)",
		mod_status_game_lang_fmt = "Diabaikan: Bahasa game (%s)",
		mod_status_ignored_lang_fmt = "Bahasa diabaikan (%s)",
		mod_status_official_tag = "resmi",
		mod_status_forced_fmt = "Dipaksa: %s",

		mods_summary_active = "Mod Aktif",
		mods_summary_active_ignored_fmt = "Aktif (%d diabaikan)",
		mods_summary_all = "Semua Terpasang",
		mods_summary_all_ignored_fmt = "Semua (%d diabaikan)",
		mods_summary_selected_fmt = "Manual: %d dipilih",

		dlg_ignore_langs_title = "Abaikan Mod dalam Bahasa (Klik untuk ubah)",
		ignore_game_lang_item_fmt = "[%s] Bahasa Game (%s)",
		ignore_target_lang_item_fmt = "[%s] Bahasa Tujuan (%s)",
		ignore_clear_all = "[-] Reset ke Bahasa Tujuan Saja",
		ignore_summary_target_only = "Hanya Tujuan",
		ignore_summary_none = "Tidak ada",
		ignore_summary_game_fmt = "Game (%s)",
	},
	["zh-CN"] = {
		opt_scope_help = "“仅已启用模组”或“所有已安装模组”将翻译未被忽略的模组；“仅手动选择的模组”仅翻译在 Ctrl+Shift+T 中勾选的模组。",
		opt_choice_scope_selected = "仅手动选择的模组 (Ctrl+Shift+T)",
		opt_ignore_lang_name = "忽略已有语言的模组",
		opt_ignore_lang_help = "跳过已是游戏语言或指定语言的模组。按 Ctrl+Shift+T 可同时忽略多种语言。",
		opt_choice_ignore_auto = "自动（使用面板设置）",
		opt_choice_ignore_game = "游戏语言",
		opt_choice_ignore_none = "仅目标语言",

		status_all_skipped_fmt = "无待翻译模组（%d 个被筛选器跳过）",
		hud_all_skipped_title = "所有模组均被筛选跳过",
		hud_all_skipped_detail_fmt = "已按模组/语言筛选跳过 %d 个模组。按 Ctrl+Shift+T 调整。",

		menu_8_mods_fmt = "8. [选择模组] 选择要翻译的模组与进度（%s）",
		menu_9_ignore_langs_fmt = "9. [忽略语言] 跳过指定语言的模组：%s",
		menu_10_hud_fmt = "10. [HUD 提示] 右上角进度指示器：%s",
		menu_11_desc_fmt = "11. [模组描述] 翻译 MODS 菜单中的模组描述：%s",
		menu_12_retranslate = "12. [重新翻译] 重新扫描 / 清空当前语言缓存",
		dlg_status_filters_fmt = "\n模组筛选：%s\n忽略语言：%s",

		dlg_mods_picker_title = "选择要翻译的模组（点击切换）",
		mods_picker_mode_fmt = "[模式] 范围：%s（点击切换）",
		mods_picker_enable_all = "[+] 启用列表中的全部模组",
		mods_picker_pick_manual = "[-] 取消全选（手动勾选）",
		mods_picker_show_inactive_fmt = "[列表] 显示未启用的已安装模组：%s",
		mods_picker_view_report = "[i] 查看详细翻译进度报告",
		mods_picker_back = "0. 返回（应用更改）",
		dlg_mods_scope_title = "选择模组翻译模式",
		dlg_force_mod_title = "强制翻译已忽略的模组？",
		dlg_force_mod_confirm_fmt = "模组“%s”已被语言规则跳过（%s）。\n\n是否仍要强制翻译该模组？",

		mod_status_user_ignored = "用户已忽略",
		mod_status_not_selected = "未勾选",
		mod_status_target_lang_fmt = "已为目标语言 (%s)",
		mod_status_game_lang_fmt = "已忽略：游戏语言 (%s)",
		mod_status_ignored_lang_fmt = "已忽略语言 (%s)",
		mod_status_official_tag = "官方",
		mod_status_forced_fmt = "强制：%s",

		mods_summary_active = "已启用模组",
		mods_summary_active_ignored_fmt = "已启用（忽略 %d 个）",
		mods_summary_all = "全部已安装",
		mods_summary_all_ignored_fmt = "全部（忽略 %d 个）",
		mods_summary_selected_fmt = "手动：已选 %d 个",

		dlg_ignore_langs_title = "忽略已有语言的模组（点击切换）",
		ignore_game_lang_item_fmt = "[%s] 游戏语言 (%s)",
		ignore_target_lang_item_fmt = "[%s] 目标语言 (%s)",
		ignore_clear_all = "[-] 重置为仅跳过目标语言",
		ignore_summary_target_only = "仅目标语言",
		ignore_summary_none = "无",
		ignore_summary_game_fmt = "游戏 (%s)",
	},
	["zh-TW"] = {
		opt_scope_help = "「僅已啟用模組」或「所有已安裝模組」會翻譯未被忽略的模組；「僅手動選擇的模組」僅翻譯在 Ctrl+Shift+T 中勾選的模組。",
		opt_choice_scope_selected = "僅手動選擇的模組 (Ctrl+Shift+T)",
		opt_ignore_lang_name = "忽略已有語言的模組",
		opt_ignore_lang_help = "略過已是遊戲語言或指定語言的模組。按 Ctrl+Shift+T 可同時忽略多種語言。",
		opt_choice_ignore_auto = "自動（使用面板設定）",
		opt_choice_ignore_game = "遊戲語言",
		opt_choice_ignore_none = "僅目標語言",

		status_all_skipped_fmt = "無待翻譯模組（%d 個已由篩選器略過）",
		hud_all_skipped_title = "所有模組皆被篩選略過",
		hud_all_skipped_detail_fmt = "已依模組/語言篩選略過 %d 個模組。按 Ctrl+Shift+T 調整。",

		menu_8_mods_fmt = "8. [選擇模組] 選擇要翻譯的模組與進度（%s）",
		menu_9_ignore_langs_fmt = "9. [忽略語言] 略過指定語言的模組：%s",
		menu_10_hud_fmt = "10. [HUD 提示] 右上角進度指示器：%s",
		menu_11_desc_fmt = "11. [模組描述] 翻譯 MODS 選單中的模組描述：%s",
		menu_12_retranslate = "12. [重新翻譯] 重新掃描 / 清除目前語言快取",
		dlg_status_filters_fmt = "\n模組篩選：%s\n忽略語言：%s",

		dlg_mods_picker_title = "選擇要翻譯的模組（點擊切換）",
		mods_picker_mode_fmt = "[模式] 範圍：%s（點擊切換）",
		mods_picker_enable_all = "[+] 啟用清單中的全部模組",
		mods_picker_pick_manual = "[-] 取消全選（手動勾選）",
		mods_picker_show_inactive_fmt = "[清單] 顯示未啟用的已安裝模組：%s",
		mods_picker_view_report = "[i] 查看詳細翻譯進度報告",
		mods_picker_back = "0. 返回（套用變更）",
		dlg_mods_scope_title = "選擇模組翻譯模式",
		dlg_force_mod_title = "強制翻譯已忽略的模組？",
		dlg_force_mod_confirm_fmt = "模組「%s」已被語言規則略過（%s）。\n\n是否仍要強制翻譯此模組？",

		mod_status_user_ignored = "使用者已忽略",
		mod_status_not_selected = "未勾選",
		mod_status_target_lang_fmt = "已為目標語言 (%s)",
		mod_status_game_lang_fmt = "已忽略：遊戲語言 (%s)",
		mod_status_ignored_lang_fmt = "已忽略語言 (%s)",
		mod_status_official_tag = "官方",
		mod_status_forced_fmt = "強制：%s",

		mods_summary_active = "已啟用模組",
		mods_summary_active_ignored_fmt = "已啟用（忽略 %d 個）",
		mods_summary_all = "全部已安裝",
		mods_summary_all_ignored_fmt = "全部（忽略 %d 個）",
		mods_summary_selected_fmt = "手動：已選 %d 個",

		dlg_ignore_langs_title = "忽略已有語言的模組（點擊切換）",
		ignore_game_lang_item_fmt = "[%s] 遊戲語言 (%s)",
		ignore_target_lang_item_fmt = "[%s] 目標語言 (%s)",
		ignore_clear_all = "[-] 重設為僅略過目標語言",
		ignore_summary_target_only = "僅目標語言",
		ignore_summary_none = "無",
		ignore_summary_game_fmt = "遊戲 (%s)",
	},
}

for langCode, extraPack in pairs(FILTER_UI_STRINGS) do
	local dstPack = UI_STRINGS[langCode]
	if type(dstPack) == "table" then
		for k, v in pairs(extraPack) do
			dstPack[k] = v
		end
	end
end

local GLOSSARY_UI_STRINGS = {
	["en"] = {
		mod_desc = "Translates your Jagged Alliance 3 mods automatically while you play — right inside the game, using AI (Google Gemini, OpenAI, OpenRouter, Groq, DeepSeek, Ollama, or LM Studio), with no extra programs needed.\n\n• Pick which mods to translate, or automatically skip mods that are already in your language.\n• Shared Terms Between Mods (on by default): reuses terms manually translated in other mods so names and expressions stay consistent across the whole game.\n• Automatically saves everything on your PC and loads it instantly next time without touching your save files.\n• Works great with a free Google Gemini key or local AI on your PC, and paces itself automatically so free keys don't hit limits.\n• Quick menu anytime: press Ctrl + Shift + T (or click 'AI TRANSLATOR' in the Mod Manager or Pause Menu).",
		mod_changes = "Added an option (enabled by default) to reuse manually translated terms from other mods so names and expressions stay consistent across the whole game, plus mod/language filters and friendlier mod menus.",
		opt_glossary_name = "Use Manual Terms from Other Mods (Glossary)",
		opt_glossary_help = "Reads terms already manually translated in other mods and reuses them in new AI translations to keep terminology consistent across the entire game.",
		menu_10_glossary_fmt = "10. [GLOSSARY] Reuse Manual Mod Terms: %s",
		menu_11_hud_fmt = "11. [HUD] Corner Progress Banner: %s",
		menu_12_desc_fmt = "12. [MOD DESCRIPTIONS] Translate Descriptions in MODS Menu: %s",
		menu_13_retranslate = "13. [RE-TRANSLATE] Rescan / Clear Language Cache",
		glossary_state_on_count_fmt = "Enabled (%d terms)",
		dlg_status_glossary_on_fmt = "\nManual Terms Glossary: Enabled (%d terms from %d mods)",
		dlg_status_glossary_off = "\nManual Terms Glossary: Disabled",
		menu_2_status_ver_fmt = "2. [STATUS] v%s | %s | Cache: %d texts",
		dlg_status_version_fmt = "Mod Version: v%s\n",
	},
	["pt"] = {
		mod_desc = "Traduz os mods do seu Jagged Alliance 3 automaticamente enquanto você joga — direto dentro do jogo, usando IA (Google Gemini, OpenAI, OpenRouter, Groq, DeepSeek, Ollama ou LM Studio), sem precisar baixar nem abrir programas por fora.\n\n• Escolha exatamente quais mods traduzir ou pule automaticamente mods que já estejam no seu idioma.\n• Termos Compartilhados Entre Mods (ativado por padrão): reaproveita termos traduzidos manualmente em outros mods para manter nomes e expressões coerentes no jogo todo.\n• Salva tudo no seu PC e carrega na hora da próxima vez, sem alterar seus saves nem os arquivos dos outros mods.\n• Funciona muito bem com chave gratuita do Google Gemini ou IA local no seu PC, ajustando o ritmo sozinho para não bater no limite.\n• Menu rápido a qualquer hora: aperte Ctrl + Shift + T (ou clique em 'TRADUTOR IA' no Gerenciador de Mods ou no Menu de Pausa).",
		mod_changes = "Adicionada opção (ativada por padrão) para reaproveitar termos traduzidos manualmente em outros mods e manter a coerência no jogo todo, além de filtros de mods/idiomas e menus mais claros.",
		opt_glossary_name = "Usar Termos Manuais de Outros Mods (Glossário)",
		opt_glossary_help = "Lê termos já traduzidos manualmente em outros mods e os reutiliza nas novas traduções por IA para manter a coerência terminológica em todo o jogo.",
		menu_10_glossary_fmt = "10. [GLOSSÁRIO] Reusar Termos Manuais de Outros Mods: %s",
		menu_11_hud_fmt = "11. [HUD] Indicador no Canto da Tela: %s",
		menu_12_desc_fmt = "12. [DESCRIÇÕES] Traduzir Descrições no Menu MODS: %s",
		menu_13_retranslate = "13. [RE-TRADUZIR] Re-verificar / Limpar Cache do Idioma",
		glossary_state_on_count_fmt = "Ativado (%d termos)",
		dlg_status_glossary_on_fmt = "\nGlossário de Termos Manuais: Ativado (%d termos de %d mods)",
		dlg_status_glossary_off = "\nGlossário de Termos Manuais: Desativado",
		menu_2_status_ver_fmt = "2. [STATUS] v%s | %s | Cache: %d textos",
		dlg_status_version_fmt = "Versão do Mod: v%s\n",
	},
	["es"] = {
		mod_desc = "Traduce tus mods de Jagged Alliance 3 automáticamente mientras juegas — directamente dentro del juego, usando IA (Google Gemini, OpenAI, OpenRouter, Groq, DeepSeek, Ollama o LM Studio), sin descargar ni abrir programas externos.\n\n• Elige qué mods traducir u omite automáticamente los que ya estén en tu idioma.\n• Términos Compartidos Entre Mods (activado por defecto): reutiliza términos ya traducidos a mano en otros mods para mantener nombres y expresiones coherentes en todo el juego.\n• Guarda todo en tu PC y lo carga al instante la próxima vez, sin tocar tus partidas guardadas ni los archivos originales.\n• Funciona genial con una clave gratuita de Google Gemini o IA local en tu PC, ajustando el ritmo solo para no superar los límites.\n• Menú rápido en cualquier momento: pulsa Ctrl + Shift + T (o haz clic en 'TRADUCTOR IA' en el Gestor de Mods o Menú de Pausa).",
		mod_changes = "Se añadió una opción (activada por defecto) para reutilizar términos ya traducidos a mano en otros mods y mantener la coherencia en todo el juego, además de filtros de mods/idiomas y menús más claros.",
		opt_glossary_name = "Usar Términos Manuales de Otros Mods (Glosario)",
		opt_glossary_help = "Lee términos ya traducidos manualmente en otros mods y los reutiliza en nuevas traducciones con IA para mantener coherencia en todo el juego.",
		menu_10_glossary_fmt = "10. [GLOSARIO] Reusar Términos Manuales de Mods: %s",
		menu_11_hud_fmt = "11. [HUD] Indicador en Pantalla: %s",
		menu_12_desc_fmt = "12. [DESCRIPCIONES] Traducir Descripciones en Menú MODS: %s",
		menu_13_retranslate = "13. [RE-TRADUCIR] Re-escanear / Limpiar Caché del Idioma",
		glossary_state_on_count_fmt = "Activado (%d términos)",
		dlg_status_glossary_on_fmt = "\nGlosario de Términos Manuales: Activado (%d términos de %d mods)",
		dlg_status_glossary_off = "\nGlosario de Términos Manuales: Desactivado",
		menu_2_status_ver_fmt = "2. [ESTADO] v%s | %s | Caché: %d textos",
		dlg_status_version_fmt = "Versión del Mod: v%s\n",
	},
	["fr"] = {
		mod_desc = "Traduit automatiquement vos mods Jagged Alliance 3 pendant que vous jouez — directement dans le jeu via l'IA (Google Gemini, OpenAI, OpenRouter, Groq, DeepSeek, Ollama ou LM Studio), sans aucun programme externe à installer.\n\n• Choisissez exactement quels mods traduire ou ignorez automatiquement ceux qui sont déjà dans votre langue.\n• Termes Partagés Entre Mods (activé par défaut) : réutilise les termes déjà traduits à la main dans d'autres mods pour garder des noms et expressions cohérents partout.\n• Sauvegarde tout sur votre PC et le recharge instantanément au prochain lancement, sans jamais toucher à vos sauvegardes.\n• Fonctionne très bien avec une clé gratuite Google Gemini ou une IA locale sur votre PC, en adaptant automatiquement son rythme pour éviter les limites.\n• Menu rapide à tout moment : appuyez sur Ctrl + Shift + T (ou cliquez sur 'TRADUCTEUR IA' dans le Gestionnaire de Mods ou le Menu Pause).",
		mod_changes = "Ajout d'une option (activée par défaut) pour réutiliser les termes traduits à la main dans d'autres mods et garder une terminologie cohérente partout dans le jeu, ainsi que des filtres de mods/langues et des menus plus clairs.",
		opt_glossary_name = "Utiliser les Termes Manuels d'Autres Mods (Glossaire)",
		opt_glossary_help = "Lit les termes déjà traduits manuellement dans d'autres mods et les réutilise dans les nouvelles traductions IA pour garder une terminologie cohérente.",
		menu_10_glossary_fmt = "10. [GLOSSAIRE] Réutiliser les Termes Manuels : %s",
		menu_11_hud_fmt = "11. [HUD] Indicateur à l'Écran : %s",
		menu_12_desc_fmt = "12. [DESCRIPTIONS] Traduire les Descriptions dans MODS : %s",
		menu_13_retranslate = "13. [RE-TRADUIRE] Réanalyser / Vider le Cache de la Langue",
		glossary_state_on_count_fmt = "Activé (%d termes)",
		dlg_status_glossary_on_fmt = "\nGlossaire de Termes Manuels : Activé (%d termes de %d mods)",
		dlg_status_glossary_off = "\nGlossaire de Termes Manuels : Désactivé",
		menu_2_status_ver_fmt = "2. [STATUT] v%s | %s | Cache : %d textes",
		dlg_status_version_fmt = "Version du Mod : v%s\n",
	},
	["de"] = {
		mod_desc = "Übersetzt deine Mods für Jagged Alliance 3 automatisch während du spielst — direkt im Spiel per KI (Google Gemini, OpenAI, OpenRouter, Groq, DeepSeek, Ollama oder LM Studio), ganz ohne zusätzliche Programme.\n\n• Wähle gezielt aus, welche Mods übersetzt werden sollen, oder überspringe Mods, die bereits in deiner Sprache sind.\n• Gemeinsame Begriffe zwischen Mods (standardmäßig aktiv): Übernimmt manuell übersetzte Begriffe aus anderen Mods, damit Namen und Ausdrücke im ganzen Spiel zusammenpassen.\n• Speichert alles auf deinem PC und lädt es beim nächsten Start sofort wieder, ohne deine Spielstände anzufassen.\n• Funktioniert super mit einem kostenlosen Google-Gemini-Schlüssel oder lokaler KI auf deinem PC und passt das Tempo automatisch an.\n• Schnellmenü jederzeit: Drücke Ctrl + Shift + T (oder klicke im Mod-Manager bzw. Pausenmenü auf 'KI-ÜBERSETZER').",
		mod_changes = "Option (standardmäßig aktiv) hinzugefügt, um manuell übersetzte Begriffe aus anderen Mods wiederzuverwenden, damit Namen und Ausdrücke im ganzen Spiel einheitlich bleiben — plus Mod-/Sprachfilter und verständlichere Menüs.",
		opt_glossary_name = "Manuelle Begriffe anderer Mods nutzen (Glossar)",
		opt_glossary_help = "Liest bereits manuell übersetzte Begriffe aus anderen Mods aus und nutzt sie für neue KI-Übersetzungen zur einheitlichen Terminologie im ganzen Spiel.",
		menu_10_glossary_fmt = "10. [GLOSSAR] Manuelle Mod-Begriffe nutzen: %s",
		menu_11_hud_fmt = "11. [HUD] Fortschrittsanzeige oben rechts: %s",
		menu_12_desc_fmt = "12. [BESCHREIBUNGEN] Mod-Beschreibungen im MODS-Menü: %s",
		menu_13_retranslate = "13. [NEU ÜBERSETZEN] Neu scannen / Sprach-Cache leeren",
		glossary_state_on_count_fmt = "Aktiviert (%d Begriffe)",
		dlg_status_glossary_on_fmt = "\nManuelles Glossar: Aktiviert (%d Begriffe aus %d Mods)",
		dlg_status_glossary_off = "\nManuelles Glossar: Deaktiviert",
		menu_2_status_ver_fmt = "2. [STATUS] v%s | %s | Cache: %d Texte",
		dlg_status_version_fmt = "Mod-Version: v%s\n",
	},
	["ru"] = {
		mod_desc = "Автоматически переводит ваши моды для Jagged Alliance 3 прямо во время игры с помощью ИИ (Google Gemini, OpenAI, OpenRouter, Groq, DeepSeek, Ollama или LM Studio) — ничего скачивать и запускать отдельно не нужно.\n\n• Выбирайте нужные моды или автоматически пропускайте те, что уже на вашем языке.\n• Общие термины между модами (включено по умолчанию): использует термины, переведённые вручную в других модах, чтобы названия и выражения звучали одинаково во всей игре.\n• Сохраняет переводы на вашем ПК и мгновенно загружает их при следующем запуске, не трогая ваши сохранения.\n• Отлично работает с бесплатным ключом Google Gemini или локальным ИИ на вашем ПК, сам подбирая скорость под лимиты.\n• Быстрое меню в любой момент: нажмите Ctrl + Shift + T (или кнопку «ИИ-ПЕРЕВОДЧИК» в менеджере модов или меню паузы).",
		mod_changes = "Добавлена опция (включена по умолчанию) для использования переведённых вручную терминов из других модов, чтобы названия во всей игре были едиными, а также фильтры модов и языков и более понятные меню.",
		opt_glossary_name = "Использовать ручные термины из других модов (Глоссарий)",
		opt_glossary_help = "Считывает термины, уже переведённые вручную в других модах, и использует их в новых переводах ИИ для единой терминологии во всей игре.",
		menu_10_glossary_fmt = "10. [ГЛОССАРИЙ] Ручные термины других модов: %s",
		menu_11_hud_fmt = "11. [HUD] Индикатор в углу экрана: %s",
		menu_12_desc_fmt = "12. [ОПИСАНИЯ] Переводить описания в меню МОДЫ: %s",
		menu_13_retranslate = "13. [ПЕРЕПЕРЕВОД] Пересканировать / Очистить кэш языка",
		glossary_state_on_count_fmt = "Включён (%d терм.)",
		dlg_status_glossary_on_fmt = "\nГлоссарий ручных терминов: Включён (%d терминов из %d модов)",
		dlg_status_glossary_off = "\nГлоссарий ручных терминов: Выключен",
		menu_2_status_ver_fmt = "2. [СТАТУС] v%s | %s | Кэш: %d строк",
		dlg_status_version_fmt = "Версия мода: v%s\n",
	},
	["pl"] = {
		mod_desc = "Automatycznie tłumaczy Twoje mody do Jagged Alliance 3 w trakcie gry — bezpośrednio w grze za pomocą AI (Google Gemini, OpenAI, OpenRouter, Groq, DeepSeek, Ollama lub LM Studio), bez pobierania i uruchamiania dodatkowych programów.\n\n• Wybieraj dokładnie, które mody przetłumaczyć, albo automatycznie pomijaj mody już w Twoim języku.\n• Wspólne terminy między modami (włączone domyślnie): wykorzystuje terminy przetłumaczone ręcznie w innych modach, aby nazwy i pojęcia były spójne w całej grze.\n• Zapisuje wszystko na Twoim komputerze i błyskawicznie wczytuje przy kolejnym uruchomieniu, nie ruszając Twoich zapisów gry.\n• Świetnie działa z darmowym kluczem Google Gemini lub lokalnym AI na Twoim komputerze, samo dopasowując tempo do limitów.\n• Szybkie menu w każdej chwili: naciśnij Ctrl + Shift + T (lub kliknij 'TŁUMACZ AI' w Menedżerze Modów albo w Menu Pauzy).",
		mod_changes = "Dodano opcję (włączoną domyślnie) ponownego użycia ręcznie przetłumaczonych terminów z innych modów dla zachowania spójnych nazw w całej grze, a także filtry modów i języków oraz bardziej przyjazne menu.",
		opt_glossary_name = "Używaj ręcznych terminów z innych modów (Słownik)",
		opt_glossary_help = "Odczytuje terminy przetłumaczone ręcznie w innych modach i wykorzystuje je w nowych tłumaczeniach AI, aby zachować spójność w całej grze.",
		menu_10_glossary_fmt = "10. [SŁOWNIK] Używaj ręcznych terminów z modów: %s",
		menu_11_hud_fmt = "11. [HUD] Wskaźnik w rogu ekranu: %s",
		menu_12_desc_fmt = "12. [OPISY] Tłumacz opisy w menu MODS: %s",
		menu_13_retranslate = "13. [PRZETŁUMACZ PONOWNIE] Skanuj / Wyczyść pamięć języka",
		glossary_state_on_count_fmt = "Włączony (%d terminów)",
		dlg_status_glossary_on_fmt = "\nSłownik terminów ręcznych: Włączony (%d terminów z %d modów)",
		dlg_status_glossary_off = "\nSłownik terminów ręcznych: Wyłączony",
		menu_2_status_ver_fmt = "2. [STATUS] v%s | %s | Pamięć: %d tekstów",
		dlg_status_version_fmt = "Wersja moda: v%s\n",
	},
	["id"] = {
		mod_desc = "Menerjemahkan mod Jagged Alliance 3 Anda secara otomatis saat bermain — langsung di dalam game menggunakan AI (Google Gemini, OpenAI, OpenRouter, Groq, DeepSeek, Ollama, atau LM Studio), tanpa perlu mengunduh atau menjalankan program tambahan.\n\n• Pilih mod mana yang ingin diterjemahkan, atau lewati otomatis mod yang sudah memakai bahasa Anda.\n• Istilah Bersama Antar Mod (aktif secara default): memakai kembali istilah yang sudah diterjemahkan manual di mod lain agar nama dan sebutan tetap konsisten di seluruh game.\n• Menyimpan semua terjemahan di PC Anda dan langsung memulihkannya saat game dibuka lagi, tanpa menyentuh file save Anda.\n• Berjalan lancar dengan kunci gratis Google Gemini atau AI lokal di PC Anda, dan otomatis mengatur kecepatannya agar tidak melewati batas.\n• Menu cepat kapan saja: tekan Ctrl + Shift + T (atau klik 'PENERJEMAH AI' di Pengelola Mod atau Menu Jeda).",
		mod_changes = "Menambahkan opsi (aktif secara default) untuk memakai ulang istilah yang sudah diterjemahkan manual di mod lain agar istilah tetap konsisten di seluruh game, serta filter mod/bahasa dan menu opsi yang lebih ramah pengguna.",
		opt_glossary_name = "Gunakan Istilah Manual dari Mod Lain (Glosarium)",
		opt_glossary_help = "Membaca istilah yang sudah diterjemahkan manual di mod lain dan memakainya lagi di terjemahan AI baru agar istilah tetap konsisten di seluruh game.",
		menu_10_glossary_fmt = "10. [GLOSARIUM] Pakai Istilah Manual Mod Lain: %s",
		menu_11_hud_fmt = "11. [HUD] Indikator Sudut Layar: %s",
		menu_12_desc_fmt = "12. [DESKRIPSI] Terjemahkan Deskripsi di Menu MODS: %s",
		menu_13_retranslate = "13. [TERJEMAH ULANG] Pindai Ulang / Hapus Cache Bahasa",
		glossary_state_on_count_fmt = "Aktif (%d istilah)",
		dlg_status_glossary_on_fmt = "\nGlosarium Istilah Manual: Aktif (%d istilah dari %d mod)",
		dlg_status_glossary_off = "\nGlosarium Istilah Manual: Nonaktif",
		menu_2_status_ver_fmt = "2. [STATUS] v%s | %s | Cache: %d teks",
		dlg_status_version_fmt = "Versi Mod: v%s\n",
	},
	["zh-CN"] = {
		mod_desc = "在您游玩《铁血联盟3》的同时自动翻译已安装的模组——直接在游戏内通过 AI（Google Gemini、OpenAI、OpenRouter、Groq、DeepSeek、Ollama 或 LM Studio）完成，无需下载或运行任何额外程序。\n\n• 自由挑选要翻译的模组，或自动跳过已是您当前语言的模组。\n• 模组间共享用词（默认开启）：自动沿用其他模组中已手动翻译好的词条，让全游戏的名称与说法统一自然。\n• 翻译结果保存在您的电脑上，下次打开游戏瞬间生效，绝不修改您的游戏存档。\n• 免费版 Google Gemini 密钥或本地电脑 AI 均能流畅使用，并会自动调整翻译节奏以免超出限制。\n• 随时打开快捷菜单：按 Ctrl + Shift + T（或在模组管理器、暂停菜单点击“AI 模组翻译器”）。",
		mod_changes = "新增功能（默认开启）：自动沿用其他模组已手动翻译的词条，让全游戏名称与说法保持一致，同时支持按模组/语言筛选以及更友好的设置菜单。",
		opt_glossary_name = "沿用其他模组已手动翻译的术语（术语表）",
		opt_glossary_help = "读取其他模组中已手动翻译的术语，并在新的 AI 翻译中保持沿用，使全游戏术语保持一致。",
		menu_10_glossary_fmt = "10. [术语表] 沿用其他模组手动术语：%s",
		menu_11_hud_fmt = "11. [HUD 提示] 右上角进度指示器：%s",
		menu_12_desc_fmt = "12. [模组描述] 翻译 MODS 菜单中的模组描述：%s",
		menu_13_retranslate = "13. [重新翻译] 重新扫描 / 清空当前语言缓存",
		glossary_state_on_count_fmt = "已开启（%d 个术语）",
		dlg_status_glossary_on_fmt = "\n手动术语表：已开启（%d 个术语，来自 %d 个模组）",
		dlg_status_glossary_off = "\n手动术语表：已关闭",
		menu_2_status_ver_fmt = "2. [状态] v%s | %s | 已缓存：%d 条",
		dlg_status_version_fmt = "模组版本：v%s\n",
	},
	["zh-TW"] = {
		mod_desc = "在您遊玩《鐵血聯盟3》的同時自動翻譯已安裝的模組——直接在遊戲內透過 AI（Google Gemini、OpenAI、OpenRouter、Groq、DeepSeek、Ollama 或 LM Studio）完成，無需下載或執行任何額外程式。\n\n• 自由挑選要翻譯的模組，或自動略過已是您目前語言的模組。\n• 模組間共用詞彙（預設開啟）：自動沿用其他模組中已手動翻譯好的詞條，讓全遊戲的名稱與說法統一自然。\n• 翻譯結果儲存在您的電腦上，下次開啟遊戲瞬間生效，絕不修改您的遊戲存檔。\n• 免費版 Google Gemini 金鑰或本機電腦 AI 皆可流暢使用，並會自動調整翻譯節奏以免超過限制。\n• 隨時開啟快捷選單：按 Ctrl + Shift + T（或在模組管理員、暫停選單點擊「AI 模組翻譯器」）。",
		mod_changes = "新增功能（預設開啟）：自動沿用其他模組已手動翻譯的詞條，讓全遊戲名稱與說法保持一致，同時支援依模組／語言篩選與更親切的設定選單。",
		opt_glossary_name = "沿用其他模組已手動翻譯的術語（術語表）",
		opt_glossary_help = "讀取其他模組中已手動翻譯的術語，並在新的 AI 翻譯中持續沿用，使全遊戲術語保持一致。",
		menu_10_glossary_fmt = "10. [術語表] 沿用其他模組手動術語：%s",
		menu_11_hud_fmt = "11. [HUD 提示] 右上角進度指示器：%s",
		menu_12_desc_fmt = "12. [模組描述] 翻譯 MODS 選單中的模組描述：%s",
		menu_13_retranslate = "13. [重新翻譯] 重新掃描 / 清除目前語言快取",
		glossary_state_on_count_fmt = "已開啟（%d 個術語）",
		dlg_status_glossary_on_fmt = "\n手動術語表：已開啟（%d 個術語，來自 %d 個模組）",
		dlg_status_glossary_off = "\n手動術語表：已關閉",
		menu_2_status_ver_fmt = "2. [狀態] v%s | %s | 已快取：%d 筆",
		dlg_status_version_fmt = "模組版本：v%s\n",
	},
}

for langCode, extraPack in pairs(GLOSSARY_UI_STRINGS) do
	local dstPack = UI_STRINGS[langCode]
	if type(dstPack) == "table" then
		for k, v in pairs(extraPack) do
			dstPack[k] = v
		end
	end
end

-- Idiomas adicionais da comunidade mapeiam para o pacote mais próximo ou inglês
UI_STRINGS["uk"] = UI_STRINGS["ru"]

-- Retorna o código de idioma da interface atual do jogo ("pt", "en", "es", "fr", "de", "ru", "pl", "id", "zh-CN", "zh-TW")
function M.GetGameUiLang()
	local getLang = rawget(_ENV, "GetLanguage")
	local gameLang = getLang and getLang() or "English"
	return JA3_TO_UI_LANG[gameLang] or "en"
end

-- Traduz uma chave da interface do próprio Mod para o idioma atual do jogo
function M.Tr(key, ...)
	local lang = M.GetGameUiLang()
	local pack = UI_STRINGS[lang] or UI_STRINGS["en"]
	local template = pack[key] or UI_STRINGS["en"][key] or tostring(key)
	if select("#", ...) > 0 then
		local ok, res = pcall(string.format, template, ...)
		if ok then return res end
	end
	return template
end

-- Formata dinamicamente o resumo de cota no idioma atual do jogo
function M.FormatTierSummary(settings)
	local s = settings or (M.LoadSettings and M.LoadSettings()) or {}
	local tier = tostring(s.detectedTier or "unknown")
	local bSize = tonumber(s.batchSize) or 35
	local delayMs = tonumber(s.minDelayMs) or 1500

	if tier == "free" then
		return M.Tr("tier_free_fmt", bSize, delayMs / 1000.0)
	elseif tier == "paid" then
		return M.Tr("tier_paid_fmt", bSize, delayMs / 1000.0)
	elseif tier == "local" then
		return M.Tr("tier_local_fmt", bSize)
	elseif tier == "invalid" then
		return M.Tr("tier_invalid")
	elseif tier == "missing_key" then
		return M.Tr("tier_missing_key")
	end
	return M.Tr("tier_unknown")
end

-- Retorna o rótulo amigável de TargetLanguage / ScanScope / AiModelPreset no idioma atual do jogo
function M.FormatTargetLangSetting(val)
	if not val or val == "" or val == "auto" or val == "Auto (Idioma do Jogo)" or val == "Auto (Game Language)" then
		return M.Tr("opt_choice_auto_lang")
	end
	return tostring(val)
end

function M.IsAutoTargetLang(val)
	return (not val or val == "" or val == "auto"
		or val == "Auto (Idioma do Jogo)"
		or val == "Auto (Game Language)")
end

function M.IsAutoModelPreset(val)
	return (not val or val == "" or val == "auto"
		or val == "Auto (Salvo no Painel)"
		or val == "Auto (Saved in Panel)")
end

function M.IsAutoIgnoreLang(val)
	return (not val or val == "" or val == "auto"
		or val == "Auto (Salvo no Painel)"
		or val == "Auto (Saved in Panel)")
end

function M.IsAllModsScope(val)
	return (val == "all"
		or val == "Todos os Mods Instalados"
		or val == "All Installed Mods")
end

function M.IsSelectedModsScope(val)
	return (val == "selected"
		or val == "Apenas Mods Selecionados (Ctrl+Shift+T)"
		or val == "Selected Mods Only (Ctrl+Shift+T)")
end

function M.NormalizeScanScope(val)
	if M.IsAllModsScope(val) then return "all" end
	if M.IsSelectedModsScope(val) then return "selected" end
	return "active"
end

function M.FormatScopeSetting(val)
	local norm = M.NormalizeScanScope(val)
	if norm == "all" then
		return M.Tr("opt_choice_scope_all")
	elseif norm == "selected" then
		return M.Tr("opt_choice_scope_selected")
	end
	return M.Tr("opt_choice_scope_active")
end

-- Traduz o metadado (nome, tooltip, escolhas) de UMA opção do mod, sem alterar items.lua
function M.LocalizePropMeta(prop)
	local untranslated = rawget(_ENV, "Untranslated")
	if type(prop) ~= "table" or not untranslated then
		return prop
	end
	local keys = {
		AutoTranslate = { "opt_auto_name", "opt_auto_help" },
		TargetLanguage = { "opt_lang_name", "opt_lang_help" },
		AiProvider = { "opt_prov_name", "opt_prov_help" },
		AiModelPreset = { "opt_model_name", "opt_model_help" },
		ScanScope = { "opt_scope_name", "opt_scope_help" },
		IgnoreModLanguage = { "opt_ignore_lang_name", "opt_ignore_lang_help" },
		UseManualModTerms = { "opt_glossary_name", "opt_glossary_help" },
		TranslateModDescriptions = { "opt_desc_name", "opt_desc_help" },
		AutoTuneQuota = { "opt_quota_name", "opt_quota_help" },
		ShowHudBanner = { "opt_hud_name", "opt_hud_help" },
	}
	local k = keys[prop.id]
	if not k then
		return prop
	end
	prop.name = untranslated(M.Tr(k[1]))
	prop.help = untranslated(M.Tr(k[2]))
	if prop.id == "AutoTranslate" then
		local verStr = (M.GetVersionDisplay and M.GetVersionDisplay()) or tostring(M.Version or "")
		if verStr ~= "" then
			local verLine = M.Tr("dlg_status_version_fmt", verStr):gsub("\n$", "")
			prop.name = untranslated(M.Tr(k[1]) .. " [v" .. verStr .. "]")
			prop.help = untranslated(M.Tr(k[2]) .. "\n\n" .. verLine)
		end
	end
	if type(prop.items) == "table" then
		local choiceLabelOverrides = {
			active   = M.Tr("opt_choice_scope_active"),
			all      = M.Tr("opt_choice_scope_all"),
			selected = M.Tr("opt_choice_scope_selected"),
			game     = M.Tr("opt_choice_ignore_game"),
			none     = M.Tr("opt_choice_ignore_none"),
		}
		for _, choiceEntry in ipairs(prop.items) do
			if type(choiceEntry) == "table" then
				if choiceEntry.value == "auto" then
					if prop.id == "TargetLanguage" then
						choiceEntry.text = untranslated(M.Tr("opt_choice_auto_lang"))
					elseif prop.id == "AiModelPreset" then
						choiceEntry.text = untranslated(M.Tr("opt_choice_auto_model"))
					elseif prop.id == "IgnoreModLanguage" then
						choiceEntry.text = untranslated(M.Tr("opt_choice_ignore_auto"))
					end
				elseif choiceLabelOverrides[choiceEntry.value] then
					choiceEntry.text = untranslated(choiceLabelOverrides[choiceEntry.value])
				end
			end
		end
	end
	return prop
end

-- Aplica rótulos traduzidos em uma instância de ModOptionsObject (propriedades já geradas)
function M.LocalizeOptionsObject(optObj)
	if type(optObj) ~= "table" then
		return
	end
	local props = rawget(optObj, "properties")
	if type(props) == "table" then
		for _, prop in ipairs(props) do
			M.LocalizePropMeta(prop)
		end
	end
end

local function extract_t_string(val)
	if type(val) == "string" then
		return val
	end
	if type(val) == "table" then
		local t1 = rawget(val, 1)
		local t2 = rawget(val, 2)
		if type(t1) == "number" and type(t2) == "string" then
			return t2
		elseif type(t1) == "string" then
			return t1
		end
	end
	return nil
end

-- Hook de classe: o menu Opções -> Mods chama option:GetOptionMeta() de cada ModItemOption do jogo.
-- Envolvemos esse método (e os das subclasses) para traduzir tanto as opções do próprio JA3TradutorIA
-- quanto as opções de QUALQUER outro mod instalado/ativo usando nosso banco de traduções.
-- Inativo durante Mod Editor / upload para nunca interferir no salvamento de mods.
function M.InstallOptionsHook()
	local classes = rawget(_ENV, "g_Classes")
	if type(classes) ~= "table" then
		return
	end
	local myId = rawget(_ENV, "CurrentModId") or "JA3TradutorIA"
	local untranslated = rawget(_ENV, "Untranslated") or function(str) return str end

	for _, cls in pairs(classes) do
		if type(cls) == "table" and rawget(cls, "GetOptionMeta") and not rawget(cls, "_ja3TradutorHooked") then
			local orig = rawget(cls, "GetOptionMeta")
			if type(orig) == "function" then
				rawset(cls, "_ja3TradutorHooked", true)
				cls.GetOptionMeta = function(self, ...)
					local meta = orig(self, ...)
					if type(meta) ~= "table" then
						return meta
					end

					-- Proteção estrita do Mod Editor / Ged para uploads seguros
					local toolsFn = rawget(_ENV, "AreModdingToolsActive")
					local plat = rawget(_ENV, "Platform")
					if (toolsFn and toolsFn()) or (type(plat) == "table" and plat.ged) then
						return meta
					end

					local mod = (type(self) == "table" and self.mod) or nil
					local modId = (mod and mod.id) or meta.modId
					local optName = (type(self) == "table" and self.name) or meta.id

					-- 1. Se for o próprio mod JA3TradutorIA, usa a tabela nativa multilíngue de UI (10 idiomas)
					if modId == myId or modId == "JA3TradutorIA" then
						pcall(M.LocalizePropMeta, meta)
						return meta
					end

					-- Respeita seleção manual de mods e idiomas ignorados pelo usuário
					if modId and M.IsModAllowedForTranslation and not M.IsModAllowedForTranslation(modId) then
						return meta
					end

					-- 2. Para todos os outros mods permitidos, consulta ActiveIdMap e ActiveTextCache
					local idMap = M.ActiveIdMap
					local textCache = M.ActiveTextCache

					-- Tradução do DisplayName (meta.name)
					local rawDisp = type(self) == "table" and (extract_t_string(rawget(self, "__ja3tr_orig_DisplayName")) or extract_t_string(rawget(self, "DisplayName")))
					if not rawDisp or rawDisp == "" then
						rawDisp = extract_t_string(meta.name)
					end
					if not rawDisp or rawDisp == "" then
						rawDisp = optName
					end

					local dispTrans = nil
					if modId and optName and idMap then
						dispTrans = idMap["opt|" .. modId .. "|" .. optName .. "|DisplayName"]
					end
					if not dispTrans and textCache and type(rawDisp) == "string" and rawDisp ~= "" then
						dispTrans = textCache[rawDisp]
					end
					if type(dispTrans) == "string" and dispTrans ~= "" then
						meta.name = untranslated(dispTrans)
					end

					-- Tradução do Help / Tooltip (meta.help)
					local rawHelp = type(self) == "table" and (extract_t_string(rawget(self, "__ja3tr_orig_Help")) or extract_t_string(rawget(self, "Help")))
					if not rawHelp or rawHelp == "" then
						rawHelp = extract_t_string(meta.help)
					end
					local helpTrans = nil
					if modId and optName and idMap then
						helpTrans = idMap["opt|" .. modId .. "|" .. optName .. "|Help"]
					end
					if not helpTrans and textCache and type(rawHelp) == "string" and rawHelp ~= "" then
						helpTrans = textCache[rawHelp]
					end
					if type(helpTrans) == "string" and helpTrans ~= "" then
						meta.help = untranslated(helpTrans)
					end

					-- Tradução dos itens em listas de escolha (ModItemOptionChoice)
					local function localize_choice_list(items)
						if type(items) ~= "table" then return items end
						for i, choiceItem in ipairs(items) do
							if type(choiceItem) == "table" then
								local cVal = tostring(choiceItem.value or "")
								local cText = extract_t_string(choiceItem.text)
								local cTrans = nil
								if modId and optName and idMap then
									if cVal ~= "" then
										cTrans = idMap["opt|" .. modId .. "|" .. optName .. "|Choice|" .. cVal]
									end
									if not cTrans and cText and cText ~= "" then
										cTrans = idMap["opt|" .. modId .. "|" .. optName .. "|Choice|" .. cText]
									end
								end
								if not cTrans and textCache then
									if cText and cText ~= "" then
										cTrans = textCache[cText]
									end
									if not cTrans and cVal ~= "" then
										cTrans = textCache[cVal]
									end
								end
								if type(cTrans) == "string" and cTrans ~= "" then
									choiceItem.text = untranslated(cTrans)
								end
							elseif type(choiceItem) == "string" and choiceItem ~= "" then
								local cTrans = nil
								if modId and optName and idMap then
									cTrans = idMap["opt|" .. modId .. "|" .. optName .. "|Choice|" .. choiceItem]
								end
								if not cTrans and textCache then
									cTrans = textCache[choiceItem]
								end
								if type(cTrans) == "string" and cTrans ~= "" then
									items[i] = { value = choiceItem, text = untranslated(cTrans) }
								end
							end
						end
						return items
					end

					if type(meta.items) == "table" then
						localize_choice_list(meta.items)
					elseif type(meta.items) == "function" then
						local origItemsFn = meta.items
						meta.items = function(...)
							local res = origItemsFn(...)
							return localize_choice_list(res)
						end
					end

					return meta
				end
			end
		end
	end
end

pcall(M.InstallOptionsHook)

-- Sincroniza título/descrição do ModDef e todas as ModItemOptions do próprio Mod com o idioma atual do jogo,
-- preservando 100% intactos os metadados de publicação na Steam Workshop quando o Mod está descompactado no Mod Editor!
function M.ApplyModUiLocalization()
	local untranslated = rawget(_ENV, "Untranslated")
	local myDef = rawget(_ENV, "CurrentModDef")
	local myId = rawget(_ENV, "CurrentModId") or "JA3TradutorIA"
	if not myDef then
		local modsDict = rawget(_ENV, "Mods")
		myDef = type(modsDict) == "table" and modsDict[myId] or nil
	end

	local verStr = (M.GetVersionDisplay and M.GetVersionDisplay()) or tostring(M.Version or "")
	local titleWithVer = (verStr ~= "") and (M.Tr("mod_title") .. " (v" .. verStr .. ")") or M.Tr("mod_title")

	if type(myDef) == "table" then
		local isPacked = type(myDef.IsPacked) == "function" and myDef:IsPacked()

		-- Quando empacotado (.hpk vindo da Steam Workshop), localiza diretamente ModDef.
		-- Quando descompactado em AppData/Mods (modo autor / Mod Editor), mantém ModDef e items.lua
		-- limpos (IsDirty() == false) para que o Upload para a Steam Workshop nunca sobrescreva metadata.lua!
		if isPacked then
			myDef.title = titleWithVer
			myDef.description = M.Tr("mod_desc")
			myDef.last_changes = M.Tr("mod_changes")
		end

		-- Opções do mod: localizadas via hook de classe em ModOptionsObject (ver M.InstallOptionsHook)
		M.InstallOptionsHook()
		if type(myDef.options) == "table" then
			M.LocalizeOptionsObject(myDef.options)
		end
	end

	-- Atualiza entrada visual no Gerenciador de Mods do jogo caso esteja aberto
	local modsUi = rawget(_ENV, "g_ModsUIContextObj")
	if type(modsUi) == "table" and type(modsUi.mod_ui_entries) == "table" then
		local uiEntry = modsUi.mod_ui_entries[myId]
		if type(uiEntry) == "table" then
			uiEntry.DisplayName = titleWithVer
		end

		-- Atualiza ou restaura descrições dos mods no Gerenciador de Mods conforme filtros ativos
		local s = M.LoadSettings and M.LoadSettings() or {}
		local enableDesc = (s.translateModDescriptions ~= false)
		local parseHtml = rawget(_ENV, "ParseDescriptionAsHTML")
		local transMap = type(M.TranslatedModDescriptions) == "table" and M.TranslatedModDescriptions or {}

		for modId, entry in pairs(modsUi.mod_ui_entries) do
			if modId ~= myId and modId ~= "JA3TradutorIA" and type(entry) == "table" then
				local allowed = (not M.IsModAllowedForTranslation) or M.IsModAllowedForTranslation(modId, s)
				local transDesc = enableDesc and allowed and transMap[modId] or nil
				local targetDef = type(modsUi.mod_defs) == "table" and modsUi.mod_defs[modId] or nil

				if type(transDesc) == "string" and transDesc ~= "" then
					if rawget(entry, "__ja3tr_orig_LongDescription") == nil and entry.LongDescription ~= nil then
						rawset(entry, "__ja3tr_orig_LongDescription", entry.LongDescription)
					end
					if parseHtml then
						entry.LongDescription = parseHtml(transDesc)
					end
					if type(targetDef) == "table" then
						local isTargetPacked = type(targetDef.IsPacked) == "function" and targetDef:IsPacked()
						if isTargetPacked then
							if rawget(targetDef, "__ja3tr_orig_description") == nil and type(targetDef.description) == "string" then
								rawset(targetDef, "__ja3tr_orig_description", targetDef.description)
							end
							targetDef.description = transDesc
						end
					end
				else
					local origLong = rawget(entry, "__ja3tr_orig_LongDescription")
					if origLong ~= nil then
						entry.LongDescription = origLong
					end
					if type(targetDef) == "table" then
						local origDesc = rawget(targetDef, "__ja3tr_orig_description")
						if origDesc ~= nil then
							targetDef.description = origDesc
						end
					end
				end
			end
		end
	end

	-- Atualiza também o texto do botão "AI TRANSLATOR" / "TRADUTOR IA" injetado nos XTemplates
	local xTemplates = rawget(_ENV, "XTemplates")
	if type(xTemplates) == "table" and untranslated then
		local btnText = untranslated(M.Tr("menu_button"))
		for _, tplName in ipairs({ "ModManagerActions", "IGMainActions" }) do
			local tpl = xTemplates[tplName]
			local container = type(tpl) == "table" and tpl[1]
			if type(container) == "table" then
				for _, child in ipairs(container) do
					if type(child) == "table" and child.ActionId == "idJA3TradutorIA" then
						child.ActionName = btnText
					end
				end
			end
		end
	end

	-- Atualiza diálogos abertos caso o usuário tenha acabado de trocar o idioma nas Opções do Jogo
	local term = rawget(_ENV, "terminal")
	local desktop = term and term.desktop
	if type(desktop) == "table" and untranslated then
		local btnText = untranslated(M.Tr("menu_button"))
		for _, dlg in ipairs(desktop) do
			if type(dlg) == "table" and type(dlg.actions) == "table" then
				for _, act in ipairs(dlg.actions) do
					if type(act) == "table" and act.ActionId == "idJA3TradutorIA" then
						act.ActionName = btnText
					end
				end
			end
		end
	end
end
