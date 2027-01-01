local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
if not player then
	Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
	player = Players.LocalPlayer
end

local playerGui = player:WaitForChild("PlayerGui")
local camera = workspace.CurrentCamera

-- ADMs: coloque os UserId aqui. Vazio = todos podem usar
local ADMS = {}
if #ADMS > 0 and not table.find(ADMS, player.UserId) then
	return
end

local TITULO = "HUB 7W7"
local SUBTITULO = "by nicole"

local ID_FUNDO = 80485284926554
local ID_BOTAO = 76384388366641
local ID_CLIQUE = 18755588842
local IDS_MORTE = {98678801804644, 125687103894723}

local PALAVRAS_MONSTRO = {"zombie", "zumbi", "monstro", "monster", "infect"}

local VERDE = Color3.fromRGB(0, 255, 80)
local VERMELHO = Color3.fromRGB(255, 40, 40)
local AMARELO = Color3.fromRGB(255, 210, 0)

local L, A = 515, 427
local NOME_ESP = "EspHub7W7"
local NOME_GUN_STEP = "MeuMenuGunUltimo"

local function imagem(id)
	return "rbxthumb://type=Asset&id=" .. id .. "&w=420&h=420"
end

local function criarSom(id)
	local s = Instance.new("Sound")
	s.Name = "SomHub7W7"
	s.SoundId = "rbxassetid://" .. id
	s.Volume = 1
	s.Parent = SoundService
	return s
end

local somClique = criarSom(ID_CLIQUE)
local sonsMorte = {}
for _, id in ipairs(IDS_MORTE) do
	table.insert(sonsMorte, criarSom(id))
end

for _, nome in ipairs({"HubInterface", "HubEsp", "MeuMenu", "ListaNpcGui", "TestAdmGui"}) do
	local antiga = playerGui:FindFirstChild(nome)
	if antiga then antiga:Destroy() end
end
pcall(function() RunService:UnbindFromRenderStep(NOME_ESP) end)
pcall(function() RunService:UnbindFromRenderStep(NOME_GUN_STEP) end)

local function novo(classe, props, pai)
	local o = Instance.new(classe)
	for k, v in pairs(props) do
		o[k] = v
	end
	o.Parent = pai
	return o
end

local function canto(o, r)
	novo("UICorner", {CornerRadius = UDim.new(0, r)}, o)
end

local function borda(o, cor, esp)
	return novo("UIStroke", {
		Color = cor,
		Thickness = esp,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	}, o)
end

local function caixa(pai, x, y, w, h, cor, transp, raio)
	local f = novo("Frame", {
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(w, h),
		BackgroundColor3 = cor,
		BackgroundTransparency = transp,
		BorderSizePixel = 0
	}, pai)
	if raio then canto(f, raio) end
	return f
end

local function texto(pai, t, x, y, w, h, tam, cor, fonte)
	return novo("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(w, h),
		Text = t,
		TextSize = tam,
		TextColor3 = cor,
		Font = fonte,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd
	}, pai)
end

local branco = Color3.fromRGB(240, 240, 240)
local cinza = Color3.fromRGB(150, 150, 150)
local escuro = Color3.fromRGB(28, 28, 30)
local botaoCinza = Color3.fromRGB(90, 90, 94)
local botaoVerde = Color3.fromRGB(52, 199, 89)
local botaoAzul = Color3.fromRGB(50, 95, 170)
local botaoVermelho = Color3.fromRGB(165, 50, 50)

---------------- ESP ----------------
local espGui = novo("ScreenGui", {
	Name = "HubEsp",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 10
}, playerGui)

local espLigado = false
local desenhos = {}

local function temPalavra(valor)
	local t = string.lower(tostring(valor))
	for _, p in ipairs(PALAVRAS_MONSTRO) do
		if string.find(t, p, 1, true) then return true end
	end
	return false
end

local function ehMonstro(plr, char)
	if plr.Team and temPalavra(plr.Team.Name) then return true end
	for _, p in ipairs({"Zombie", "Zumbi", "Monstro", "Monster", "Infectado"}) do
		if (char and char:GetAttribute(p) == true) or plr:GetAttribute(p) == true then
			return true
		end
	end
	return char ~= nil and char.Name ~= plr.Name and temPalavra(char.Name)
end

local function meuTime(plr)
	return plr.Team == player.Team
end

local function corDe(plr, char)
	if plr.Team and meuTime(plr) then return VERDE end
	if ehMonstro(plr, char) then return VERMELHO end
	if meuTime(plr) then return VERDE end
	return AMARELO
end

local function criarDesenho(plr)
	local quadro = novo("Frame", {
		BackgroundTransparency = 1,
		Visible = false
	}, espGui)

	local linha = novo("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BorderSizePixel = 0,
		Visible = false
	}, espGui)

	local nome = novo("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 1),
		Size = UDim2.fromOffset(150, 14),
		BackgroundTransparency = 1,
		Text = plr.DisplayName,
		TextSize = 12,
		Font = Enum.Font.GothamBold,
		TextStrokeTransparency = 0.3,
		Visible = false
	}, espGui)

	local d = {
		quadro = quadro,
		traco = borda(quadro, VERDE, 1),
		linha = linha,
		nome = nome,
		proximaCor = 0
	}
	desenhos[plr] = d
	return d
end

local function apagar(plr)
	local d = desenhos[plr]
	if not d then return end
	d.quadro:Destroy()
	d.linha:Destroy()
	d.nome:Destroy()
	if d.contorno then d.contorno:Destroy() end
	desenhos[plr] = nil
end

local function esconderTela(d)
	d.quadro.Visible = false
	d.linha.Visible = false
	d.nome.Visible = false
end

local function atualizarEsp()
	local agora = os.clock()
	local meio = camera.ViewportSize.X / 2

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr == player then continue end

		local d = desenhos[plr] or criarDesenho(plr)
		local char = plr.Character
		local raiz = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")

		if not raiz or not hum or hum.Health <= 0 then
			esconderTela(d)
			if d.contorno then d.contorno.Enabled = false end
			continue
		end

		if not d.contorno or d.contorno.Parent ~= char then
			if d.contorno then d.contorno:Destroy() end
			d.contorno = novo("Highlight", {
				Name = "ContornoEsp",
				FillTransparency = 1,
				OutlineTransparency = 0,
				DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			}, char)
			d.proximaCor = 0
		end
		d.contorno.Enabled = true

		if agora >= d.proximaCor then
			d.proximaCor = agora + 0.25
			local cor = corDe(plr, char)
			d.traco.Color = cor
			d.linha.BackgroundColor3 = cor
			d.nome.TextColor3 = cor
			d.contorno.OutlineColor = cor
		end

		local centro, naFrente = camera:WorldToViewportPoint(raiz.Position)
		if not naFrente then
			esconderTela(d)
			continue
		end

		local cima = camera:WorldToViewportPoint(raiz.Position + Vector3.new(0, 3, 0))
		local baixo = camera:WorldToViewportPoint(raiz.Position - Vector3.new(0, 3.2, 0))
		local altura = math.abs(baixo.Y - cima.Y)
		local largura = altura * 0.6

		d.quadro.Position = UDim2.fromOffset(centro.X - largura / 2, cima.Y)
		d.quadro.Size = UDim2.fromOffset(largura, altura)
		d.quadro.Visible = true

		d.nome.Position = UDim2.fromOffset(centro.X, cima.Y - 2)
		d.nome.Visible = true

		local dx = centro.X - meio
		local dy = cima.Y - 16
		d.linha.Position = UDim2.fromOffset(meio + dx / 2, dy / 2)
		d.linha.Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy), 1)
		d.linha.Rotation = math.deg(math.atan2(dy, dx))
		d.linha.Visible = true
	end
end

local function ligarEsp(ligar)
	espLigado = ligar
	if ligar then
		RunService:BindToRenderStep(NOME_ESP, Enum.RenderPriority.Camera.Value + 1, atualizarEsp)
	else
		RunService:UnbindFromRenderStep(NOME_ESP)
		for plr in pairs(desenhos) do
			apagar(plr)
		end
	end
end

---------------- INTERFACE ----------------
local gui = novo("ScreenGui", {
	Name = "HubInterface",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 20,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, playerGui)

local janela = novo("Frame", {
	AnchorPoint = Vector2.new(0.5, 0),
	Size = UDim2.fromOffset(L, A),
	BackgroundColor3 = escuro,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	Active = true
}, gui)
canto(janela, 14)

local fundo = novo("ImageLabel", {
	Size = UDim2.fromOffset(L, A),
	BackgroundTransparency = 1,
	Image = imagem(ID_FUNDO),
	ScaleType = Enum.ScaleType.Crop
}, janela)
canto(fundo, 14)

local sombra = caixa(janela, 0, 0, L, A, Color3.new(0, 0, 0), 0.35, 14)
sombra.ZIndex = 1

local conteudo = novo("Frame", {
	Size = UDim2.fromOffset(L, A),
	BackgroundTransparency = 1,
	ZIndex = 2
}, janela)

local topo = novo("Frame", {
	Size = UDim2.fromOffset(L, 44),
	BackgroundTransparency = 1,
	Active = true
}, conteudo)

local icone = novo("ImageLabel", {
	Position = UDim2.fromOffset(15, 13),
	Size = UDim2.fromOffset(21, 21),
	BackgroundColor3 = Color3.fromRGB(10, 10, 10),
	BorderSizePixel = 0,
	Image = imagem(ID_BOTAO)
}, topo)
canto(icone, 4)

texto(topo, TITULO, 51, 9, 320, 17, 13, branco, Enum.Font.GothamBold)
texto(topo, SUBTITULO, 51, 24, 320, 13, 11, cinza, Enum.Font.GothamMedium)

local function botaoTopo(x, t, tam)
	return novo("TextButton", {
		Position = UDim2.fromOffset(x - 16, 7),
		Size = UDim2.fromOffset(32, 32),
		BackgroundTransparency = 1,
		Text = t,
		TextSize = tam,
		TextColor3 = cinza,
		Font = Enum.Font.GothamMedium
	}, topo)
end

local minimizar = botaoTopo(412, "—", 14)
local maximizar = botaoTopo(452, "", 14)
local fechar = botaoTopo(492, "×", 24)

local quadradinho = caixa(maximizar, 10, 10, 12, 12, branco, 1, 3)
borda(quadradinho, cinza, 1.5)

-- abas laterais
local function criarAba(y, nome)
	local aba = novo("TextButton", {
		Position = UDim2.fromOffset(6, y),
		Size = UDim2.fromOffset(181, 30),
		BackgroundColor3 = Color3.fromRGB(60, 60, 63),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = ""
	}, conteudo)
	canto(aba, 8)
	texto(aba, nome, 38, 0, 130, 30, 13, branco, Enum.Font.GothamMedium)
	return aba
end

local abaEsp = criarAba(50, "esp")
local olho = caixa(abaEsp, 11, 11, 17, 11, branco, 1, 6)
borda(olho, branco, 1.2)
caixa(olho, 6, 3, 5, 5, branco, 0, 3)

local abaJog = criarAba(82, "jogadores")
caixa(abaJog, 15, 8, 8, 8, branco, 0, 4)
caixa(abaJog, 11, 18, 16, 8, branco, 0, 4)

local abaGun = criarAba(114, "mod gun")
caixa(abaGun, 12, 11, 15, 5, branco, 0, 2)
caixa(abaGun, 12, 16, 5, 6, branco, 0, 2)

local abaNpc = criarAba(146, "npcs")
caixa(abaNpc, 15, 8, 8, 8, branco, 0, 4)
caixa(abaNpc, 11, 18, 16, 7, branco, 0, 3)

caixa(conteudo, 193, 50, 2, 315, Color3.fromRGB(90, 90, 92), 0.3, 1)

---------------- PAINEL ESP ----------------
local painelEsp = caixa(conteudo, 202, 46, 307, 375, Color3.fromRGB(45, 45, 48), 0.5, 10)
texto(painelEsp, "Visual", 17, 14, 270, 20, 12, branco, Enum.Font.GothamBold)

local cartao = caixa(painelEsp, 17, 44, 273, 62, Color3.fromRGB(62, 62, 65), 0.3, 14)
texto(cartao, "esp", 13, 12, 180, 18, 13, branco, Enum.Font.GothamBold)
texto(cartao, "Mostra os jogadores e os times.", 13, 33, 200, 15, 11, cinza, Enum.Font.GothamMedium)

local chave = novo("TextButton", {
	Position = UDim2.fromOffset(215, 11),
	Size = UDim2.fromOffset(46, 22),
	BackgroundColor3 = botaoCinza,
	BorderSizePixel = 0,
	AutoButtonColor = false,
	Text = ""
}, cartao)
canto(chave, 11)

local bolinha = caixa(chave, 2, 2, 28, 18, branco, 0, 9)

chave.Activated:Connect(function()
	ligarEsp(not espLigado)
	TweenService:Create(chave, TweenInfo.new(0.15), {
		BackgroundColor3 = espLigado and botaoVerde or botaoCinza
	}):Play()
	TweenService:Create(bolinha, TweenInfo.new(0.15), {
		Position = UDim2.fromOffset(espLigado and 16 or 2, 2)
	}):Play()
end)

---------------- PAINEL JOGADORES ----------------
local painelJog = caixa(conteudo, 202, 46, 307, 375, Color3.fromRGB(45, 45, 48), 0.5, 10)

local function criarColuna(x, titulo, cor)
	texto(painelJog, titulo, x + 4, 8, 140, 18, 12, cor, Enum.Font.GothamBold)

	local lista = novo("ScrollingFrame", {
		Position = UDim2.fromOffset(x, 30),
		Size = UDim2.fromOffset(148, 339),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new()
	}, painelJog)

	novo("UIListLayout", {
		Padding = UDim.new(0, 4),
		SortOrder = Enum.SortOrder.Name
	}, lista)

	return lista
end

local colunaTime = criarColuna(4, "Meu time", VERDE)
local colunaOutros = criarColuna(155, "Outros", VERMELHO)
caixa(painelJog, 153, 8, 1, 359, Color3.fromRGB(100, 100, 104), 0.3)

local linhas = {}
local espiando = nil

local function meuHumanoid()
	local char = player.Character
	return char and char:FindFirstChildOfClass("Humanoid")
end

local function pararDeEspiar()
	espiando = nil
	local hum = meuHumanoid()
	if hum then camera.CameraSubject = hum end
end

local function pintarBotoesVer()
	for plr, linha in pairs(linhas) do
		local ativo = plr == espiando
		linha.ver.Text = ativo and "sair" or "ver"
		linha.ver.BackgroundColor3 = ativo and botaoVerde or botaoCinza
	end
end

local function criarLinha(plr)
	local f = novo("Frame", {
		Name = string.lower(plr.DisplayName) .. plr.UserId,
		Size = UDim2.fromOffset(144, 46),
		BackgroundColor3 = Color3.fromRGB(62, 62, 65),
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0
	}, colunaOutros)
	canto(f, 8)

	texto(f, plr.DisplayName, 6, 5, 68, 20, 12, branco, Enum.Font.GothamBold)

	local function botao(x, w, t)
		local b = novo("TextButton", {
			Position = UDim2.fromOffset(x, 5),
			Size = UDim2.fromOffset(w, 20),
			BackgroundColor3 = botaoCinza,
			BorderSizePixel = 0,
			Text = t,
			TextSize = 11,
			TextColor3 = branco,
			Font = Enum.Font.GothamBold
		}, f)
		canto(b, 6)
		return b
	end

	local ver = botao(76, 34, "ver")
	local tp = botao(113, 27, "tp")

	local fundoVida = caixa(f, 6, 30, 134, 11, Color3.fromRGB(20, 20, 20), 0, 4)
	local vida = caixa(fundoVida, 0, 0, 134, 11, VERDE, 0, 4)
	local numero = texto(fundoVida, "", 0, 0, 134, 11, 9, branco, Enum.Font.GothamBold)
	numero.TextXAlignment = Enum.TextXAlignment.Center
	numero.TextStrokeTransparency = 0.3

	ver.Activated:Connect(function()
		if espiando == plr then
			pararDeEspiar()
		else
			local char = plr.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if not hum then return end
			espiando = plr
			camera.CameraSubject = hum
		end
		pintarBotoesVer()
	end)

	tp.Activated:Connect(function()
		local alvo = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
		local char = player.Character
		local hum = meuHumanoid()
		local raiz = char and char:FindFirstChild("HumanoidRootPart")
		if not alvo or not hum or not raiz or hum.Health <= 0 then return end

		if hum.SeatPart then
			hum.Sit = false
			task.wait(0.1)
		end

		raiz.CFrame = alvo.CFrame
		raiz.AssemblyLinearVelocity = Vector3.zero
		raiz.AssemblyAngularVelocity = Vector3.zero

		pararDeEspiar()
		pintarBotoesVer()
	end)

	linhas[plr] = {quadro = f, vida = vida, numero = numero, ver = ver}
	return linhas[plr]
end

local function atualizarLista()
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr == player then continue end

		local linha = linhas[plr] or criarLinha(plr)
		local coluna = meuTime(plr) and colunaTime or colunaOutros
		if linha.quadro.Parent ~= coluna then
			linha.quadro.Parent = coluna
		end

		local char = plr.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local atual = hum and math.max(hum.Health, 0) or 0
		local maximo = hum and hum.MaxHealth or 100
		local parte = maximo > 0 and math.clamp(atual / maximo, 0, 1) or 0

		linha.vida.Size = UDim2.fromOffset(134 * parte, 11)
		linha.vida.BackgroundColor3 = VERMELHO:Lerp(VERDE, parte)
		linha.numero.Text = math.floor(atual) .. " / " .. math.floor(maximo)
	end
end

---------------- PAINEL MOD GUN ----------------
local painelGun = caixa(conteudo, 202, 46, 307, 375, Color3.fromRGB(45, 45, 48), 0.5, 10)
texto(painelGun, "Mod Gun", 14, 8, 270, 18, 12, branco, Enum.Font.GothamBold)

local gunScroll = novo("ScrollingFrame", {
	Name = "GunScroll",
	Position = UDim2.fromOffset(8, 28),
	Size = UDim2.fromOffset(291, 339),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = Color3.fromRGB(140, 140, 148),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	CanvasSize = UDim2.new()
}, painelGun)

novo("UIListLayout", {
	Padding = UDim.new(0, 6),
	SortOrder = Enum.SortOrder.LayoutOrder
}, gunScroll)

novo("UIPadding", {
	PaddingTop = UDim.new(0, 2),
	PaddingBottom = UDim.new(0, 6),
	PaddingLeft = UDim.new(0, 2),
	PaddingRight = UDim.new(0, 6)
}, gunScroll)

local function criarBotaoGunToggle(rotulo, ordem, aoMudar)
	local ativo = false
	local btn = novo("TextButton", {
		Name = rotulo .. "_Toggle",
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundColor3 = Color3.fromRGB(54, 54, 58),
		BackgroundTransparency = 0.15,
		BorderSizePixel = 0,
		Text = rotulo .. ": OFF",
		TextColor3 = branco,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		LayoutOrder = ordem
	}, gunScroll)
	canto(btn, 7)

	local function atualizarVisual()
		btn.Text = string.format("%s: %s", rotulo, ativo and "ON" or "OFF")
		btn.BackgroundColor3 = ativo and botaoVerde or Color3.fromRGB(54, 54, 58)
	end

	btn.Activated:Connect(function()
		local prox = not ativo
		if aoMudar(prox) ~= false then
			ativo = prox
			atualizarVisual()
		end
	end)

	return {
		button = btn,
		set = function(v)
			ativo = v
			atualizarVisual()
		end
	}
end

local function criarBotaoGunAcao(rotulo, ordem, aoClicar)
	local btn = novo("TextButton", {
		Name = rotulo .. "_Btn",
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundColor3 = Color3.fromRGB(68, 68, 76),
		BackgroundTransparency = 0.15,
		BorderSizePixel = 0,
		Text = rotulo,
		TextColor3 = branco,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		LayoutOrder = ordem
	}, gunScroll)
	canto(btn, 7)

	btn.Activated:Connect(aoClicar)
	return btn
end

local INF = 9999999999
local TXT_INF = "9999999999/99999999"
local TXT_ESQ = "9999999999"
local TXT_DIR = "99999999"
local PADRAO_CONTADOR = "%d*%s*/%s*%d*"

local cfg = { rapid = false, semi = false, ammo = false }
local ferramentaAtual, mouseHeld, botaoFogoAtivo, escaneando = nil, false, false, false
local gcAchados = setmetatable({}, { __mode = "k" })
local funcoesTiro, alvos, huds = {}, {}, {}
local hudSet = setmetatable({}, { __mode = "k" })
local munTabelas, munUp = {}, {}
local filaHud = {}
local scanToken = 0
local reescaneando, reescanPendente = false, false
local scanHudAtivo = false
local ORCAMENTO_FATIA = 0.0025

local NOMES_BLOQUEADOS = {
	JumpButton = true,
	ThumbstickFrame = true,
	DynamicThumbstickFrame = true,
	TouchControlFrame = true,
	DynamicThumbstick = true,
	Thumbstick = true,
	TouchGui = true,
	MeuMenu = true,
	HubInterface = true,
	HubEsp = true,
	ListaNpcGui = true,
	TestAdmGui = true,
}

local function bloqueado(obj)
	while obj and obj ~= game do
		if NOMES_BLOQUEADOS[obj.Name] then
			return true
		end
		obj = obj.Parent
	end
	return false
end

local function fatia(est)
	if os.clock() - est.t > ORCAMENTO_FATIA then
		task.wait()
		est.t = os.clock()
	end
end

local NOMES_MUN = { "ammo", "clip", "magazine", "bullets", "rounds", "municao", "munição", "mag", "reserve", "stock" }
local NOMES_NAO_MUN = { "reload", "time", "delay", "rate", "speed", "cooldown", "damage", "magnitude", "image", "max" }
local NOMES_TIRO = { "firerate", "fire_rate", "firedelay", "shootdelay", "shotdelay", "cooldown", "firespeed", "rpm", "delay", "interval" }
local NOMES_TREMOR = { "recoil", "shake", "kick", "flinch", "sway" }

local CHAVES_GC_MUN = { "Ammo", "ammo", "CurrentAmmo", "currentAmmo", "Clip", "clip", "Mag", "Magazine", "Bullets", "bullets" }
local CHAVES_GC_TIRO = { "FireRate", "Firerate", "fireRate", "firerate", "Cooldown", "cooldown", "FireDelay", "fireDelay", "ShootDelay", "RPM", "rpm" }
local CHAVES_GC_TREMOR = { "Recoil", "recoil", "CameraShake", "cameraShake", "Shake", "shake", "Kick", "kick" }
local LISTAS_GC = { CHAVES_GC_MUN, CHAVES_GC_TIRO, CHAVES_GC_TREMOR }
local ORIGINAIS = setmetatable({}, { __mode = "k" })

local DiagBox = nil

local function setStatus(msg)
	if DiagBox then
		DiagBox.Text = msg
	end
end

local function contem(nome, l)
	nome = string.lower(nome)
	for _, k in ipairs(l) do
		if string.find(nome, k, 1, true) then
			return true
		end
	end
	return false
end

local function nomeMun(nome)
	return contem(nome, NOMES_MUN) and not contem(nome, NOMES_NAO_MUN)
end

local function ler(obj, chave, modo)
	if modo == "attr" then
		return obj:GetAttribute(chave)
	elseif modo == "val" then
		return obj.Value
	end
	return rawget(obj, chave)
end

local function escrever(obj, chave, modo, v)
	pcall(function()
		if modo == "attr" then
			obj:SetAttribute(chave, v)
		elseif modo == "val" then
			obj.Value = v
		elseif modo == "up" then
			debug.setupvalue(obj, chave, v)
		else
			if typeof(setreadonly) == "function" then
				pcall(setreadonly, obj, false)
			end
			obj[chave] = v
		end
	end)
end

local function guardarOriginal(obj, chave, modo, valor)
	local reg = ORIGINAIS[obj]
	if not reg then
		reg = {}
		ORIGINAIS[obj] = reg
	end
	if reg[chave] == nil then
		reg[chave] = { v = valor, modo = modo }
	end
end

local function restaurarTudo()
	for obj, reg in pairs(ORIGINAIS) do
		for chave, info in pairs(reg) do
			escrever(obj, chave, info.modo, info.v)
		end
	end
	table.clear(ORIGINAIS)
end

local function novoTiro(nome, valor)
	local ln = string.lower(nome)
	if string.find(ln, "rpm", 1, true) then
		return 3000
	end
	if string.find(ln, "rate", 1, true) or string.find(ln, "speed", 1, true) then
		return valor < 1 and 0.02 or 1000
	end
	return 0.02
end

local function coletar(dest, obj, chave, modo, nome, valor)
	if type(valor) ~= "number" or #dest >= 100 then return end
	local tipo
	if cfg.ammo and nomeMun(nome) then
		tipo = "ammo"
	elseif cfg.semi and contem(nome, NOMES_TREMOR) then
		tipo = "tremor"
	elseif cfg.rapid and contem(nome, NOMES_TIRO) then
		tipo = "tiro"
	end
	if tipo then
		table.insert(dest, { obj = obj, chave = chave, modo = modo, tipo = tipo })
	end
end

local function coletarInst(dest, inst)
	if #dest >= 100 then return end
	if inst:IsA("NumberValue") or inst:IsA("IntValue") then
		coletar(dest, inst, "Value", "val", inst.Name, inst.Value)
	end
	for nome, valor in pairs(inst:GetAttributes()) do
		coletar(dest, inst, nome, "attr", nome, valor)
	end
end

local function varrerLeve(dest, raiz)
	if not raiz then return end
	coletarInst(dest, raiz)
	for _, c in ipairs(raiz:GetChildren()) do
		if #dest >= 100 then break end
		coletarInst(dest, c)
		for _, g in ipairs(c:GetChildren()) do
			if #dest >= 100 then break end
			coletarInst(dest, g)
		end
	end
end

local function reescanear()
	if reescaneando then
		reescanPendente = true
		return
	end
	reescaneando = true
	task.spawn(function()
		repeat
			reescanPendente = false
			local tok = scanToken
			local novos = {}
			local est = { t = os.clock() }
			pcall(varrerLeve, novos, ferramentaAtual)
			pcall(coletarInst, novos, player)
			local tabs = {}
			for t in pairs(gcAchados) do
				tabs[#tabs + 1] = t
			end
			for _, t in ipairs(tabs) do
				if #novos >= 100 then break end
				for _, chaves in ipairs(LISTAS_GC) do
					for _, k in ipairs(chaves) do
						coletar(novos, t, k, "gc", k, rawget(t, k))
					end
				end
				fatia(est)
			end
			if tok == scanToken then
				alvos = novos
			end
		until not reescanPendente
		reescaneando = false
	end)
end

local function tipoLigado(tp)
	if tp == "ammo" then return cfg.ammo end
	if tp == "tremor" then return cfg.semi end
	return cfg.rapid
end

local function aplicar()
	for _, a in ipairs(alvos) do
		if tipoLigado(a.tipo) and (a.modo == "gc" or a.obj.Parent) then
			local ok, v = pcall(ler, a.obj, a.chave, a.modo)
			if ok and type(v) == "number" then
				local novo = (a.tipo == "ammo" and INF) or (a.tipo == "tremor" and 0) or novoTiro(a.chave, v)
				if v ~= novo then
					guardarOriginal(a.obj, a.chave, a.modo, v)
					escrever(a.obj, a.chave, a.modo, novo)
				end
			end
		end
	end
end

local function aplicarMunicao()
	for _, e in ipairs(munTabelas) do
		local v = rawget(e[1], e[2])
		if type(v) == "number" and v ~= INF then
			guardarOriginal(e[1], e[2], "gc", v)
			escrever(e[1], e[2], "gc", INF)
		end
	end
	for _, e in ipairs(munUp) do
		local ok, _, v = pcall(debug.getupvalue, e[1], e[2])
		if ok and type(v) == "number" and v ~= INF then
			guardarOriginal(e[1], e[2], "up", v)
			escrever(e[1], e[2], "up", INF)
		end
	end
end

local function limpo(s)
	return (string.gsub(s, "<[^>]->", ""))
end

local function temBarraContagem(t)
	local match = string.match(t, PADRAO_CONTADOR)
	return match ~= nil and string.find(match, "/", 1, true) ~= nil
end

local function pareceNumeroMunicaoSolto(d)
	if not (d:IsA("TextLabel") or d:IsA("TextButton")) or bloqueado(d) then
		return false
	end
	local t = string.match(limpo(d.Text), "^%s*(.-)%s*$")
	if t == "" or #t > 16 then
		return false
	end
	if string.match(t, "^%d+$") then
		local n = tonumber(t)
		if n ~= nil and (n >= 99999 or n <= 500) then
			if n >= 99999 then return true, "dir" end
			return true, "esq"
		end
	end
	local n = tonumber(t)
	if n ~= nil and n >= 99999 then
		return true, "dir"
	end
	return false
end

local function ehHud(d)
	if not (d:IsA("TextLabel") or d:IsA("TextButton")) or bloqueado(d) then
		return false
	end
	local t = limpo(d.Text)
	if t == "" or #t > 50 then
		return false
	end
	if t == TXT_INF or (string.match(t, "^%s*%d*%s*/%s*%d*%s*$") and string.find(t, "/", 1, true)) then
		return true, "barra"
	end
	if temBarraContagem(t) then
		local ln = string.lower(t)
		if (string.find(ln, "ammo", 1, true) or string.find(ln, "muni", 1, true) or string.find(ln, "bala", 1, true) or string.find(ln, "mag", 1, true)) ~= nil then
			return true, "barra"
		end
	end
	local solto, lado = pareceNumeroMunicaoSolto(d)
	if solto then
		return true, lado
	end
	return false
end

local function registrarHud(d)
	if hudSet[d] or #huds >= 60 then return end
	local okHud, modo = ehHud(d)
	if okHud then
		hudSet[d] = true
		table.insert(huds, { inst = d, modo = modo })
	end
end

local function escanearHud()
	if scanHudAtivo then return end
	scanHudAtivo = true
	task.spawn(function()
		local est = { t = os.clock() }
		local ok, desc = pcall(function() return playerGui:GetDescendants() end)
		if ok then
			table.clear(huds)
			hudSet = setmetatable({}, { __mode = "k" })
			for _, d in ipairs(desc) do
				if d.Parent then
					pcall(registrarHud, d)
				end
				fatia(est)
			end
		end
		scanHudAtivo = false
	end)
end

playerGui.DescendantAdded:Connect(function(d)
	if cfg.ammo and #filaHud < 4000 and (d:IsA("TextLabel") or d:IsA("TextButton")) then
		filaHud[#filaHud + 1] = d
	end
end)

local function formatarHud(textoAtual, modo)
	local t = limpo(textoAtual)
	if modo == "esq" then
		return t == TXT_ESQ and textoAtual or TXT_ESQ
	elseif modo == "dir" then
		return t == TXT_DIR and textoAtual or TXT_DIR
	end
	if t == TXT_INF then
		return textoAtual
	end
	if string.match(t, "^%s*%d*%s*/%s*%d*%s*$") and string.find(t, "/", 1, true) then
		return TXT_INF
	end
	local substituido = string.gsub(t, "(%d*%s*/%s*%d*)", function(parte)
		if string.find(parte, "/", 1, true) and string.match(parte, "%d") then
			return TXT_INF
		end
		return parte
	end, 1)
	return substituido ~= t and substituido or textoAtual
end

local function aplicarHud()
	for i = #huds, 1, -1 do
		local item = huds[i]
		local d = item.inst
		if not d or not d.Parent then
			hudSet[d] = nil
			table.remove(huds, i)
		else
			local novo = formatarHud(d.Text, item.modo)
			if novo ~= d.Text then
				d.Text = novo
			end
		end
	end
end

local function temChave(t, l)
	for _, k in ipairs(l) do
		if rawget(t, k) ~= nil then
			return true
		end
	end
	return false
end

local function escanearGcManual()
	if escaneando or typeof(getgc) ~= "function" then return end
	escaneando = true
	task.spawn(function()
		local ok, l = pcall(getgc, true)
		if ok and type(l) == "table" then
			local novosGc, novasMun, novosUp = {}, {}, {}
			local dbg = typeof(debug) == "table" and typeof(debug.getupvalue) == "function" and typeof(debug.setupvalue) == "function"
			local ehLua = typeof(islclosure) == "function" and islclosure or nil
			local ehExec = (typeof(isexecutorclosure) == "function" and isexecutorclosure)
				or (typeof(is_synapse_function) == "function" and is_synapse_function) or nil
			local countGc = 0
			for i, o in ipairs(l) do
				local tp = type(o)
				if tp == "table" and countGc < 120 then
					local n = 0
					for _, chaves in ipairs(LISTAS_GC) do
						if temChave(o, chaves) then
							n += 1
						end
					end
					if n >= 2 and not novosGc[o] then
						novosGc[o] = true
						countGc += 1
					end
					local cont = 0
					for k, v in next, o do
						cont += 1
						if cont > 40 then break end
						if type(k) == "string" and type(v) == "number" and v >= 0 and v < 100000000000 and nomeMun(k) and #novasMun < 100 then
							table.insert(novasMun, { o, k })
						end
					end
				elseif tp == "function" and dbg and #novosUp < 100 and (not ehLua or ehLua(o)) and not (ehExec and ehExec(o)) then
					for idx = 1, 14 do
						local okU, nome, val = pcall(debug.getupvalue, o, idx)
						if not okU or not nome then break end
						if type(val) == "number" and val >= 0 and val < 100000000000 and nomeMun(nome) then
							table.insert(novosUp, { o, idx, nome })
						end
					end
				end
				if i % 6000 == 0 then
					task.wait()
				end
			end
			table.clear(gcAchados)
			for t in pairs(novosGc) do
				gcAchados[t] = true
			end
			munTabelas, munUp = novasMun, novosUp
			reescanear()
		end
		escaneando = false
	end)
end

local function ehBotaoDeTiro(inst)
	if not inst or not inst:IsA("GuiObject") then return false end
	local n = string.lower(inst.Name)
	if string.find(n, "fire", 1, true) or string.find(n, "shoot", 1, true) or string.find(n, "fogo", 1, true) or string.find(n, "atirar", 1, true) then
		return true
	end
	if inst:IsA("TextButton") or inst:IsA("ImageButton") then
		local txt = inst:IsA("TextButton") and string.lower(inst.Text) or ""
		if string.find(txt, "fogo", 1, true) or string.find(txt, "fire", 1, true) then
			return true
		end
	end
	return false
end

local function conectarBotoesFogo()
	for _, d in ipairs(playerGui:GetDescendants()) do
		if (d:IsA("GuiButton") or d:IsA("TextButton") or d:IsA("ImageButton")) and ehBotaoDeTiro(d) and not d:GetAttribute("_MeuMenuFogoLigado") then
			d:SetAttribute("_MeuMenuFogoLigado", true)
			pcall(function()
				d.MouseButton1Down:Connect(function() botaoFogoAtivo = true end)
				d.MouseButton1Up:Connect(function() botaoFogoAtivo = false end)
				d.InputBegan:Connect(function(inp)
					if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
						botaoFogoAtivo = true
					end
				end)
				d.InputEnded:Connect(function(inp)
					if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
						botaoFogoAtivo = false
					end
				end)
			end)
		end
	end
end

UIS.InputBegan:Connect(function(input, gpe)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		if not gpe then
			mouseHeld = true
		else
			local objs = playerGui:GetGuiObjectsAtPosition(input.Position.X, input.Position.Y)
			for _, o in ipairs(objs) do
				if ehBotaoDeTiro(o) then
					mouseHeld = true
					break
				end
			end
		end
	end
end)

UIS.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		mouseHeld = false
		botaoFogoAtivo = false
	end
end)

local function coletarSinal(sinal)
	local fnGC = getconnections or get_connections
	if typeof(fnGC) ~= "function" or not sinal then return end
	local ok, conns = pcall(fnGC, sinal)
	if not ok or type(conns) ~= "table" then return end
	for _, conn in ipairs(conns) do
		local fn = conn.Function or conn.func or conn.fn
		if typeof(fn) == "function" and not table.find(funcoesTiro, fn) then
			table.insert(funcoesTiro, fn)
		end
	end
end

local function atualizarFuncoesTiro(tool)
	table.clear(funcoesTiro)
	if not tool then return end
	coletarSinal(tool.Activated)
	local mouse = player:GetMouse()
	if mouse then
		coletarSinal(mouse.Button1Down)
	end
end

local function resetarCooldown(fn)
	local setUp = setupvalue or (typeof(debug) == "table" and debug.setupvalue)
	local getUp = typeof(debug) == "table" and debug.getupvalue
	if typeof(setUp) ~= "function" or typeof(getUp) ~= "function" then return end
	for i = 1, 14 do
		local ok, name, val = pcall(getUp, fn, i)
		if not ok or not name then break end
		if type(val) == "number" and val > 0 and val < 100 then
			local ln = string.lower(name)
			for _, k in ipairs({ "cool", "delay", "rate", "timer", "last", "next", "wait", "recoil", "heat", "db", "deb" }) do
				if string.find(ln, k, 1, true) then
					pcall(setUp, fn, i, 0)
					break
				end
			end
		end
	end
end

local function dispararRapido()
	if not ferramentaAtual or not ferramentaAtual.Parent then return end
	for i = 1, math.min(#funcoesTiro, 4) do
		local fn = funcoesTiro[i]
		resetarCooldown(fn)
		pcall(fn)
	end
	if #funcoesTiro == 0 then
		pcall(function() ferramentaAtual:Activate() end)
	end
end

local function agendarScan(atraso)
	scanToken += 1
	local meu = scanToken
	task.delay(atraso or 0.25, function()
		if meu ~= scanToken or not ferramentaAtual then return end
		reescanear()
		if cfg.rapid then
			atualizarFuncoesTiro(ferramentaAtual)
		end
	end)
end

local function ligarFerramenta(tool)
	ferramentaAtual = tool
	table.clear(funcoesTiro)
	alvos = {}
	scanToken += 1
	if not tool then return end
	conectarBotoesFogo()
	if cfg.rapid or cfg.semi or cfg.ammo then
		agendarScan(0.3)
	end
end

pcall(function() RunService:UnbindFromRenderStep(NOME_GUN_STEP) end)
RunService:BindToRenderStep(NOME_GUN_STEP, Enum.RenderPriority.Last.Value, function()
	if cfg.ammo and ferramentaAtual then
		aplicarHud()
	end
end)

player.CharacterRemoving:Connect(function()
	ferramentaAtual = nil
	botaoFogoAtivo = false
	table.clear(funcoesTiro)
	alvos = {}
	scanToken += 1
end)

local acumScan, acumAplicar, acumMun, ultimaBuscaFn, acumTiro = 0, 0, 0, 0, 0
RunService.Heartbeat:Connect(function(dt)
	local nFila = #filaHud
	if nFila > 0 then
		if cfg.ammo then
			for _ = 1, math.min(20, nFila) do
				local d = filaHud[#filaHud]
				filaHud[#filaHud] = nil
				if d and d.Parent then
					registrarHud(d)
				end
			end
		else
			table.clear(filaHud)
		end
	end

	local char = player.Character
	local tool = char and char:FindFirstChildOfClass("Tool")
	if tool ~= ferramentaAtual then
		ligarFerramenta(tool)
	end
	if not tool then return end

	local segurandoTiro = mouseHeld or botaoFogoAtivo
	if cfg.rapid and segurandoTiro then
		if #funcoesTiro == 0 and (os.clock() - ultimaBuscaFn) > 1 then
			ultimaBuscaFn = os.clock()
			atualizarFuncoesTiro(tool)
		end
		acumTiro = math.min(acumTiro + dt, 0.09)
		local disparos = 0
		while acumTiro >= 0.045 and disparos < 2 do
			acumTiro -= 0.045
			disparos += 1
			dispararRapido()
		end
	else
		acumTiro = 0
	end

	if not (cfg.rapid or cfg.semi or cfg.ammo) then return end

	acumScan += dt
	if acumScan >= 3 then
		acumScan = 0
		reescanear()
	end

	acumAplicar += dt
	if acumAplicar >= 0.04 then
		acumAplicar = 0
		aplicar()
	end

	if cfg.ammo then
		acumMun += dt
		if acumMun >= 0.08 then
			acumMun = 0
			aplicarMunicao()
		end
	end
end)

local function ligar(chave, rotulo)
	return function(v)
		cfg[chave] = v
		if not v then
			restaurarTudo()
		end
		if v then
			conectarBotoesFogo()
			if chave == "ammo" then
				escanearHud()
			end
			if ferramentaAtual then
				agendarScan(0.05)
			end
		end
		setStatus(rotulo .. (v and ": ON" or ": OFF"))
		return true
	end
end

criarBotaoGunToggle("NO-COOLDOW", 1, ligar("rapid", "NO-COOLDOW"))
criarBotaoGunToggle("NO-BALANCE", 2, ligar("semi", "NO-BALANCE"))
criarBotaoGunToggle("AMMO-INFINIT", 3, ligar("ammo", "AMMO-INFINIT"))

criarBotaoGunAcao("ACTUALIZA MUNIÇÃO", 4, function()
	if escaneando then
		setStatus("Já está escaneando...")
		return
	end
	escanearGcManual()
	if cfg.ammo then
		escanearHud()
	end
	setStatus("Escaneando memória da arma...")
end)

local function descrever(inst, linhas, limite)
	if #linhas >= limite then return end
	table.insert(linhas, inst.ClassName .. " " .. inst.Name .. (inst:IsA("ValueBase") and (" = " .. tostring(inst.Value)) or ""))
	for nome, valor in pairs(inst:GetAttributes()) do
		if #linhas < limite then
			table.insert(linhas, "   attr " .. nome .. " = " .. tostring(valor))
		end
	end
end

criarBotaoGunAcao("Diagnóstico da arma", 5, function()
	local char = player.Character
	local tool = char and char:FindFirstChildOfClass("Tool")
	if not tool then
		setStatus("Nenhuma arma na mão. Equipe a arma primeiro.")
		return
	end
	local linhas = { "ARMA: " .. tool.Name }
	descrever(tool, linhas, 70)
	for _, d in ipairs(tool:GetDescendants()) do
		descrever(d, linhas, 70)
	end
	table.insert(linhas, "-- PERSONAGEM/JOGADOR --")
	for nome, valor in pairs(player:GetAttributes()) do
		table.insert(linhas, "player attr " .. nome .. " = " .. tostring(valor))
	end
	if char then
		for nome, valor in pairs(char:GetAttributes()) do
			table.insert(linhas, "char attr " .. nome .. " = " .. tostring(valor))
		end
	end
	table.insert(linhas, "getgc: " .. tostring(typeof(getgc) == "function"))
	table.insert(linhas, "getconnections: " .. tostring(typeof(getconnections) == "function" or typeof(get_connections) == "function"))
	table.insert(linhas, "debug.getupvalue: " .. tostring(typeof(debug) == "table" and typeof(debug.getupvalue) == "function"))
	table.insert(linhas, "callbacks encontrados: " .. #funcoesTiro)
	local n = 0
	for _ in pairs(gcAchados) do
		n += 1
	end
	table.insert(linhas, "tabelas achadas no jogo: " .. n)
	table.insert(linhas, "valores sendo alterados: " .. #alvos)
	table.insert(linhas, "contadores de munição na tela: " .. #huds)
	table.insert(linhas, "-- MUNIÇÃO NA MEMÓRIA --")
	table.insert(linhas, "tabelas: " .. #munTabelas .. " | variáveis: " .. #munUp)
	for i, e in ipairs(munTabelas) do
		if i > 12 then break end
		table.insert(linhas, "tab " .. e[2] .. " = " .. tostring(rawget(e[1], e[2])))
	end
	for i, e in ipairs(munUp) do
		if i > 12 then break end
		local _, _, v = pcall(debug.getupvalue, e[1], e[2])
		table.insert(linhas, "var " .. e[3] .. " = " .. tostring(v))
	end
	local out = table.concat(linhas, "\n")
	setStatus(out)
	pcall(function()
		if typeof(setclipboard) == "function" then
			setclipboard(out)
		end
	end)
end)

DiagBox = novo("TextBox", {
	Name = "DiagBox",
	Size = UDim2.new(1, 0, 0, 128),
	BackgroundColor3 = Color3.fromRGB(18, 18, 20),
	BackgroundTransparency = 0.15,
	BorderSizePixel = 0,
	TextColor3 = Color3.fromRGB(205, 210, 218),
	Font = Enum.Font.GothamBold,
	TextSize = 11,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	ClearTextOnFocus = false,
	MultiLine = true,
	TextEditable = false,
	Text = "Equipe uma arma e use as opções acima.",
	LayoutOrder = 6
}, gunScroll)
canto(DiagBox, 7)

---------------- PAINEL NPCS ----------------
local painelNpc = caixa(conteudo, 202, 46, 307, 375, Color3.fromRGB(45, 45, 48), 0.5, 10)

local DISTANCIA_FRENTE = 5
local ALTURA_OFFSET = 1.2

local conexoesNpc = {}
local bots = {}
local selecionados = {}
local devolvidos = {}
local conexaoPuxar = nil
local contadorNpc = 0
local subAbaNpc = "cabeca"
local autoAtivo = false

local function criarBotaoNpc(props, pai)
	props.BorderSizePixel = 0
	props.TextColor3 = branco
	props.Font = Enum.Font.GothamBold
	props.TextSize = props.TextSize or 11
	local btn = novo("TextButton", props, pai)
	canto(btn, 6)
	return btn
end

local abaCabeca = criarBotaoNpc({
	Size = UDim2.new(0.5, -9, 0, 26),
	Position = UDim2.fromOffset(6, 6),
	BackgroundColor3 = botaoAzul,
	Text = "Cabeça",
}, painelNpc)

local abaDevolve = criarBotaoNpc({
	Size = UDim2.new(0.5, -9, 0, 26),
	Position = UDim2.new(0.5, 3, 0, 6),
	BackgroundColor3 = botaoCinza,
	Text = "Devolve",
}, painelNpc)

local btnTodos = criarBotaoNpc({
	Size = UDim2.new(0.5, -9, 0, 26),
	Position = UDim2.fromOffset(6, 36),
	BackgroundColor3 = botaoAzul,
	Text = "Selecionar todos",
}, painelNpc)

local btnAuto = criarBotaoNpc({
	Size = UDim2.new(0.5, -9, 0, 26),
	Position = UDim2.new(0.5, 3, 0, 36),
	BackgroundColor3 = botaoCinza,
	Text = "Auto cabeça: OFF",
}, painelNpc)

local listaNpc = novo("ScrollingFrame", {
	Size = UDim2.new(1, -12, 1, -104),
	Position = UDim2.fromOffset(6, 98),
	BackgroundColor3 = Color3.fromRGB(20, 20, 20),
	BackgroundTransparency = 0.2,
	BorderSizePixel = 0,
	ScrollBarThickness = 4,
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	CanvasSize = UDim2.new()
}, painelNpc)
canto(listaNpc, 6)

novo("UIListLayout", {
	Padding = UDim.new(0, 4),
	SortOrder = Enum.SortOrder.LayoutOrder
}, listaNpc)

novo("UIPadding", {
	PaddingTop = UDim.new(0, 4),
	PaddingBottom = UDim.new(0, 4),
	PaddingLeft = UDim.new(0, 4),
	PaddingRight = UDim.new(0, 4)
}, listaNpc)

local function ligacoesDaCabeca(modelo, cabeca)
	local achadas = {}
	for _, j in ipairs(modelo:GetDescendants()) do
		local a, b
		if j:IsA("JointInstance") or j:IsA("WeldConstraint") then
			a, b = j.Part0, j.Part1
		elseif j:IsA("Constraint") then
			a = j.Attachment0 and j.Attachment0.Parent
			b = j.Attachment1 and j.Attachment1.Parent
		end

		if a == cabeca or b == cabeca then
			local outra = a
			if a == cabeca then
				outra = b
			end
			if outra and outra ~= cabeca
				and not outra:IsDescendantOf(cabeca)
				and not outra:FindFirstAncestorWhichIsA("Accessory")
				and j.Enabled then
				table.insert(achadas, { junta = j, outra = outra })
			end
		end
	end
	return achadas
end

local function soltarCabeca(dados, exigirJunta)
	local cabeca = dados.modelo:FindFirstChild("Head")
	local hum = dados.humanoide
	if not cabeca or not cabeca:IsA("BasePart") or hum.Health <= 0 then
		return false
	end

	local ligacoes = ligacoesDaCabeca(dados.modelo, cabeca)
	if exigirJunta and #ligacoes == 0 then
		return false
	end
	local base = ligacoes[1] and ligacoes[1].outra

	dados.salvo = {
		cabeca = cabeca,
		ligacoes = ligacoes,
		base = base,
		relativo = base and base.CFrame:ToObjectSpace(cabeca.CFrame),
		cframe = cabeca.CFrame,
		anchored = cabeca.Anchored,
		canCollide = cabeca.CanCollide,
		requiresNeck = hum.RequiresNeck,
		breakJoints = hum.BreakJointsOnDeath,
	}

	hum.RequiresNeck = false
	hum.BreakJointsOnDeath = false

	for _, l in ipairs(ligacoes) do
		l.junta.Enabled = false
	end

	cabeca.Anchored = true
	cabeca.CanCollide = false
	return true
end

local function devolverCabeca(dados)
	local s = dados.salvo
	if not s then
		return
	end
	dados.salvo = nil

	if s.cabeca.Parent then
		if s.base and s.base.Parent then
			s.cabeca.CFrame = s.base.CFrame * s.relativo
		else
			s.cabeca.CFrame = s.cframe
		end
		s.cabeca.Anchored = s.anchored
		s.cabeca.CanCollide = s.canCollide
	end

	for _, l in ipairs(s.ligacoes) do
		if l.junta.Parent then
			l.junta.Enabled = true
		end
	end

	local hum = dados.humanoide
	task.defer(function()
		if hum.Parent and not dados.salvo then
			hum.RequiresNeck = s.requiresNeck
			hum.BreakJointsOnDeath = s.breakJoints
		end
	end)
end

local function sumirCabeca(dados)
	local s = dados.salvo
	if not s then
		return
	end
	dados.salvo = nil

	local cabeca = s.cabeca
	if cabeca.Parent then
		for _, junta in ipairs(cabeca:GetJoints()) do
			if junta:IsA("JointInstance") or junta:IsA("WeldConstraint") then
				for _, parte in ipairs({ junta.Part0, junta.Part1 }) do
					local acessorio = parte and parte:FindFirstAncestorWhichIsA("Accessory")
					if acessorio then
						acessorio:Destroy()
					end
				end
			end
		end
		cabeca:Destroy()
	end
end

local function atualizarCabecas()
	local char = player.Character
	local raiz = char and char:FindFirstChild("HumanoidRootPart")
	if not raiz then
		return
	end

	local olhar = raiz.CFrame.LookVector
	local plano = Vector3.new(olhar.X, 0, olhar.Z)
	if plano.Magnitude < 0.001 then
		return
	end

	local base = raiz.Position + Vector3.new(0, ALTURA_OFFSET, 0)
	local alvo = CFrame.lookAt(base + plano.Unit * DISTANCIA_FRENTE, base)

	for _, dados in pairs(selecionados) do
		local s = dados.salvo
		if s and s.cabeca.Parent then
			s.cabeca.CFrame = alvo
		end
	end
end

local function atualizarLoopNpc()
	if next(selecionados) then
		if not conexaoPuxar then
			conexaoPuxar = RunService.Heartbeat:Connect(atualizarCabecas)
		end
	elseif conexaoPuxar then
		conexaoPuxar:Disconnect()
		conexaoPuxar = nil
	end
end

local function marcado(modelo)
	return devolvidos[modelo.Name] == true
end

local function atualizarBotaoNpc(dados)
	local modelo = dados.modelo
	dados.botao.Text = modelo.Name

	if subAbaNpc == "cabeca" then
		dados.botao.Visible = not marcado(modelo)
		dados.botao.BackgroundColor3 = selecionados[modelo] and botaoVerde or botaoCinza
	else
		dados.botao.Visible = true
		dados.botao.BackgroundColor3 = marcado(modelo) and botaoVermelho or botaoCinza
	end
end

local function todosSelecionados()
	local tem = false
	for modelo in pairs(bots) do
		if not marcado(modelo) then
			if not selecionados[modelo] then
				return false
			end
			tem = true
		end
	end
	return tem
end

local function atualizarTextosNpc()
	btnTodos.Text = todosSelecionados() and "Devolver todos" or "Selecionar todos"
	btnAuto.Text = autoAtivo and "Auto cabeça: ON" or "Auto cabeça: OFF"
	btnAuto.BackgroundColor3 = autoAtivo and botaoVerde or botaoCinza
end

local function atualizarTudoNpc()
	for _, dados in pairs(bots) do
		atualizarBotaoNpc(dados)
	end
	atualizarLoopNpc()
	atualizarTextosNpc()
end

local function mudarSubAbaNpc(nome)
	subAbaNpc = nome
	local naCabeca = nome == "cabeca"
	abaCabeca.BackgroundColor3 = naCabeca and botaoAzul or botaoCinza
	abaDevolve.BackgroundColor3 = naCabeca and botaoCinza or botaoAzul
	btnTodos.Visible = naCabeca
	btnAuto.Visible = naCabeca
	listaNpc.Position = UDim2.fromOffset(6, naCabeca and 98 or 68)
	listaNpc.Size = UDim2.new(1, -12, 1, naCabeca and -104 or -74)
	atualizarTudoNpc()
end

local function selecionarNpc(dados, ligar, exigirJunta)
	local modelo = dados.modelo
	if ligar then
		if not selecionados[modelo] and not marcado(modelo) and soltarCabeca(dados, exigirJunta) then
			selecionados[modelo] = dados
		end
	elseif selecionados[modelo] then
		selecionados[modelo] = nil
		devolverCabeca(dados)
	end
end

local function autoPegar(dados)
	task.spawn(function()
		local modelo = dados.modelo
		for tentativa = 1, 25 do
			if not autoAtivo or bots[modelo] ~= dados or selecionados[modelo] or marcado(modelo) then
				return
			end
			selecionarNpc(dados, true, tentativa < 25)
			if selecionados[modelo] then
				atualizarBotaoNpc(dados)
				atualizarLoopNpc()
				atualizarTextosNpc()
				return
			end
			task.wait(0.2)
		end
	end)
end

local function removerBot(modelo)
	local dados = bots[modelo]
	if not dados then
		return
	end
	selecionarNpc(dados, false)
	bots[modelo] = nil
	for _, c in ipairs(dados.conns) do
		c:Disconnect()
	end
	dados.botao:Destroy()
	atualizarLoopNpc()
	atualizarTextosNpc()
end

local function morreuNpc(dados)
	local modelo = dados.modelo
	if bots[modelo] ~= dados then
		return
	end
	if selecionados[modelo] then
		selecionados[modelo] = nil
		sumirCabeca(dados)
	end
	removerBot(modelo)
end

local function adicionarBot(humanoide)
	local modelo = humanoide.Parent
	if not modelo or not modelo:IsA("Model") or bots[modelo] or humanoide.Health <= 0 then
		return
	end
	if modelo == player.Character or Players:GetPlayerFromCharacter(modelo) then
		return
	end

	contadorNpc += 1
	local btn = criarBotaoNpc({
		Size = UDim2.new(1, -4, 0, 26),
		BackgroundColor3 = botaoCinza,
		Text = modelo.Name,
		TextTruncate = Enum.TextTruncate.AtEnd,
		LayoutOrder = contadorNpc,
	}, listaNpc)

	local dados = {
		modelo = modelo,
		humanoide = humanoide,
		botao = btn,
		salvo = nil,
		conns = {},
	}
	bots[modelo] = dados

	btn.Activated:Connect(function()
		if subAbaNpc == "cabeca" then
			selecionarNpc(dados, not selecionados[modelo])
		elseif marcado(modelo) then
			devolvidos[modelo.Name] = nil
			if autoAtivo then
				for outro, d in pairs(bots) do
					if outro.Name == modelo.Name then
						autoPegar(d)
					end
				end
			end
		else
			devolvidos[modelo.Name] = true
			for outro, d in pairs(bots) do
				if marcado(outro) then
					selecionarNpc(d, false)
				end
			end
		end
		atualizarTudoNpc()
	end)

	table.insert(dados.conns, modelo:GetPropertyChangedSignal("Name"):Connect(function()
		if marcado(modelo) then
			selecionarNpc(dados, false)
		end
		atualizarTudoNpc()
	end))

	table.insert(dados.conns, humanoide.Died:Connect(function()
		morreuNpc(dados)
	end))

	table.insert(dados.conns, humanoide.HealthChanged:Connect(function(vida)
		if vida <= 0 then
			morreuNpc(dados)
		end
	end))

	table.insert(dados.conns, modelo.AncestryChanged:Connect(function()
		if not modelo:IsDescendantOf(workspace) then
			removerBot(modelo)
		end
	end))

	atualizarBotaoNpc(dados)
	atualizarTextosNpc()

	if autoAtivo then
		autoPegar(dados)
	end
end

for _, obj in ipairs(workspace:GetDescendants()) do
	if obj:IsA("Humanoid") then
		adicionarBot(obj)
	end
end

table.insert(conexoesNpc, workspace.DescendantAdded:Connect(function(obj)
	if obj:IsA("Humanoid") then
		task.defer(function()
			if obj.Parent then
				adicionarBot(obj)
			end
		end)
	end
end))

abaCabeca.Activated:Connect(function()
	mudarSubAbaNpc("cabeca")
end)

abaDevolve.Activated:Connect(function()
	mudarSubAbaNpc("devolve")
end)

btnTodos.Activated:Connect(function()
	local ligar = not todosSelecionados()
	if not ligar then
		autoAtivo = false
	end
	for _, dados in pairs(bots) do
		selecionarNpc(dados, ligar)
	end
	atualizarTudoNpc()
end)

btnAuto.Activated:Connect(function()
	autoAtivo = not autoAtivo
	if autoAtivo then
		for _, dados in pairs(bots) do
			autoPegar(dados)
		end
	end
	atualizarTextosNpc()
end)

---------------- AIMBOT NPC E ESP NPC ----------------
;(function()
	local NOME_AIM = "AimNpcHub7W7"
	local NOME_ESPNPC = "EspNpcHub7W7"
	local FOV = 100 -- raio do circulo em pixels
	local SUAVIDADE = 0.581
	local PREVISAO = 0.02
	local LARANJA = Color3.fromRGB(255, 130, 0)

	pcall(function() RunService:UnbindFromRenderStep(NOME_AIM) end)
	pcall(function() RunService:UnbindFromRenderStep(NOME_ESPNPC) end)

	---------------- AIMBOT ----------------
	local circulo = novo("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.fromOffset(FOV * 2, FOV * 2),
		BackgroundTransparency = 1,
		Visible = false
	}, espGui)
	canto(circulo, FOV)
	borda(circulo, Color3.fromRGB(128, 0, 128), 2)

	local btnAim = criarBotaoNpc({
		Size = UDim2.new(1, -12, 0, 26),
		Position = UDim2.fromOffset(6, subAbaNpc == "cabeca" and 66 or 36),
		BackgroundColor3 = botaoCinza,
		Text = "Aimbot NPC: OFF",
	}, painelNpc)

	abaCabeca.Activated:Connect(function()
		btnAim.Position = UDim2.fromOffset(6, 66)
	end)
	abaDevolve.Activated:Connect(function()
		btnAim.Position = UDim2.fromOffset(6, 36)
	end)

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Blacklist

	local function mirar()
		local cam = workspace.CurrentCamera
		local centro = cam.ViewportSize / 2
		local origem = cam.CFrame.Position
		local menor = FOV
		local alvo = nil
		params.FilterDescendantsInstances = {player.Character}

		for modelo, dados in pairs(bots) do
			local cabeca = modelo:FindFirstChild("Head")
			local raiz = modelo:FindFirstChild("HumanoidRootPart")
			if cabeca and raiz and dados.humanoide.Health > 0 then
				local pos = cabeca.Position + raiz.AssemblyLinearVelocity * PREVISAO
				local tela, visivel = cam:WorldToViewportPoint(pos)
				if visivel then
					local dist = (Vector2.new(tela.X, tela.Y) - centro).Magnitude
					if dist < menor then
						local hit = workspace:Raycast(origem, (pos - origem) * 1.1, params)
						if hit and hit.Instance:IsDescendantOf(modelo) then
							menor = dist
							alvo = pos
						end
					end
				end
			end
		end

		if alvo then
			local cf = cam.CFrame
			local direcao = (alvo - cf.Position).Unit
			local nova = cf.LookVector:Lerp(direcao, SUAVIDADE)
			cam.CFrame = CFrame.new(cf.Position, cf.Position + nova)
		end
	end

	local mirando = false
	btnAim.Activated:Connect(function()
		mirando = not mirando
		circulo.Visible = mirando
		btnAim.Text = mirando and "Aimbot NPC: ON" or "Aimbot NPC: OFF"
		btnAim.BackgroundColor3 = mirando and botaoVerde or botaoCinza
		if mirando then
			RunService:BindToRenderStep(NOME_AIM, Enum.RenderPriority.Camera.Value + 1, mirar)
		else
			RunService:UnbindFromRenderStep(NOME_AIM)
		end
	end)

	---------------- ESP NPC ----------------
	local marcas = {}

	local function criarMarca(modelo)
		local quadro = novo("Frame", { BackgroundTransparency = 1, Visible = false }, espGui)
		borda(quadro, LARANJA, 1)
		local linha = novo("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = LARANJA,
			BorderSizePixel = 0,
			Visible = false
		}, espGui)
		local nome = novo("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 1),
			Size = UDim2.fromOffset(150, 14),
			BackgroundTransparency = 1,
			Text = modelo.Name,
			TextColor3 = LARANJA,
			TextSize = 12,
			Font = Enum.Font.GothamBold,
			TextStrokeTransparency = 0.3,
			Visible = false
		}, espGui)
		local m = { quadro = quadro, linha = linha, nome = nome }
		marcas[modelo] = m
		return m
	end

	local function apagarMarca(modelo)
		local m = marcas[modelo]
		if not m then return end
		m.quadro:Destroy()
		m.linha:Destroy()
		m.nome:Destroy()
		marcas[modelo] = nil
	end

	local function mostrar(m, sim)
		m.quadro.Visible = sim
		m.linha.Visible = sim
		m.nome.Visible = sim
	end

	local function atualizarEspNpc()
		local cam = workspace.CurrentCamera
		local meio = cam.ViewportSize.X / 2

		for modelo in pairs(marcas) do
			if not bots[modelo] then apagarMarca(modelo) end
		end

		for modelo in pairs(bots) do
			local m = marcas[modelo] or criarMarca(modelo)
			local raiz = modelo:FindFirstChild("HumanoidRootPart")
			local centro, naFrente
			if raiz then
				centro, naFrente = cam:WorldToViewportPoint(raiz.Position)
			end

			if naFrente then
				local cima = cam:WorldToViewportPoint(raiz.Position + Vector3.new(0, 3, 0))
				local baixo = cam:WorldToViewportPoint(raiz.Position - Vector3.new(0, 3.2, 0))
				local altura = math.abs(baixo.Y - cima.Y)
				local largura = altura * 0.6

				m.quadro.Position = UDim2.fromOffset(centro.X - largura / 2, cima.Y)
				m.quadro.Size = UDim2.fromOffset(largura, altura)
				m.nome.Position = UDim2.fromOffset(centro.X, cima.Y - 2)

				local dx = centro.X - meio
				local dy = cima.Y - 16
				m.linha.Position = UDim2.fromOffset(meio + dx / 2, dy / 2)
				m.linha.Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy), 1)
				m.linha.Rotation = math.deg(math.atan2(dy, dx))
				mostrar(m, true)
			else
				mostrar(m, false)
			end
		end
	end

	local cartaoNpc = caixa(painelEsp, 17, 114, 273, 62, Color3.fromRGB(62, 62, 65), 0.3, 14)
	texto(cartaoNpc, "esp npc", 13, 12, 180, 18, 13, branco, Enum.Font.GothamBold)
	texto(cartaoNpc, "Mostra os NPCs.", 13, 33, 200, 15, 11, cinza, Enum.Font.GothamMedium)

	local chaveNpc = novo("TextButton", {
		Position = UDim2.fromOffset(215, 11),
		Size = UDim2.fromOffset(46, 22),
		BackgroundColor3 = botaoCinza,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = ""
	}, cartaoNpc)
	canto(chaveNpc, 11)
	local bolinhaNpc = caixa(chaveNpc, 2, 2, 28, 18, branco, 0, 9)

	local espNpcLigado = false
	chaveNpc.Activated:Connect(function()
		espNpcLigado = not espNpcLigado
		if espNpcLigado then
			RunService:BindToRenderStep(NOME_ESPNPC, Enum.RenderPriority.Camera.Value + 2, atualizarEspNpc)
		else
			RunService:UnbindFromRenderStep(NOME_ESPNPC)
			for modelo in pairs(marcas) do
				apagarMarca(modelo)
			end
		end
		TweenService:Create(chaveNpc, TweenInfo.new(0.15), {
			BackgroundColor3 = espNpcLigado and botaoVerde or botaoCinza
		}):Play()
		TweenService:Create(bolinhaNpc, TweenInfo.new(0.15), {
			Position = UDim2.fromOffset(espNpcLigado and 16 or 2, 2)
		}):Play()
	end)
end)()

---------------- TROCA DE ABAS ----------------
local function trocarAba(nome)
	painelEsp.Visible = nome == "esp"
	painelJog.Visible = nome == "jog"
	painelGun.Visible = nome == "gun"
	painelNpc.Visible = nome == "npc"

	abaEsp.BackgroundTransparency = nome == "esp" and 0.35 or 1
	abaJog.BackgroundTransparency = nome == "jog" and 0.35 or 1
	abaGun.BackgroundTransparency = nome == "gun" and 0.35 or 1
	abaNpc.BackgroundTransparency = nome == "npc" and 0.35 or 1

	if nome == "jog" then
		atualizarLista()
	elseif nome == "npc" then
		atualizarTudoNpc()
	end
end

abaEsp.Activated:Connect(function() trocarAba("esp") end)
abaJog.Activated:Connect(function() trocarAba("jog") end)
abaGun.Activated:Connect(function() trocarAba("gun") end)
abaNpc.Activated:Connect(function() trocarAba("npc") end)
trocarAba("esp")

Players.PlayerRemoving:Connect(function(plr)
	apagar(plr)
	if espiando == plr then pararDeEspiar() end
	if linhas[plr] then
		linhas[plr].quadro:Destroy()
		linhas[plr] = nil
	end
end)

task.spawn(function()
	while gui.Parent do
		if espiando then
			local char = espiando.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if hum and camera.CameraSubject ~= hum then
				camera.CameraSubject = hum
			end
		end
		if janela.Visible and painelJog.Visible then
			atualizarLista()
		end
		task.wait(0.2)
	end
end)

-- perfil
local avatar = novo("ImageLabel", {
	Position = UDim2.fromOffset(12, 378),
	Size = UDim2.fromOffset(37, 37),
	BackgroundColor3 = Color3.fromRGB(50, 50, 52),
	BorderSizePixel = 0,
	Image = "rbxthumb://type=AvatarHeadShot&id=" .. player.UserId .. "&w=150&h=150"
}, conteudo)
canto(avatar, 19)

texto(conteudo, player.DisplayName, 62, 380, 130, 17, 12, branco, Enum.Font.GothamBold)
texto(conteudo, player.Name, 62, 398, 130, 14, 11, cinza, Enum.Font.GothamMedium)

-- botão abrir/fechar
local abrir = novo("ImageButton", {
	Position = UDim2.new(0.34, 0, 0, 2),
	Size = UDim2.fromOffset(50, 50),
	BackgroundColor3 = Color3.fromRGB(40, 45, 55),
	BorderSizePixel = 0,
	AutoButtonColor = false,
	Image = imagem(ID_BOTAO)
}, gui)
canto(abrir, 10)
borda(abrir, Color3.fromRGB(70, 160, 255), 2)

local escala = novo("UIScale", {}, janela)
local grande = false
local minimizado = false

local function ajustar()
	local tela = camera.ViewportSize
	local base = math.min(tela.Y * 0.79 / A, tela.X * 0.6 / L)
	if grande then
		base = math.min(tela.Y * 0.95 / A, tela.X * 0.9 / L)
	end
	escala.Scale = base
	janela.Position = UDim2.new(0.5, 0, 0.5, -A * base / 2)
end

ajustar()
camera:GetPropertyChangedSignal("ViewportSize"):Connect(ajustar)

fechar.Activated:Connect(function()
	janela.Visible = false
end)

maximizar.Activated:Connect(function()
	grande = not grande
	ajustar()
end)

minimizar.Activated:Connect(function()
	minimizado = not minimizado
	TweenService:Create(janela, TweenInfo.new(0.2), {
		Size = UDim2.fromOffset(L, minimizado and 46 or A)
	}):Play()
end)

-- arrastar
local function ehToque(input)
	return input.UserInputType == Enum.UserInputType.Touch
		or input.UserInputType == Enum.UserInputType.MouseButton1
end

local function arrastavel(pegador, alvo, aoClicar)
	local toque, inicio, posInicial, moveu

	pegador.InputBegan:Connect(function(input)
		if ehToque(input) then
			toque = input
			inicio = input.Position
			posInicial = alvo.Position
			moveu = false
		end
	end)

	UIS.InputChanged:Connect(function(input)
		if not toque then return end
		if input == toque or input.UserInputType == Enum.UserInputType.MouseMovement then
			local d = input.Position - inicio
			if d.Magnitude > 8 then moveu = true end
			if moveu then
				alvo.Position = UDim2.new(
					posInicial.X.Scale, posInicial.X.Offset + d.X,
					posInicial.Y.Scale, posInicial.Y.Offset + d.Y
				)
			end
		end
	end)

	UIS.InputEnded:Connect(function(input)
		if not toque then return end
		if input == toque or input.UserInputType == Enum.UserInputType.MouseButton1 then
			toque = nil
			if not moveu and aoClicar then aoClicar() end
		end
	end)
end

arrastavel(topo, janela)
arrastavel(abrir, abrir, function()
	janela.Visible = not janela.Visible
end)

-- som ao tocar na interface
UIS.InputBegan:Connect(function(input)
	if not ehToque(input) then return end
	for _, obj in ipairs(playerGui:GetGuiObjectsAtPosition(input.Position.X, input.Position.Y)) do
		if obj:IsDescendantOf(gui) then
			SoundService:PlayLocalSound(somClique)
			break
		end
	end
end)

-- som de morte aleatório
local function prepararPersonagem(personagem)
	local humanoid = personagem:WaitForChild("Humanoid", 10)
	if not humanoid then return end
	humanoid.Died:Connect(function()
		SoundService:PlayLocalSound(sonsMorte[math.random(1, #sonsMorte)])
	end)
end

if player.Character then
	task.spawn(prepararPersonagem, player.Character)
end
player.CharacterAdded:Connect(prepararPersonagem)

---------------- ABAS ADM, SEM ARVORE E TARGET ----------------
;(function()
	local TeleportService = game:GetService("TeleportService")
	local HttpService = game:GetService("HttpService")
	local StarterGui = game:GetService("StarterGui")

	local function avisar(titulo, msg)
		pcall(function()
			StarterGui:SetCore("SendNotification", { Title = titulo, Text = msg, Duration = 5 })
		end)
	end

	-- abas laterais
	local abaAdm = criarAba(178, "adm")
	borda(caixa(abaAdm, 12, 9, 15, 15, branco, 1, 8), branco, 1.5)
	caixa(abaAdm, 19, 12, 1, 5, branco, 0)
	caixa(abaAdm, 19, 16, 4, 1, branco, 0)

	local abaArvore = criarAba(210, "sem arvore")
	caixa(abaArvore, 12, 7, 15, 13, branco, 0, 7)
	caixa(abaArvore, 18, 19, 3, 8, branco, 0)

	local function criarPainel(titulo)
		local p = caixa(conteudo, 202, 46, 307, 375, Color3.fromRGB(45, 45, 48), 0.5, 10)
		texto(p, titulo, 17, 14, 270, 20, 12, branco, Enum.Font.GothamBold)
		p.Visible = false
		return p
	end

	local painelAdm = criarPainel("ADM")
	local painelArvore = criarPainel("Sem arvore")

	local function criarCartao(painel, y, nome, descricao, rotulo)
		local c = caixa(painel, 17, y, 273, 62, Color3.fromRGB(62, 62, 65), 0.3, 14)
		texto(c, nome, 13, 12, 170, 18, 13, branco, Enum.Font.GothamBold)
		texto(c, descricao, 13, 33, 175, 15, 11, cinza, Enum.Font.GothamMedium)
		local b = novo("TextButton", {
			Position = UDim2.fromOffset(195, 17),
			Size = UDim2.fromOffset(66, 28),
			BackgroundColor3 = botaoCinza,
			BorderSizePixel = 0,
			Text = rotulo,
			TextSize = 11,
			TextColor3 = branco,
			Font = Enum.Font.GothamBold
		}, c)
		canto(b, 8)
		return b
	end

	---------------- TEST ADM ----------------
	local tempoGui = novo("ScreenGui", {
		Name = "TestAdmGui",
		ResetOnSpawn = false,
		DisplayOrder = 50,
		IgnoreGuiInset = true
	}, playerGui)

	local mostrador = novo("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 2),
		Size = UDim2.fromOffset(90, 26),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.3,
		TextColor3 = Color3.new(1, 1, 1),
		Font = Enum.Font.GothamBold,
		TextSize = 18,
		Text = "--:--",
		Visible = false
	}, tempoGui)
	canto(mostrador, 6)

	local function lerTexto(obj)
		local t = nil
		if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
			t = obj.Text
		elseif obj:IsA("StringValue") then
			t = obj.Value
		end
		if not t then return nil end
		return limpo(t)
	end

	local function pegarTempo(t)
		return string.match(t, "%d+%s*:%s*%d%d%s*:%s*%d%d")
			or string.match(t, "%d+%s*:%s*%d%d")
	end

	local function corDoTempo(tempo)
		local total = 0
		for parte in string.gmatch(tempo, "%d+") do
			total = total * 60 + tonumber(parte)
		end
		local minutos = total / 60
		if minutos < 15 then
			return Color3.fromRGB(255, 60, 60)
		elseif minutos < 35 then
			return Color3.fromRGB(255, 220, 50)
		end
		return Color3.fromRGB(70, 255, 100)
	end

	local function temIncidente(t)
		return string.find(string.lower(t), "incidente", 1, true) ~= nil
	end

	local function nota(obj)
		if temIncidente(lerTexto(obj)) then return 10 end
		local pai = obj.Parent
		for nivel = 1, 4 do
			if not pai or pai == workspace then break end
			if temIncidente(pai.Name) then return 10 - nivel end
			for _, outro in ipairs(pai:GetDescendants()) do
				local t = lerTexto(outro)
				if t and temIncidente(t) then
					return 10 - nivel
				end
			end
			pai = pai.Parent
		end
		return 0
	end

	local function procurar()
		local melhor, melhorNota = nil, -1
		for _, obj in ipairs(workspace:GetDescendants()) do
			local t = lerTexto(obj)
			if t and pegarTempo(t) then
				local n = nota(obj)
				if n > melhorNota then
					melhor, melhorNota = obj, n
				end
			end
		end
		return melhor, melhorNota
	end

	local alvo, alvoNota, ultimaBusca, mostrando = nil, -1, 0, false

	local conexao
	conexao = RunService.Heartbeat:Connect(function()
		if not tempoGui.Parent then
			conexao:Disconnect()
			return
		end
		if not mostrando then return end

		local t = alvo and alvo:IsDescendantOf(workspace) and lerTexto(alvo)
		local tempo = t and pegarTempo(t)
		local espera = tempo and 3 or 0.5

		if (not tempo or alvoNota <= 0) and os.clock() - ultimaBusca >= espera then
			alvo, alvoNota = procurar()
			ultimaBusca = os.clock()
			t = alvo and lerTexto(alvo)
			tempo = t and pegarTempo(t)
		end

		mostrador.Text = tempo or "--:--"
		mostrador.TextColor3 = tempo and corDoTempo(tempo) or Color3.new(1, 1, 1)
	end)

	local btnTeste = criarCartao(painelAdm, 44, "test adm", "Mostra o tempo sem incidente.", "OFF")
	btnTeste.Activated:Connect(function()
		mostrando = not mostrando
		mostrador.Visible = mostrando
		ultimaBusca = 0
		btnTeste.Text = mostrando and "ON" or "OFF"
		btnTeste.BackgroundColor3 = mostrando and botaoVerde or botaoCinza
	end)

	---------------- DOWLO ----------------
	local ocupado = false

	local function listarServidores()
		local url = "https://games.roblox.com/v1/games/" .. game.PlaceId
			.. "/servers/Public?sortOrder=Desc&excludeFullGames=true&limit=100"
		local ok, dados = pcall(function()
			return HttpService:JSONDecode(game:HttpGet(url))
		end)
		local lista = {}
		if ok and dados and dados.data then
			for _, s in ipairs(dados.data) do
				if s.id ~= game.JobId and s.playing < s.maxPlayers then
					table.insert(lista, s.id)
				end
			end
		end
		return lista
	end

	local function teleportar()
		if ocupado then return end
		ocupado = true
		task.delay(8, function() ocupado = false end)

		avisar("Dowlo", "procurando servidor...")
		local lista = listarServidores()

		local ok, erro = pcall(function()
			if #lista > 0 then
				TeleportService:TeleportToPlaceInstance(game.PlaceId, lista[math.random(1, #lista)], player)
			else
				TeleportService:Teleport(game.PlaceId, player)
			end
		end)

		if not ok then
			ocupado = false
			avisar("Dowlo", "erro: " .. tostring(erro))
		end
	end

	local falha
	falha = TeleportService.TeleportInitFailed:Connect(function(quem, _, mensagem)
		if not tempoGui.Parent then
			falha:Disconnect()
			return
		end
		if quem == player then
			ocupado = false
			avisar("Dowlo", "falhou: " .. tostring(mensagem) .. ". clique de novo")
		end
	end)

	criarCartao(painelAdm, 114, "Dowlo", "Vai para outro servidor.", "ir").Activated:Connect(teleportar)

	---------------- CORTA ARVORE ----------------
	local cortando = false

	local function nomeArvore(obj)
		local n = string.gsub(string.lower(obj.Name), "street", "")
		return string.find(n, "tree", 1, true) ~= nil
	end

	local function juntarArvores(pai, lista)
		for _, obj in ipairs(pai:GetChildren()) do
			local ignorar = obj:IsA("Terrain") or obj:IsA("Camera")
				or (obj:IsA("Model") and Players:GetPlayerFromCharacter(obj))
			if not ignorar then
				if nomeArvore(obj) then
					table.insert(lista, obj)
				else
					local temParte = false
					if obj:IsA("Model") then
						for _, filho in ipairs(obj:GetChildren()) do
							if filho:IsA("BasePart") and nomeArvore(filho) then
								temParte = true
								break
							end
						end
					end
					if temParte then
						table.insert(lista, obj)
					else
						juntarArvores(obj, lista)
					end
				end
			end
		end
	end

	local btnCortar = criarCartao(painelArvore, 44, "corta arvore", "Remove as arvores do mapa.", "cortar")
	btnCortar.Activated:Connect(function()
		if cortando then return end
		cortando = true
		btnCortar.BackgroundColor3 = botaoVerde
		task.spawn(function()
			local lista = {}
			juntarArvores(workspace, lista)
			for _, obj in ipairs(lista) do
				if obj.Parent then
					obj:Destroy()
					task.wait(0.1)
				end
			end
			avisar("Sem arvore", #lista .. " arvores removidas")
			btnCortar.BackgroundColor3 = botaoCinza
			cortando = false
		end)
	end)

	---------------- ABA TARGET ----------------
	local abaAlvo = criarAba(242, "target")
	borda(caixa(abaAlvo, 12, 9, 15, 15, branco, 1, 8), branco, 1.5)
	caixa(abaAlvo, 18, 15, 3, 3, branco, 0, 2)

	local painelAlvo = criarPainel("Target")
	local alvoEscolhido = nil
	local focado = false
	local SEM_FOTO = "rbxassetid://10818605405"

	local foto = novo("ImageLabel", {
		Position = UDim2.fromOffset(17, 44),
		Size = UDim2.fromOffset(90, 90),
		BackgroundColor3 = Color3.fromRGB(30, 30, 30),
		BorderSizePixel = 0,
		Image = SEM_FOTO
	}, painelAlvo)
	canto(foto, 10)

	local busca = novo("TextBox", {
		Position = UDim2.fromOffset(117, 44),
		Size = UDim2.fromOffset(173, 30),
		BackgroundColor3 = Color3.fromRGB(62, 62, 65),
		BorderSizePixel = 0,
		ClearTextOnFocus = false,
		PlaceholderText = "Pesquisar @target...",
		PlaceholderColor3 = cinza,
		Text = "",
		TextColor3 = branco,
		TextSize = 12,
		Font = Enum.Font.Gotham
	}, painelAlvo)
	canto(busca, 8)

	local info = texto(painelAlvo, "UserID:\nDisplay:\nEntrou:", 17, 146, 273, 60, 13, branco, Enum.Font.GothamMedium)
	info.TextYAlignment = Enum.TextYAlignment.Top

	local resultados = novo("ScrollingFrame", {
		Position = UDim2.fromOffset(117, 76),
		Size = UDim2.fromOffset(173, 110),
		BackgroundColor3 = Color3.fromRGB(20, 20, 22),
		BorderSizePixel = 0,
		ScrollBarThickness = 4,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		ZIndex = 5,
		Visible = false
	}, painelAlvo)
	novo("UIListLayout", { Padding = UDim.new(0, 2) }, resultados)

	local botaoFocus = nil

	local function atualizarBotaoFocus()
		if not botaoFocus then return end
		botaoFocus.Text = focado and "FOCUS: ON" or "FOCUS"
		botaoFocus.BackgroundColor3 = focado and botaoVerde or botaoAzul
	end

	local function pararFocus()
		focado = false
		atualizarBotaoFocus()
	end

	local function pegarPush()
		local achado = nil
		pcall(function()
			local backpack = player:FindFirstChildOfClass("Backpack")
			local char = player.Character
			if backpack and backpack:FindFirstChild("Push") then
				local tool = backpack.Push
				if char then
					tool.Parent = char
				end
				achado = tool
			end
			for _, v in ipairs(Players:GetPlayers()) do
				if v.Character and v.Character:FindFirstChild("Push") then
					achado = v.Character.Push
				end
			end
		end)
		return achado
	end

	local function empurrarAlvo(alvoPlr)
		local pushObj = pegarPush()
		if pushObj and alvoPlr and alvoPlr.Character then
			pcall(function()
				if pushObj:FindFirstChild("PushTool") then
					pushObj.PushTool:FireServer(alvoPlr.Character)
				end
			end)
		end
		local char = player.Character
		local backpack = player:FindFirstChildOfClass("Backpack")
		if char and backpack and char:FindFirstChild("Push") then
			char.Push.Parent = backpack
		end
		if char and backpack then
			for _, nomeFerramenta in ipairs({ "ModdedPush", "ClickTarget", "potion" }) do
				local item = char:FindFirstChild(nomeFerramenta)
				if item then
					item.Parent = backpack
					item.Parent = char
				end
			end
		end
	end

	local function escolher(p)
		if focado then
			pararFocus()
		end
		alvoEscolhido = p
		resultados.Visible = false
		if not p then
			busca.Text = ""
			info.Text = "UserID:\nDisplay:\nEntrou:"
			foto.Image = SEM_FOTO
			return
		end
		busca.Text = p.Name
		info.Text = "UserID: " .. p.UserId
			.. "\nDisplay: " .. p.DisplayName
			.. "\nEntrou: " .. os.date("%d-%m-%Y", os.time() - p.AccountAge * 86400)
		foto.Image = "rbxthumb://type=AvatarHeadShot&id=" .. p.UserId .. "&w=150&h=150"
	end

	local function listar()
		for _, f in ipairs(resultados:GetChildren()) do
			if f:IsA("TextButton") then f:Destroy() end
		end

		local q = string.lower((string.gsub(busca.Text, "^@", "")))
		local achou = false
		if q ~= "" then
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= player and (string.find(string.lower(p.Name), q, 1, true)
					or string.find(string.lower(p.DisplayName), q, 1, true)) then
					achou = true
					local item = novo("TextButton", {
						Size = UDim2.new(1, -6, 0, 24),
						BackgroundColor3 = botaoCinza,
						BorderSizePixel = 0,
						Text = p.DisplayName .. " (@" .. p.Name .. ")",
						TextColor3 = branco,
						TextSize = 11,
						Font = Enum.Font.Gotham,
						TextTruncate = Enum.TextTruncate.AtEnd,
						ZIndex = 6
					}, resultados)
					item.Activated:Connect(function() escolher(p) end)
				end
			end
		end
		resultados.Visible = achou
	end

	busca:GetPropertyChangedSignal("Text"):Connect(function()
		if busca:IsFocused() then listar() end
	end)
	busca.Focused:Connect(listar)
	busca.FocusLost:Connect(function()
		task.delay(0.25, function()
			if not busca:IsFocused() then resultados.Visible = false end
		end)
	end)

	local function botaoAlvo(y, rotulo)
		local b = novo("TextButton", {
			Position = UDim2.fromOffset(17, y),
			Size = UDim2.fromOffset(273, 34),
			BackgroundColor3 = botaoAzul,
			BorderSizePixel = 0,
			Text = rotulo,
			TextColor3 = branco,
			TextSize = 13,
			Font = Enum.Font.GothamBold
		}, painelAlvo)
		canto(b, 8)
		return b
	end

	botaoAlvo(220, "Teleport").Activated:Connect(function()
		local p = alvoEscolhido
		if not p then
			avisar("Target", "escolha um jogador")
			return
		end
		task.spawn(function()
			for _ = 1, 30 do
				local raiz = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
				local destino = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
				if not raiz or not destino then return end
				raiz.AssemblyLinearVelocity = Vector3.zero
				raiz.CFrame = CFrame.new(destino.Position + Vector3.new(0, 2, 0))
				task.wait()
			end
		end)
	end)

	botaoFocus = botaoAlvo(262, "FOCUS")
	botaoFocus.Activated:Connect(function()
		if focado then
			pararFocus()
			return
		end
		local p = alvoEscolhido
		if not p then
			avisar("Target", "escolha um jogador")
			return
		end
		focado = true
		atualizarBotaoFocus()
	end)

	task.spawn(function()
		while gui.Parent do
			if focado and alvoEscolhido then
				if alvoEscolhido.Parent ~= Players then
					escolher(nil)
					avisar("Target", "o jogador saiu")
				else
					pcall(function()
						local minhaRaiz = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
						local alvoRaiz = alvoEscolhido.Character and alvoEscolhido.Character:FindFirstChild("HumanoidRootPart")
						if minhaRaiz and alvoRaiz then
							minhaRaiz.AssemblyLinearVelocity = Vector3.zero
							minhaRaiz.CFrame = CFrame.new(alvoRaiz.Position) + Vector3.new(0, 2, 0)
						end
						empurrarAlvo(alvoEscolhido)
					end)
				end
			end
			task.wait(0.2)
		end
	end)

	Players.PlayerRemoving:Connect(function(p)
		if p == alvoEscolhido then
			escolher(nil)
			avisar("Target", "o jogador saiu")
		end
	end)

	---------------- ABA FLYSEAT ----------------
	local painelFly = criarPainel("flyseat")
	local abaFly = criarAba(274, "flyseat")
	caixa(abaFly, 13, 8, 3, 11, branco, 0, 1)
	caixa(abaFly, 13, 18, 14, 3, branco, 0, 1)
	caixa(abaFly, 15, 21, 2, 6, branco, 0)
	caixa(abaFly, 24, 21, 2, 6, branco, 0)

	;(function()
		if _G.BancoVoadorLimpar then
			pcall(_G.BancoVoadorLimpar)
		end

		local IMAGEM_BANCO = imagem(128992102672934)
		local banco = nil
		local posicao = nil
		local velocidade = 5 -- TPWalk: 1 = 10 studs por segundo
		local conexoes = {}
		local controles = nil

		task.spawn(function()
			pcall(function()
				local modulo = player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule", 5)
				controles = require(modulo):GetControls()
			end)
		end)

		local btnFly = criarCartao(painelFly, 44, "Banco Voador", "Voa sentado no banco.", "OFF")

		local function pintar()
			btnFly.Text = banco and "ON" or "OFF"
			btnFly.BackgroundColor3 = banco and botaoVerde or botaoCinza
		end

		local function pegarPersonagem()
			local char = player.Character
			if not char then
				return nil, nil
			end
			return char:FindFirstChildOfClass("Humanoid"), char:FindFirstChild("HumanoidRootPart")
		end

		local function removerBanco()
			if not banco then
				return
			end
			banco:Destroy()
			banco = nil
			pintar()

			local hum, root = pegarPersonagem()
			if hum and root then
				hum.AutoRotate = true
				hum.Sit = false
				hum:ChangeState(Enum.HumanoidStateType.Jumping)
				local olhar = root.CFrame.LookVector
				local reto = Vector3.new(olhar.X, 0, olhar.Z)
				if reto.Magnitude > 0.01 then
					root.CFrame = CFrame.new(root.Position, root.Position + reto)
				end
			end
		end

		local function criarBanco()
			removerBanco()

			local hum, root = pegarPersonagem()
			if not hum or not root or hum.Health <= 0 then
				return
			end

			banco = novo("Seat", {
				Name = "BancoVoador",
				Size = Vector3.new(2, 1, 2),
				Color = Color3.new(1, 1, 1),
				Material = Enum.Material.SmoothPlastic,
				TopSurface = Enum.SurfaceType.Smooth,
				BottomSurface = Enum.SurfaceType.Smooth,
				Anchored = true,
				CanCollide = false,
				Disabled = true
			}, nil)

			for _, face in ipairs(Enum.NormalId:GetEnumItems()) do
				novo("Decal", { Face = face, Texture = IMAGEM_BANCO }, banco)
			end

			posicao = root.Position - Vector3.new(0, 1.5, 0)
			banco.CFrame = CFrame.new(posicao)
			banco.Parent = workspace

			hum.AutoRotate = false
			hum.Sit = true
			pintar()
		end

		local function lerMovimento(cam, hum)
			if controles then
				local v = controles:GetMoveVector()
				return -v.Z, v.X
			end
			local look = cam.CFrame.LookVector
			local frente = Vector3.new(look.X, 0, look.Z)
			if frente.Magnitude < 0.01 then
				return 0, 0
			end
			return hum.MoveDirection:Dot(frente.Unit), hum.MoveDirection:Dot(cam.CFrame.RightVector)
		end

		table.insert(conexoes, RunService.Heartbeat:Connect(function(dt)
			if not banco then
				return
			end

			local hum, root = pegarPersonagem()
			local cam = workspace.CurrentCamera
			if not hum or not root or not cam or hum.Health <= 0 then
				return
			end

			local frente, lado = lerMovimento(cam, hum)
			local direcao = cam.CFrame.LookVector * frente + cam.CFrame.RightVector * lado
			if direcao.Magnitude > 1 then
				direcao = direcao.Unit
			end

			posicao = posicao + direcao * velocidade * 10 * dt
			banco.CFrame = CFrame.new(posicao) * (cam.CFrame - cam.CFrame.Position)

			if not hum.Sit then
				hum.Sit = true
			end
			root.CFrame = banco.CFrame * CFrame.new(0, 1.5, 0)
			root.AssemblyLinearVelocity = Vector3.new()
			root.AssemblyAngularVelocity = Vector3.new()
		end))

		btnFly.Activated:Connect(function()
			if banco then
				removerBanco()
			else
				criarBanco()
			end
		end)

		local cartaoVel = caixa(painelFly, 17, 114, 273, 62, Color3.fromRGB(62, 62, 65), 0.3, 14)
		local textoVel = texto(cartaoVel, "Velocidade: " .. velocidade, 13, 12, 140, 18, 13, branco, Enum.Font.GothamBold)
		texto(cartaoVel, "Velocidade TPWalk.", 13, 33, 140, 15, 11, cinza, Enum.Font.GothamMedium)

		local function botaoVel(x, rotulo, valor)
			local b = novo("TextButton", {
				Position = UDim2.fromOffset(x, 17),
				Size = UDim2.fromOffset(40, 28),
				BackgroundColor3 = botaoCinza,
				BorderSizePixel = 0,
				Text = rotulo,
				TextSize = 16,
				TextColor3 = branco,
				Font = Enum.Font.GothamBold
			}, cartaoVel)
			canto(b, 8)
			b.Activated:Connect(function()
				velocidade = math.clamp(velocidade + valor, 1, 100)
				textoVel.Text = "Velocidade: " .. velocidade
			end)
		end

		botaoVel(175, "-", -1)
		botaoVel(221, "+", 1)

		-- botao de pular levanta do banco
		table.insert(conexoes, UIS.JumpRequest:Connect(removerBanco))

		-- morreu ou renasceu: o banco some
		table.insert(conexoes, player.CharacterRemoving:Connect(function()
			if banco then
				banco:Destroy()
				banco = nil
				pintar()
			end
		end))

		_G.BancoVoadorLimpar = function()
			for _, conexao in ipairs(conexoes) do
				conexao:Disconnect()
			end
			removerBanco()
		end
	end)()

	---------------- ABA TREM ----------------
	local painelTrem = criarPainel("Trem")
	local abaTrem = criarAba(306, "trem")
	caixa(abaTrem, 11, 9, 17, 13, branco, 0, 3)
	caixa(abaTrem, 13, 23, 4, 4, branco, 0, 2)
	caixa(abaTrem, 22, 23, 4, 4, branco, 0, 2)

	;(function()
		if _G.TremLimpar then
			pcall(_G.TremLimpar)
		end

		local conexoes = {}
		local function ligarSinal(sinal, fn)
			table.insert(conexoes, sinal:Connect(fn))
		end

		---------------- TRAIN INVISIBLE ----------------
		local invisivel = false
		local originais = {}
		local trens = {}

		local function nomeDeTrem(nome)
			local n = string.lower(nome)
			n = string.gsub(n, "training", "")
			n = string.gsub(n, "trainer", "")
			return string.find(n, "train", 1, true) ~= nil or string.find(n, "trem", 1, true) ~= nil
		end

		-- procura o modelo inteiro (o mais de fora com nome de trem)
		local function procurarTrens(pai, lista)
			for _, obj in ipairs(pai:GetChildren()) do
				local ignorar = obj:IsA("Terrain") or obj:IsA("Camera")
					or (obj:IsA("Model") and Players:GetPlayerFromCharacter(obj))
				if not ignorar then
					if (obj:IsA("Model") or obj:IsA("BasePart")) and nomeDeTrem(obj.Name) then
						table.insert(lista, obj)
					else
						procurarTrens(obj, lista)
					end
				end
			end
		end

		local pecas = {} -- partes do trem que tinham colisao
		local bordas = {}
		local totalBordas = 0

		local function guardar(obj, props)
			if originais[obj] then return false end
			local antes = {}
			for prop, valor in pairs(props) do
				antes[prop] = obj[prop]
				obj[prop] = valor
			end
			originais[obj] = antes
			return true
		end

		-- borda branca (aparece mesmo com o trem invisivel)
		local function contornar(obj, grossura)
			local b = novo("SelectionBox", {
				Adornee = obj,
				Color3 = Color3.new(1, 1, 1),
				LineThickness = grossura,
				SurfaceTransparency = 1
			}, espGui)
			table.insert(bordas, b)
		end

		local function esconder(obj)
			if obj:IsA("BasePart") then
				local colidia = obj.CanCollide
				local novoDado = guardar(obj, { Transparency = 1, CanCollide = false, CanQuery = false })
				if novoDado and colidia then
					table.insert(pecas, obj)
				end
				if novoDado and obj.Size.Magnitude >= 10 and totalBordas < 80 then
					totalBordas = totalBordas + 1
					contornar(obj, 0.05)
				end
			elseif obj:IsA("Decal") then
				guardar(obj, { Transparency = 1 })
			elseif obj:IsA("ParticleEmitter") or obj:IsA("Beam") or obj:IsA("Trail")
				or obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Light")
				or obj:IsA("SurfaceGui") or obj:IsA("BillboardGui") then
				guardar(obj, { Enabled = false })
			end
		end

		local function restaurar()
			for obj, antes in pairs(originais) do
				for prop, valor in pairs(antes) do
					pcall(function() obj[prop] = valor end)
				end
			end
			originais = {}
			pecas = {}
			for _, b in ipairs(bordas) do
				b:Destroy()
			end
			bordas = {}
			totalBordas = 0
		end

		-- so as pecas coladas em voce tem colisao; o resto deixa o tiro passar
		ligarSinal(RunService.Stepped, function()
			if not invisivel then return end
			local raiz = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			if not raiz then return end
			local pos = raiz.Position
			local alcance = 5 + raiz.AssemblyLinearVelocity.Magnitude * 0.1
			for _, peca in ipairs(pecas) do
				if peca.Parent then
					local r = peca.CFrame:PointToObjectSpace(pos)
					local m = peca.Size / 2
					local fora = Vector3.new(
						math.max(math.abs(r.X) - m.X, 0),
						math.max(math.abs(r.Y) - m.Y, 0),
						math.max(math.abs(r.Z) - m.Z, 0)
					)
					local perto = fora.Magnitude <= alcance
					if peca.CanCollide ~= perto then
						peca.CanCollide = perto
						peca.CanQuery = perto
					end
				end
			end
		end)

		local btnTrem = criarCartao(painelTrem, 38, "Trem invisível", "Com borda branca.", "OFF")

		btnTrem.Activated:Connect(function()
			if invisivel then
				invisivel = false
				restaurar()
			else
				trens = {}
				procurarTrens(workspace, trens)
				if #trens == 0 then
					avisar("Trem", "nenhum trem encontrado")
					return
				end
				invisivel = true
				for _, trem in ipairs(trens) do
					contornar(trem, 0.2)
					esconder(trem)
					for _, obj in ipairs(trem:GetDescendants()) do
						esconder(obj)
					end
				end
				avisar("Trem", #trens .. " trem(ns) invisível")
			end
			btnTrem.Text = invisivel and "ON" or "OFF"
			btnTrem.BackgroundColor3 = invisivel and botaoVerde or botaoCinza
		end)

		-- pecas novas do trem tambem somem
		ligarSinal(workspace.DescendantAdded, function(obj)
			if not invisivel then return end
			for _, trem in ipairs(trens) do
				if obj == trem or obj:IsDescendantOf(trem) then
					esconder(obj)
					return
				end
			end
		end)

		---------------- PROXIMITY PROMPTS ----------------
		local coletando = false
		local rodada = 0
		local prompts = {}
		local grupos = {}
		local ignorados = {}

		local btnColetar = criarCartao(painelTrem, 106, "Coleta automática", "Teleporta e pega tudo.", "OFF")

		local function criarColunaPrompt(x, titulo, cor)
			texto(painelTrem, titulo, x + 4, 200, 140, 18, 12, cor, Enum.Font.GothamBold)
			local lista = novo("ScrollingFrame", {
				Position = UDim2.fromOffset(x, 220),
				Size = UDim2.fromOffset(148, 119),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ScrollBarThickness = 3,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				CanvasSize = UDim2.new()
			}, painelTrem)
			novo("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.Name }, lista)
			return lista
		end

		local listaColetar = criarColunaPrompt(4, "Teleportar", VERDE)
		local listaIgnorar = criarColunaPrompt(155, "Não pegar", VERMELHO)
		caixa(painelTrem, 153, 200, 1, 139, Color3.fromRGB(100, 100, 104), 0.3)

		local btnEspPrompt = criarBotaoNpc({
			Size = UDim2.fromOffset(297, 24),
			Position = UDim2.fromOffset(5, 172),
			BackgroundColor3 = botaoCinza,
			Text = "ESP nomes: OFF",
		}, painelTrem)

		local function nomeDoPrompt(p)
			if p.ObjectText ~= "" then
				return p.ObjectText
			end
			local pai = p.Parent
			if pai and pai:IsA("Attachment") then
				pai = pai.Parent
			end
			if not pai then
				return p.Name
			end
			local modelo = pai.Parent
			if modelo and modelo ~= workspace and modelo:IsA("Model") then
				return modelo.Name
			end
			return pai.Name
		end

		---------------- NOMES EM PORTUGUES ----------------
		local FRASES = {
			["snake oil"] = "Óleo de cobra", ["holy water"] = "Água benta", ["gold bar"] = "Barra de ouro",
			["silver bar"] = "Barra de prata", ["gold statue"] = "Estátua de ouro", ["silver statue"] = "Estátua de prata",
			["gold cup"] = "Taça de ouro", ["silver cup"] = "Taça de prata", ["gold plate"] = "Prato de ouro",
			["silver plate"] = "Prato de prata", ["gold watch"] = "Relógio de ouro", ["silver watch"] = "Relógio de prata",
			["gold painting"] = "Quadro de ouro", ["silver painting"] = "Quadro de prata", ["barbed wire"] = "Arame farpado",
			["sheet metal"] = "Chapa de metal", ["first aid kit"] = "Kit de primeiros socorros",
			["revolver ammo"] = "Munição de revólver", ["rifle ammo"] = "Munição de rifle",
			["shotgun shells"] = "Cartuchos de escopeta", ["shotgun ammo"] = "Munição de escopeta",
		}

		local PALAVRAS = {
			coal = "Carvão", bond = "Título", ammo = "Munição", bandage = "Curativo", medkit = "Kit médico",
			revolver = "Revólver", rifle = "Rifle", shotgun = "Escopeta", pistol = "Pistola", gun = "Arma",
			knife = "Faca", sword = "Espada", axe = "Machado", pickaxe = "Picareta", shovel = "Pá",
			hammer = "Martelo", dynamite = "Dinamite", molotov = "Molotov", grenade = "Granada",
			lantern = "Lampião", lamp = "Lâmpada", torch = "Tocha", saddle = "Sela", wheel = "Roda",
			barrel = "Barril", chair = "Cadeira", table = "Mesa", newspaper = "Jornal", book = "Livro",
			crucifix = "Crucifixo", painting = "Quadro", vase = "Vaso", teapot = "Bule", camera = "Câmera",
			key = "Chave", door = "Porta", drawer = "Gaveta", chest = "Baú", box = "Caixa", crate = "Caixote",
			bag = "Bolsa", sack = "Saco", money = "Dinheiro", cash = "Dinheiro", coin = "Moeda",
			gold = "Ouro", silver = "Prata", metal = "Metal", wood = "Madeira", stone = "Pedra",
			food = "Comida", water = "Água", apple = "Maçã", bread = "Pão", meat = "Carne",
			fuel = "Combustível", oil = "Óleo", rope = "Corda", armor = "Armadura", helmet = "Capacete",
			vest = "Colete", horse = "Cavalo", corpse = "Cadáver", body = "Corpo", zombie = "Zumbi",
			vampire = "Vampiro", werewolf = "Lobisomem", skull = "Crânio", bone = "Osso",
			sell = "Vender", buy = "Comprar", open = "Abrir", close = "Fechar", take = "Pegar",
			collect = "Coletar", pick = "Pegar", up = "", use = "Usar", sit = "Sentar", seat = "Assento",
			shop = "Loja", store = "Loja", train = "Trem", item = "Item", part = "Peça",
		}

		local function traduzir(nome)
			local n = string.gsub(nome, "(%l)(%u)", "%1 %2")
			n = string.lower((string.gsub(n, "_", " ")))
			if FRASES[n] then
				return FRASES[n]
			end
			local partes = {}
			for palavra in string.gmatch(n, "%S+") do
				local t = PALAVRAS[palavra] or PALAVRAS[(string.gsub(palavra, "s$", ""))] or palavra
				if t ~= "" then
					table.insert(partes, t)
				end
			end
			local junto = table.concat(partes, " ")
			if junto == "" then
				return nome
			end
			return (string.gsub(junto, "^%l", string.upper))
		end

		local function posicaoDoPrompt(p)
			local pai = p.Parent
			if not pai then return nil end
			if pai:IsA("Attachment") then return pai.WorldPosition end
			if pai:IsA("BasePart") then return pai.Position end
			if pai:IsA("Model") then return pai:GetPivot().Position end
			return nil
		end

		local function irAte(p)
			local char = player.Character
			local raiz = char and char:FindFirstChild("HumanoidRootPart")
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local pos = posicaoDoPrompt(p)
			if not raiz or not hum or not pos or hum.Health <= 0 then return false end
			if hum.SeatPart then
				hum.Sit = false
				task.wait(0.1)
			end
			raiz.AssemblyLinearVelocity = Vector3.new()
			raiz.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0))
			return true
		end

		---------------- ESP DOS PROXIMITYPROMPTS ----------------
		local espPrompts = false
		local marcas = {}
		local velha = gui.Parent:FindFirstChild("EspPromptsHub7W7")
		if velha then velha:Destroy() end
		local pastaEsp = novo("Folder", { Name = "EspPromptsHub7W7" }, gui.Parent)

		local function parteDoPrompt(p)
			local pai = p.Parent
			if not pai then return nil end
			if pai:IsA("Attachment") or pai:IsA("BasePart") then return pai end
			if pai:IsA("Model") then
				return pai.PrimaryPart or pai:FindFirstChildWhichIsA("BasePart", true)
			end
			return nil
		end

		local function tirarEsp(p)
			if marcas[p] then
				marcas[p]:Destroy()
				marcas[p] = nil
			end
		end

		local function pintarEsp(p)
			local m = marcas[p]
			if m and prompts[p] then
				m.Nome.TextColor3 = ignorados[prompts[p]] and Color3.fromRGB(255, 80, 80) or branco
			end
		end

		local function porEsp(p)
			if not espPrompts or marcas[p] or not prompts[p] then return end
			local parte = parteDoPrompt(p)
			if not parte then return end
			local placa = novo("BillboardGui", {
				Adornee = parte,
				Size = UDim2.fromOffset(140, 18),
				AlwaysOnTop = true,
				MaxDistance = 1000
			}, pastaEsp)
			novo("TextLabel", {
				Name = "Nome",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Text = traduzir(prompts[p]),
				TextColor3 = branco,
				TextStrokeTransparency = 0.3,
				TextSize = 12,
				Font = Enum.Font.GothamBold
			}, placa)
			marcas[p] = placa
			pintarEsp(p)
		end

		local function pintarGrupo(nome)
			local g = grupos[nome]
			if not g then return end
			local rotulo = g.titulo .. " (" .. g.total .. ")"
			g.ir.Text = rotulo
			g.ir.Visible = not ignorados[nome]
			g.nao.Text = rotulo
			g.nao.BackgroundColor3 = ignorados[nome] and botaoVermelho or botaoCinza
			for p, n in pairs(prompts) do
				if n == nome then pintarEsp(p) end
			end
		end

		local function botaoPrompt(nome, lista)
			local b = novo("TextButton", {
				Name = string.lower(traduzir(nome)),
				Size = UDim2.fromOffset(143, 26),
				BackgroundColor3 = botaoCinza,
				BorderSizePixel = 0,
				TextColor3 = branco,
				TextSize = 11,
				Font = Enum.Font.GothamBold,
				TextTruncate = Enum.TextTruncate.AtEnd
			}, lista)
			canto(b, 6)
			return b
		end

		local function adicionarPrompt(p)
			if not p:IsA("ProximityPrompt") or prompts[p] then return end
			local nome = nomeDoPrompt(p)
			prompts[p] = nome
			local g = grupos[nome]
			if not g then
				g = { ir = botaoPrompt(nome, listaColetar), nao = botaoPrompt(nome, listaIgnorar), total = 0, vez = 0, titulo = traduzir(nome) }
				grupos[nome] = g

				-- cada toque vai para o proximo com o mesmo nome
				g.ir.Activated:Connect(function()
					local iguais = {}
					for outro, n in pairs(prompts) do
						if n == nome then table.insert(iguais, outro) end
					end
					if #iguais == 0 then return end
					g.vez = g.vez % #iguais + 1
					irAte(iguais[g.vez])
				end)

				g.nao.Activated:Connect(function()
					ignorados[nome] = not ignorados[nome]
					pintarGrupo(nome)
				end)
			end
			g.total = g.total + 1
			porEsp(p)
			pintarGrupo(nome)
		end

		local function removerPrompt(p)
			local nome = prompts[p]
			if not nome then return end
			prompts[p] = nil
			tirarEsp(p)
			local g = grupos[nome]
			g.total = g.total - 1
			if g.total <= 0 then
				g.ir:Destroy()
				g.nao:Destroy()
				grupos[nome] = nil
			else
				pintarGrupo(nome)
			end
		end

		---------------- ESCONDE O QUE JA FOI COLETADO ----------------
		local coletados = setmetatable({}, { __mode = "k" })
		local vigiados = {}

		local function comAlguem(p)
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr.Character and p:IsDescendantOf(plr.Character) then
					return true
				end
			end
			return false
		end

		local function conferir(p)
			if p:IsDescendantOf(workspace) and p.Enabled and not coletados[p] and not comAlguem(p) then
				adicionarPrompt(p)
			else
				removerPrompt(p)
			end
		end

		local function vigiar(p)
			if not p:IsA("ProximityPrompt") then return end
			if not vigiados[p] then
				vigiados[p] = {
					p:GetPropertyChangedSignal("Enabled"):Connect(function() conferir(p) end),
					p.AncestryChanged:Connect(function() task.defer(conferir, p) end)
				}
			end
			conferir(p)
		end

		ligarSinal(workspace.DescendantAdded, vigiar)
		for _, obj in ipairs(workspace:GetDescendants()) do
			vigiar(obj)
		end

		-- coletou (na mao ou no automatico): sai da lista
		ligarSinal(game:GetService("ProximityPromptService").PromptTriggered, function(p, quem)
			if quem == player and prompts[p] then
				coletados[p] = true
				task.defer(removerPrompt, p)
			end
		end)

		local btnAtualizar = criarBotaoNpc({
			Size = UDim2.fromOffset(297, 26),
			Position = UDim2.fromOffset(5, 344),
			BackgroundColor3 = botaoAzul,
			Text = "Mostrar coletados de novo",
		}, painelTrem)

		btnAtualizar.Activated:Connect(function()
			coletados = setmetatable({}, { __mode = "k" })
			for p in pairs(vigiados) do
				conferir(p)
			end
		end)

		btnEspPrompt.Activated:Connect(function()
			espPrompts = not espPrompts
			btnEspPrompt.Text = espPrompts and "ESP nomes: ON" or "ESP nomes: OFF"
			btnEspPrompt.BackgroundColor3 = espPrompts and botaoVerde or botaoCinza
			for p in pairs(prompts) do
				if espPrompts then porEsp(p) else tirarEsp(p) end
			end
		end)

		local function acionar(p)
			local segurar, visao = p.HoldDuration, p.RequiresLineOfSight
			pcall(function()
				p.HoldDuration = 0
				p.RequiresLineOfSight = false
				if typeof(fireproximityprompt) == "function" then
					fireproximityprompt(p)
				else
					task.wait(0.1)
					p:InputHoldBegin()
					task.wait(0.05)
					p:InputHoldEnd()
				end
			end)
			task.wait(0.1)
			pcall(function()
				p.HoldDuration = segurar
				p.RequiresLineOfSight = visao
			end)
		end

		local function pararColeta()
			coletando = false
			rodada = rodada + 1
			btnColetar.Text = "OFF"
			btnColetar.BackgroundColor3 = botaoCinza
		end

		btnColetar.Activated:Connect(function()
			if coletando then
				pararColeta()
				return
			end
			coletando = true
			rodada = rodada + 1
			local minha = rodada
			btnColetar.Text = "PARAR"
			btnColetar.BackgroundColor3 = botaoVerde

			local function ativo()
				return coletando and minha == rodada and gui.Parent
			end

			task.spawn(function()
				local tentados = {} -- evita ficar preso no mesmo item
				while ativo() do
					local fila = {}
					for p, nome in pairs(prompts) do
						if p.Enabled and not ignorados[nome] and (not tentados[p] or os.clock() - tentados[p] > 5) then
							table.insert(fila, p)
						end
					end
					for _, p in ipairs(fila) do
						if not ativo() then return end
						local nome = prompts[p]
						if nome and not ignorados[nome] and p.Enabled and irAte(p) then
							task.wait(0.2)
							if not ativo() then return end
							acionar(p)
							tentados[p] = os.clock()
						end
					end
					task.wait(0.3)
				end
			end)
		end)

		_G.TremLimpar = function()
			pastaEsp:Destroy()
			pararColeta()
			invisivel = false
			restaurar()
			for _, c in ipairs(conexoes) do
				c:Disconnect()
			end
			for _, lista in pairs(vigiados) do
				for _, c in ipairs(lista) do
					c:Disconnect()
				end
			end
		end
	end)()

	---------------- ABA ULTRAKILL ----------------
	local painelUltra = criarPainel("ultrakill")
	local abaUltra = criarAba(338, "ultrakill")
	borda(caixa(abaUltra, 12, 8, 15, 15, branco, 1, 8), branco, 1.5)
	caixa(abaUltra, 19, 5, 1, 21, branco, 0)
	caixa(abaUltra, 9, 15, 21, 1, branco, 0)

	;(function()
		local NOME_ULTRA = "UltraKillHub7W7"
		local ALCANCE = 200 -- studs a partir do personagem
		local INTERVALO = 0.15 -- tempo entre os tiros

		pcall(function() RunService:UnbindFromRenderStep(NOME_ULTRA) end)
		if _G.UltraMira then _G.UltraMira:Disconnect() end
		if _G.UltraAviso then _G.UltraAviso:Disconnect() end

		local btnUltra = criarCartao(painelUltra, 44, "ultrakill", "Foca na cabeca dos NPCs.", "ON")
		local situacao = texto(painelUltra, "Pegue a arma.", 17, 120, 273, 20, 12, cinza, Enum.Font.GothamMedium)

		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Blacklist

		local ligado = false
		local ultimoTiro = 0

		-- cabecas puxadas primeiro; NPC marcado em "Devolve" nunca e alvo
		local function alvo(cam, raiz)
			local ignorar = {player.Character}
			for _, dados in pairs(selecionados) do
				if dados.salvo then table.insert(ignorar, dados.salvo.cabeca) end
			end
			params.FilterDescendantsInstances = ignorar

			local origem = cam.CFrame.Position
			local melhor, menor, melhorPuxada = nil, math.huge, false

			for modelo, dados in pairs(bots) do
				local puxada = dados.salvo ~= nil
				local cabeca = puxada and dados.salvo.cabeca or modelo:FindFirstChild("Head")
				if cabeca and cabeca.Parent and dados.humanoide.Health > 0 and not marcado(modelo) then
					local corpo = modelo:FindFirstChild("HumanoidRootPart") or cabeca
					local dist = (corpo.Position - raiz.Position).Magnitude
					local melhorQue = (puxada and not melhorPuxada) or (puxada == melhorPuxada and dist < menor)
					if dist <= ALCANCE and melhorQue then
						local visivel = puxada
						if not visivel then
							local hit = workspace:Raycast(origem, (cabeca.Position - origem) * 1.1, params)
							visivel = hit ~= nil and hit.Instance:IsDescendantOf
