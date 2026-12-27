-- HUB 7W7 (LocalScript) - interface propria, sem HttpGet

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-------------------- ajustes --------------------
local TITULO = "HUB 7W7 | V2"
local SUBTITULO = "by nicole"

local function imagem(id)
	return "rbxthumb://type=Asset&id=" .. id .. "&w=420&h=420"
end

local IMG_FUNDO = imagem("12064860255")
local IMG_BOTAO = imagem("114082256467029")
local SOM_MUSICA = "rbxassetid://86247184974274"
local SOM_CLIQUE = "rbxassetid://125894130015347"
local VOLUME_MUSICA = 0.5

if _G.HubTestLimpar then
	pcall(_G.HubTestLimpar)
end

-------------------- ajudantes --------------------
local BRANCO = Color3.new(1, 1, 1)
local CINZA = Color3.fromRGB(150, 150, 155)

local function novo(classe, props, pai)
	local obj = Instance.new(classe)
	if obj:IsA("GuiObject") then
		obj.BorderSizePixel = 0
	end
	for chave, valor in pairs(props) do
		obj[chave] = valor
	end
	obj.Parent = pai
	return obj
end

local function canto(obj, raio)
	novo("UICorner", { CornerRadius = UDim.new(0, raio) }, obj)
end

local function caixa(pai, x, y, w, h, cor, transparencia, raio)
	local f = novo("Frame", {
		Position = UDim2.new(0, x, 0, y),
		Size = UDim2.new(0, w, 0, h),
		BackgroundColor3 = cor or BRANCO,
		BackgroundTransparency = transparencia or 0,
	}, pai)
	if raio then
		canto(f, raio)
	end
	return f
end

local function texto(pai, conteudo, x, y, w, h, tamanho, cor, fonte)
	return novo("TextLabel", {
		Position = UDim2.new(0, x, 0, y),
		Size = UDim2.new(0, w, 0, h),
		BackgroundTransparency = 1,
		Text = conteudo,
		TextSize = tamanho,
		TextColor3 = cor or BRANCO,
		Font = fonte or Enum.Font.GothamMedium,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, pai)
end

local function botaoInvisivel(pai, x, y, w, h)
	return novo("TextButton", {
		Position = UDim2.new(0, x, 0, y),
		Size = UDim2.new(0, w, 0, h),
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 5,
	}, pai)
end

local function linha(pai, cx, cy, comprimento, angulo, cor)
	local f = caixa(pai, cx, cy, comprimento, 3, cor or CINZA, 0, 2)
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Rotation = angulo
	return f
end

local function anel(pai, x, y, tamanho, cor)
	local f = caixa(pai, x, y, tamanho, tamanho, BRANCO, 1, tamanho)
	novo("UIStroke", { Color = cor or CINZA, Thickness = 3 }, f)
	return f
end

-------------------- tela e sons --------------------
local gui = novo("ScreenGui", {
	Name = "HubTest",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 50,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, playerGui)

local musica = novo("Sound", { SoundId = SOM_MUSICA, Looped = true, Volume = 0 }, gui)
local clique = novo("Sound", { SoundId = SOM_CLIQUE, Volume = 1 }, gui)

local function tocarClique()
	clique.TimePosition = 0
	clique:Play()
end

-------------------- janela --------------------
local janela = caixa(gui, 0, 0, 1032, 855, Color3.fromRGB(25, 26, 28), 0.05, 36)
janela.Visible = false
janela.Active = true
local escalaJanela = novo("UIScale", {}, janela)

local fundo = novo("ImageLabel", {
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	Image = IMG_FUNDO,
	ImageTransparency = 0.35,
	ScaleType = Enum.ScaleType.Crop,
}, janela)
canto(fundo, 36)

-- barra de cima
local logo = novo("ImageLabel", {
	Position = UDim2.new(0, 32, 0, 25),
	Size = UDim2.new(0, 40, 0, 40),
	BackgroundColor3 = Color3.new(0, 0, 0),
	Image = IMG_BOTAO,
}, janela)
canto(logo, 8)
texto(janela, TITULO, 103, 19, 600, 32, 27)
texto(janela, SUBTITULO, 103, 49, 600, 26, 22, Color3.fromRGB(190, 190, 195), Enum.Font.Gotham)

-- minimizar, tela grande, fechar
linha(janela, 826, 46, 20, 0)

local quadrado = caixa(janela, 894, 34, 24, 24, BRANCO, 1, 6)
novo("UIStroke", { Color = CINZA, Thickness = 3 }, quadrado)

linha(janela, 986, 46, 28, 45)
linha(janela, 986, 46, 28, -45)

local botaoMin = botaoInvisivel(janela, 798, 18, 56, 56)
local botaoGrande = botaoInvisivel(janela, 878, 18, 56, 56)
local botaoX = botaoInvisivel(janela, 958, 18, 56, 56)

-------------------- lado esquerdo --------------------
local busca = caixa(janela, 13, 92, 378, 70, BRANCO, 0.93, 18)
anel(busca, 27, 21, 22)
linha(busca, 52, 46, 12, 45)
local campoBusca = novo("TextBox", {
	Position = UDim2.new(0, 72, 0, 0),
	Size = UDim2.new(1, -84, 1, 0),
	BackgroundTransparency = 1,
	Text = "",
	PlaceholderText = "Search",
	PlaceholderColor3 = CINZA,
	TextColor3 = BRANCO,
	TextSize = 26,
	Font = Enum.Font.Gotham,
	TextXAlignment = Enum.TextXAlignment.Left,
	ClearTextOnFocus = false,
}, busca)

local listaAbas = caixa(janela, 13, 186, 361, 554, BRANCO, 1)
novo("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, listaAbas)
caixa(janela, 386, 186, 4, 436, BRANCO, 0.85, 2)

-- perfil embaixo
local foto = novo("ImageLabel", {
	Position = UDim2.new(0, 24, 0, 756),
	Size = UDim2.new(0, 74, 0, 74),
	BackgroundColor3 = Color3.fromRGB(45, 45, 50),
	Image = "rbxthumb://type=AvatarHeadShot&id=" .. player.UserId .. "&w=150&h=150",
}, janela)
canto(foto, 40)
texto(janela, player.DisplayName, 124, 762, 260, 30, 26, BRANCO, Enum.Font.GothamBold)
texto(janela, player.Name, 124, 794, 260, 28, 22, CINZA, Enum.Font.Gotham)

-------------------- painel da direita --------------------
local painel = caixa(janela, 404, 92, 614, 750, BRANCO, 0.94, 24)

local abas = {}

local function selecionar(escolhida)
	for _, aba in ipairs(abas) do
		local ativa = aba == escolhida
		aba.botao.BackgroundTransparency = ativa and 0.9 or 1
		aba.pagina.Visible = ativa
	end
end

local function criarAba(nome, titulo)
	local botao = novo("TextButton", {
		Size = UDim2.new(1, 0, 0, 64),
		BackgroundColor3 = BRANCO,
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		LayoutOrder = #abas + 1,
	}, listaAbas)
	canto(botao, 18)
	anel(botao, 21, 20, 24, Color3.fromRGB(180, 180, 185))
	caixa(botao, 30, 29, 6, 6, CINZA, 0, 3)
	texto(botao, nome, 63, 0, 280, 64, 26)

	local pagina = novo("ScrollingFrame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		ScrollBarThickness = 4,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		Visible = false,
	}, painel)
	texto(pagina, titulo, 35, 64, 540, 30, 22, BRANCO, Enum.Font.GothamBold)
	local cartao = caixa(pagina, 36, 124, 543, 0, BRANCO, 0.93, 32)

	local aba = { nome = nome, botao = botao, pagina = pagina, cartao = cartao, total = 0 }
	table.insert(abas, aba)

	botao.Activated:Connect(function()
		tocarClique()
		selecionar(aba)
	end)
	return aba
end

local function criarOpcao(aba, nome, descricao, aoMudar, inicial)
	local y = aba.total * 119
	aba.total = aba.total + 1
	aba.cartao.Size = UDim2.new(0, 543, 0, aba.total * 119)
	aba.pagina.CanvasSize = UDim2.new(0, 0, 0, 160 + aba.total * 119)

	if y > 0 then
		caixa(aba.cartao, 0, y, 543, 2, BRANCO, 0.9)
	end
	texto(aba.cartao, nome, 26, y + 24, 390, 32, 26, BRANCO, Enum.Font.GothamBold)
	local rotulo = texto(aba.cartao, descricao, 26, y + 64, 390, 28, 22, Color3.fromRGB(175, 175, 180), Enum.Font.Gotham)

	local trilho = caixa(aba.cartao, 430, y + 19, 92, 42, Color3.fromRGB(80, 80, 85), 0, 21)
	local bolinha = caixa(trilho, 3, 3, 56, 36, BRANCO, 0, 18)
	local botao = botaoInvisivel(aba.cartao, 0, y, 543, 119)

	local ligado = inicial == true
	local function pintar()
		TweenService:Create(bolinha, TweenInfo.new(0.2), {
			Position = UDim2.new(0, ligado and 33 or 3, 0, 3),
		}):Play()
		TweenService:Create(trilho, TweenInfo.new(0.2), {
			BackgroundColor3 = ligado and Color3.fromRGB(52, 199, 89) or Color3.fromRGB(80, 80, 85),
		}):Play()
	end
	local function alternar()
		ligado = not ligado
		pintar()
		if aoMudar then
			aoMudar(ligado)
		end
	end
	if ligado then
		pintar()
	end
	botao.Activated:Connect(function()
		tocarClique()
		alternar()
	end)
	return rotulo, alternar
end

-------------------- sistema do Rake --------------------
local conexoes = {}
local VERMELHO = Color3.fromRGB(255, 45, 45)

local espGui = novo("ScreenGui", {
	Name = "EspRake",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 10,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, playerGui)

local alvos = {}
local espLigado = false
local conexaoNovo = nil
local conexaoTela = nil
local textoStatus = nil

local function ehRake(obj)
	if not obj:IsA("Model") then
		return false
	end
	local nome = string.lower(obj.Name):gsub("%s", "")
	return nome == "rake" or nome == "therake"
end

local function criarVisual(cor)
	local pasta = novo("Folder", { Name = "Alvo" }, espGui)

	local quadro = novo("Frame", { BackgroundTransparency = 1, Visible = false }, pasta)
	novo("UIStroke", { Color = cor, Thickness = 1 }, quadro)

	local risco = novo("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = cor,
		Visible = false,
	}, pasta)

	local barra = novo("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		BackgroundColor3 = Color3.fromRGB(20, 20, 20),
		Visible = false,
		ZIndex = 2,
	}, pasta)
	local cheio = novo("Frame", { Size = UDim2.new(1, 0, 1, 0), ZIndex = 3 }, barra)
	local numero = novo("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 0, -2),
		Size = UDim2.new(0, 200, 0, 14),
		BackgroundTransparency = 1,
		TextColor3 = BRANCO,
		TextStrokeTransparency = 0.3,
		TextSize = 13,
		Font = Enum.Font.GothamBold,
		ZIndex = 3,
	}, barra)

	return {
		pasta = pasta,
		quadro = quadro,
		risco = risco,
		barra = barra,
		cheio = cheio,
		numero = numero,
	}
end

local function adicionarAlvo(modelo)
	if not alvos[modelo] then
		alvos[modelo] = criarVisual(VERMELHO)
	end
end

local function esconder(v)
	v.quadro.Visible = false
	v.risco.Visible = false
	v.barra.Visible = false
end

local function valorNumero(modelo, nomes)
	for _, nome in ipairs(nomes) do
		local obj = modelo:FindFirstChild(nome, true)
		if obj and (obj:IsA("NumberValue") or obj:IsA("IntValue")) then
			return obj.Value
		end
	end
	return nil
end

-- usa o valor de vida proprio do bicho; se nao tiver, usa o Humanoid
local function lerVida(modelo, v)
	if v.nome then
		local humano = modelo:FindFirstChildOfClass("Humanoid")
		if humano then
			return humano.Health, humano.MaxHealth
		end
		return nil, 0
	end
	local vida = valorNumero(modelo, { "Health", "HP", "Vida" })
	if vida then
		local maximo = valorNumero(modelo, { "MaxHealth", "MaxHP", "VidaMax" })
		v.maiorVida = math.max(v.maiorVida or 0, vida)
		return vida, maximo or v.maiorVida
	end
	local hum = modelo:FindFirstChildWhichIsA("Humanoid", true)
	if hum then
		return hum.Health, hum.MaxHealth
	end
	return nil, 0
end

local function desenhar(modelo, v, camera)
	local cf, tamanho = modelo:GetBoundingBox()
	local centro = camera:WorldToViewportPoint(cf.Position)
	if centro.Z <= 0 then
		esconder(v)
		return
	end

	-- projeta os 8 cantos do bicho na tela
	local minX, minY = math.huge, math.huge
	local maxX, maxY = -math.huge, -math.huge
	for x = -1, 1, 2 do
		for y = -1, 1, 2 do
			for z = -1, 1, 2 do
				local canto3d = cf * Vector3.new(tamanho.X / 2 * x, tamanho.Y / 2 * y, tamanho.Z / 2 * z)
				local p = camera:WorldToViewportPoint(canto3d)
				if p.Z > 0 then
					minX = math.min(minX, p.X)
					minY = math.min(minY, p.Y)
					maxX = math.max(maxX, p.X)
					maxY = math.max(maxY, p.Y)
				end
			end
		end
	end
	if minX == math.huge then
		esconder(v)
		return
	end

	local largura = maxX - minX
	local meio = minX + largura / 2

	v.quadro.Position = UDim2.new(0, minX, 0, minY)
	v.quadro.Size = UDim2.new(0, largura, 0, maxY - minY)
	v.quadro.Visible = true

	-- linha do meio do topo da tela ate o bicho
	local inicio = Vector2.new(camera.ViewportSize.X / 2, 0)
	local fim = Vector2.new(meio, minY)
	local d = fim - inicio
	v.risco.Position = UDim2.new(0, (inicio.X + fim.X) / 2, 0, (inicio.Y + fim.Y) / 2)
	v.risco.Size = UDim2.new(0, d.Magnitude, 0, 1)
	v.risco.Rotation = math.deg(math.atan2(d.Y, d.X))
	v.risco.Visible = true

	-- barra de vida em cima (lida de novo a cada frame)
	v.barra.Position = UDim2.new(0, meio, 0, minY - 4)
	v.barra.Size = UDim2.new(0, math.clamp(largura, 60, 200), 0, 6)
	v.barra.Visible = true

	local vida, vidaMax = lerVida(modelo, v)
	if vida and vidaMax > 0 then
		local parte = math.clamp(vida / vidaMax, 0, 1)
		v.cheio.Size = UDim2.new(parte, 0, 1, 0)
		v.cheio.BackgroundColor3 = Color3.fromRGB(255, 50, 50):Lerp(Color3.fromRGB(60, 220, 90), parte)
		v.cheio.Visible = true
		v.numero.Text = (v.nome or "Vida") .. ": " .. math.floor(vida) .. " / " .. math.floor(vidaMax)
	else
		v.cheio.Visible = false
		v.numero.Text = (v.nome or "Vida") .. ": ?"
	end
end

local function atualizarEsp()
	local camera = workspace.CurrentCamera
	local achou = false
	for modelo, v in pairs(alvos) do
		if not modelo:IsDescendantOf(workspace) then
			v.pasta:Destroy()
			alvos[modelo] = nil
		else
			achou = true
			if modelo:FindFirstChildWhichIsA("BasePart", true) then
				desenhar(modelo, v, camera)
			else
				esconder(v)
			end
		end
	end
	textoStatus.Text = achou and "Rake encontrado" or "Procurando o Rake..."
end

local function desligarEsp()
	espLigado = false
	if conexaoNovo then
		conexaoNovo:Disconnect()
		conexaoNovo = nil
	end
	if conexaoTela then
		conexaoTela:Disconnect()
		conexaoTela = nil
	end
	for modelo, v in pairs(alvos) do
		v.pasta:Destroy()
		alvos[modelo] = nil
	end
end

local function ligarEsp()
	desligarEsp()
	espLigado = true
	-- procura uma vez e depois so olha o que aparecer (sem lag)
	for _, obj in ipairs(workspace:GetDescendants()) do
		if ehRake(obj) then
			adicionarAlvo(obj)
		end
	end
	conexaoNovo = workspace.DescendantAdded:Connect(function(obj)
		if ehRake(obj) then
			adicionarAlvo(obj)
		end
	end)
	conexaoTela = RunService.RenderStepped:Connect(atualizarEsp)
end

-------------------- esp player --------------------
local VERDE = Color3.fromRGB(50, 255, 90)
local alvosPlayer = {}
local conexaoPlayer = nil

local function atualizarPlayers()
	local camera = workspace.CurrentCamera

	-- apaga quem saiu do jogo
	for outro, v in pairs(alvosPlayer) do
		if outro.Parent ~= Players then
			v.pasta:Destroy()
			alvosPlayer[outro] = nil
		end
	end

	for _, outro in ipairs(Players:GetPlayers()) do
		if outro ~= player then
			local v = alvosPlayer[outro]
			if not v then
				v = criarVisual(VERDE)
				v.nome = outro.DisplayName
				alvosPlayer[outro] = v
			end
			local char = outro.Character
			if char and char:IsDescendantOf(workspace) and char:FindFirstChild("HumanoidRootPart") then
				desenhar(char, v, camera)
			else
				esconder(v)
			end
		end
	end
end

local function desligarPlayers()
	if conexaoPlayer then
		conexaoPlayer:Disconnect()
		conexaoPlayer = nil
	end
	for outro, v in pairs(alvosPlayer) do
		v.pasta:Destroy()
		alvosPlayer[outro] = nil
	end
end

local function ligarPlayers()
	desligarPlayers()
	conexaoPlayer = RunService.RenderStepped:Connect(atualizarPlayers)
end

-------------------- funcoes do personagem --------------------
local funcoes = {}
local velocidade = 1 -- 1 = 10 studs por segundo

local function desligarFuncao(nome)
	if funcoes[nome] then
		funcoes[nome]:Disconnect()
		funcoes[nome] = nil
	end
end

local function ligarFuncao(nome, passo)
	desligarFuncao(nome)
	funcoes[nome] = RunService.Heartbeat:Connect(passo)
end

local function meuPersonagem()
	local char = player.Character
	if not char then
		return nil, nil, nil
	end
	return char, char:FindFirstChildOfClass("Humanoid"), char:FindFirstChild("HumanoidRootPart")
end

-- queda: desce devagar e reinicia a contagem de altura no ar
local tempoQueda = 0

local function semDanoDeQueda(dt)
	local _, hum, root = meuPersonagem()
	if not hum or not root or hum.Health <= 0 then
		return
	end
	local estado = hum:GetState()
	if estado == Enum.HumanoidStateType.Swimming or estado == Enum.HumanoidStateType.Climbing or hum.Sit then
		return
	end

	local vel = root.AssemblyLinearVelocity
	if vel.Y >= -25 then
		tempoQueda = 0
		return
	end

	-- 1) limita a velocidade da queda
	if vel.Y < -35 then
		root.AssemblyLinearVelocity = Vector3.new(vel.X, -35, vel.Z)
	end

	-- 2) avisa que "pousou" varias vezes, entao cada queda fica curtinha
	tempoQueda = tempoQueda + dt
	if tempoQueda >= 0.1 then
		tempoQueda = 0
		hum:ChangeState(Enum.HumanoidStateType.Landed)
	end
end

local function andarRapido(dt)
	local _, hum, root = meuPersonagem()
	if hum and root and not hum.Sit and hum.MoveDirection.Magnitude > 0 then
		root.CFrame = root.CFrame + hum.MoveDirection * velocidade * 10 * dt
	end
end

-------------------- fullbright --------------------
local forcados = {}
local conexaoLuz = nil

local function forcar(obj, prop, valor)
	local item = { obj = obj, prop = prop, original = obj[prop] }
	-- se o jogo mudar de volta, guarda o valor dele e aplica o nosso de novo
	item.conexao = obj:GetPropertyChangedSignal(prop):Connect(function()
		if obj[prop] ~= valor then
			item.original = obj[prop]
			obj[prop] = valor
		end
	end)
	obj[prop] = valor
	table.insert(forcados, item)
end

local function limparAtmosfera(obj)
	if obj:IsA("Atmosphere") then
		forcar(obj, "Density", 0)
		forcar(obj, "Haze", 0)
	end
end

local function desligarFullbright()
	if conexaoLuz then
		conexaoLuz:Disconnect()
		conexaoLuz = nil
	end
	for _, item in ipairs(forcados) do
		item.conexao:Disconnect()
		item.obj[item.prop] = item.original
	end
	forcados = {}
end

local function ligarFullbright()
	desligarFullbright()
	forcar(Lighting, "FogStart", 100000)
	forcar(Lighting, "FogEnd", 100000)
	forcar(Lighting, "Brightness", 2)
	forcar(Lighting, "ClockTime", 14)
	forcar(Lighting, "GlobalShadows", false)
	forcar(Lighting, "Ambient", Color3.fromRGB(178, 178, 178))
	forcar(Lighting, "OutdoorAmbient", Color3.fromRGB(178, 178, 178))
	for _, obj in ipairs(Lighting:GetChildren()) do
		limparAtmosfera(obj)
	end
	conexaoLuz = Lighting.ChildAdded:Connect(limparAtmosfera)
end

-------------------- linha de velocidade --------------------
local function criarVelocidade(aba)
	local y = aba.total * 119
	aba.total = aba.total + 1
	aba.cartao.Size = UDim2.new(0, 543, 0, aba.total * 119)
	aba.pagina.CanvasSize = UDim2.new(0, 0, 0, 160 + aba.total * 119)
	caixa(aba.cartao, 0, y, 543, 2, BRANCO, 0.9)

	local rotulo = texto(aba.cartao, "Velocidade: " .. velocidade, 26, y + 44, 270, 32, 26, BRANCO, Enum.Font.GothamBold)

	local function botaoValor(sinal, x, mudanca)
		local b = novo("TextButton", {
			Position = UDim2.new(0, x, 0, y + 28),
			Size = UDim2.new(0, 96, 0, 64),
			BackgroundColor3 = Color3.fromRGB(80, 80, 85),
			Text = sinal,
			TextSize = 30,
			TextColor3 = BRANCO,
			Font = Enum.Font.GothamBold,
		}, aba.cartao)
		canto(b, 18)
		b.Activated:Connect(function()
			tocarClique()
			velocidade = math.clamp(velocidade + mudanca, 1, 50)
			rotulo.Text = "Velocidade: " .. velocidade
		end)
	end

	botaoValor("-1", 308, -1)
	botaoValor("+1", 420, 1)
end

-------------------- aba rake --------------------
local abaRake = criarAba("rake", "rake")
textoStatus = criarOpcao(abaRake, "Vida do bixo", "Desligado", function(ligado)
	if ligado then
		ligarEsp()
	else
		desligarEsp()
		textoStatus.Text = "Desligado"
	end
end)
criarOpcao(abaRake, "fullbright", "Tira o nevoeiro e clareia", function(ligado)
	if ligado then
		ligarFullbright()
	else
		desligarFullbright()
	end
end)
criarOpcao(abaRake, "esp player", "Quadrado verde e linha", function(ligado)
	if ligado then
		ligarPlayers()
	else
		desligarPlayers()
	end
end)
selecionar(abaRake)

-------------------- aba function --------------------
local abaFuncoes = criarAba("function", "function")

criarOpcao(abaFuncoes, "Delete fall damage", "Queda lenta e sem contar altura", function(ligado)
	if ligado then
		ligarFuncao("queda", semDanoDeQueda)
	else
		desligarFuncao("queda")
	end
end)

local limparNovas

-------------------- No Fall V2 e Inf Stamina --------------------
;(function()
	local ReplicatedStorage = game:GetService("ReplicatedStorage")

	local function filho(onde, nome)
		return onde and onde:FindFirstChild(nome) or nil
	end

	---------------- No Fall Damage V2 ----------------
	local tamanhoFeno = Vector3.new(100000, 100000, 100000)
	local fenoMudado, tamanhoOriginal = nil, nil
	local pedidoFeno = 0
	local rotuloFeno = nil

	local function aplicarFeno(ligado)
		pedidoFeno = pedidoFeno + 1
		local pedido = pedidoFeno
		if not ligado then
			if fenoMudado and tamanhoOriginal then
				pcall(function()
					fenoMudado.Size = tamanhoOriginal
				end)
			end
			rotuloFeno.Text = "Desligado"
			return
		end
		task.spawn(function()
			for _ = 1, 40 do
				if pedido ~= pedidoFeno then
					return
				end
				local feno = filho(filho(workspace, "Filter"), "Haystack")
				if feno then
					pcall(function()
						if feno.Size ~= tamanhoFeno then
							fenoMudado, tamanhoOriginal = feno, feno.Size
						end
						feno.Size = tamanhoFeno
					end)
					rotuloFeno.Text = "Ligado"
					return
				end
				task.wait(0.25)
			end
			if pedido == pedidoFeno then
				rotuloFeno.Text = "Não achei o Haystack"
			end
		end)
	end

	rotuloFeno = criarOpcao(abaFuncoes, "No Fall Damage V2", "Desligado", aplicarFeno)

	---------------- Inf Stamina ----------------
	local infLigado = false
	local tabelas = setmetatable({}, { __mode = "k" }) -- tabela -> valores antigos
	local personagens = setmetatable({}, { __mode = "k" })
	local modulos = {} -- modulo -> funcoes antigas
	local sinais = {}
	local invoke = nil
	local rotuloInf = nil

	local function ehPersonagem(t)
		return type(t) == "table"
			and rawget(t, "plr") == player
			and type(rawget(t, "vars")) == "table"
			and type(rawget(t, "funcs")) == "table"
			and rawget(t, "CONFIG") ~= nil
	end

	local function encher(ch)
		if type(ch) ~= "table" then
			return
		end
		local vars = rawget(ch, "vars")
		if type(vars) ~= "table" then
			return
		end
		pcall(function()
			local cfg = rawget(ch, "CONFIG")
			vars.stamina = (cfg and cfg.MAX_STAMINA) or 100
			vars.can_jump = true
			vars.can_jump2 = true
			vars.lastJump = 0
			vars.handlingSRegen = false
			vars.regeningS = false
			vars.breathing = false
			vars.GT_VTZ = true
			local fovCorrida = rawget(ch, "sprintFovV")
			if typeof(fovCorrida) == "Instance" and fovCorrida:IsA("NumberValue") and fovCorrida.Value < 0 then
				fovCorrida.Value = 0
			end
		end)
		if ehPersonagem(ch) then
			personagens[ch] = true
		end
	end

	local function ajustarTabela(v)
		if rawget(v, "STAMINA_REGEN") == nil then
			return
		end
		if not tabelas[v] then
			local antes = {}
			for _, chave in ipairs({ "STAMINA_REGEN", "JUMP_STAMINA", "JUMP_COOLDOWN", "STAMINA_TAKE" }) do
				antes[chave] = rawget(v, chave)
			end
			tabelas[v] = antes
		end
		v.STAMINA_REGEN = 100
		v.JUMP_STAMINA = 0
		v.JUMP_COOLDOWN = 0
		v.STAMINA_TAKE = 0
		v.stamina = 100
	end

	-- procura as tabelas do jogo na memoria (precisa de getgc)
	local function procurarTabelas()
		if type(getgc) ~= "function" then
			return
		end
		local ok, lista = pcall(getgc, true)
		if not ok or type(lista) ~= "table" then
			return
		end
		for _, v in pairs(lista) do
			if type(v) == "table" then
				pcall(ajustarTabela, v)
				if ehPersonagem(v) then
					personagens[v] = true
				end
			end
		end
	end

	-- troca funcoes de um modulo do jogo, guardando as antigas
	local function embrulhar(mod, nomes, criar, confere)
		if modulos[mod] then
			return
		end
		local ok, lib = pcall(require, mod)
		if not ok or type(lib) ~= "table" or (confere and not confere(lib)) then
			return
		end
		local antigas = {}
		for _, nome in ipairs(nomes) do
			local fn = rawget(lib, nome)
			if type(fn) == "function" then
				if pcall(function()
					lib[nome] = criar(nome, fn)
				end) then
					antigas[nome] = fn
				end
			end
		end
		if next(antigas) then
			modulos[mod] = { lib = lib, antigas = antigas }
		end
	end

	-- modulo M_H: gasto e recarga da stamina
	local function criarStamina(nome, antiga)
		if nome == "CanSprintCheck" then
			return function(ch, ...)
				if not infLigado then
					return antiga(ch, ...)
				end
				encher(ch)
				local vars = type(ch) == "table" and rawget(ch, "vars")
				local hum = type(ch) == "table" and rawget(ch, "hum")
				return type(vars) == "table" and vars.canMove ~= false and vars.canMove2 ~= false
					and (typeof(hum) ~= "Instance" or hum.Health > 0)
			end
		elseif nome == "JumpHandler" then
			return function(ch, estado, ...)
				if infLigado and estado == false then
					encher(ch)
					estado = true
				end
				return antiga(ch, estado, ...)
			end
		elseif nome == "TakeStamina" then
			return function(ch, quanto, ...)
				if infLigado and type(quanto) == "number" and quanto > 0 then
					encher(ch)
					return
				end
				return antiga(ch, quanto, ...)
			end
		elseif nome == "Update" then
			return function(ch, ...)
				if infLigado then
					encher(ch)
				end
				local a, b, c = antiga(ch, ...)
				if infLigado then
					encher(ch)
				end
				return a, b, c
			end
		end
		return function(ch, ...)
			if infLigado then
				encher(ch)
				return
			end
			return antiga(ch, ...)
		end
	end

	-- modulo C_H: pega o seu personagem quando o jogo cria ou atualiza
	local function criarPrincipal(nome, antiga)
		if nome == "new" then
			return function(...)
				local a, b, c = antiga(...)
				if ehPersonagem(a) then
					personagens[a] = true
				end
				return a, b, c
			end
		end
		return function(ch, ...)
			if infLigado then
				encher(ch)
			end
			local a, b, c = antiga(ch, ...)
			if infLigado then
				encher(ch)
			end
			return a, b, c
		end
	end

	local function ehPrincipal(lib)
		return type(rawget(lib, "new")) == "function"
			and (type(rawget(lib, "UpdateHB")) == "function" or type(rawget(lib, "UpdateRS")) == "function")
	end

	local function olharModulo(obj)
		if typeof(obj) ~= "Instance" or not obj:IsA("ModuleScript") then
			return
		end
		if obj.Name == "M_H" then
			embrulhar(obj, { "CanSprintCheck", "JumpHandler", "TakeStamina", "StaminaDrain",
				"DoRegenStamina", "RegenStaminaHandler", "Update" }, criarStamina)
		elseif obj.Name == "C_H" then
			embrulhar(obj, { "new", "UpdateHB", "UpdateRS", "Update" }, criarPrincipal, ehPrincipal)
			for _, dentro in ipairs(obj:GetDescendants()) do
				if dentro.Name == "M_H" then
					olharModulo(dentro)
				end
			end
		end
	end

	local function procurarModulos()
		-- o jogo entrega o modulo principal por essa funcao
		pcall(function()
			local lugares = { _G, shared }
			if type(getrenv) == "function" then
				local renv = getrenv()
				table.insert(lugares, rawget(renv, "_G"))
				table.insert(lugares, rawget(renv, "shared"))
			end
			for _, env in pairs(lugares) do
				local cofre = type(env) == "table" and rawget(env, "C09KOPGRE09430989PSD39090W3R")
				local pegar = type(cofre) == "table" and rawget(cofre, "POKDS908")
				if type(pegar) == "function" then
					local ok, mod = pcall(pegar, "2390WE890OFD-0F")
					if ok then
						olharModulo(mod)
					end
				end
			end
		end)
		for _, listar in pairs({ getloadedmodules, getnilinstances }) do
			if type(listar) == "function" then
				pcall(function()
					for _, obj in pairs(listar()) do
						olharModulo(obj)
					end
				end)
			end
		end
		local lugares = { ReplicatedStorage }
		for _, nome in ipairs({ "PlayerScripts", "PlayerGui", "Backpack" }) do
			local lugar = player:FindFirstChild(nome)
			if lugar then
				table.insert(lugares, lugar)
			end
		end
		for _, lugar in ipairs(lugares) do
			for _, obj in ipairs(lugar:GetDescendants()) do
				if obj.Name == "M_H" or obj.Name == "C_H" then
					olharModulo(obj)
				end
			end
		end
	end

	local function aplicarSinais()
		local pegar = ReplicatedStorage:FindFirstChild("GSTMNA")
		if pegar and pegar:IsA("BindableFunction") then
			if not invoke or invoke.obj ~= pegar then
				local antiga = nil
				if type(getcallbackvalue) == "function" then
					pcall(function()
						antiga = getcallbackvalue(pegar, "OnInvoke")
					end)
				end
				invoke = { obj = pegar, antiga = antiga }
			end
			pcall(function()
				pegar.OnInvoke = function()
					return 100
				end
			end)
		end
		local gastar = ReplicatedStorage:FindFirstChild("TKSMNA")
		if gastar and gastar:IsA("BindableEvent") and type(getconnections) == "function" then
			pcall(function()
				for _, c in pairs(getconnections(gastar.Event)) do
					c:Disable()
					sinais[c] = true
				end
			end)
		end
	end

	local function mostrarEstado()
		if not infLigado then
			return
		end
		if next(tabelas) or next(personagens) or next(modulos) or invoke then
			rotuloInf.Text = "Stamina infinita ligada"
		else
			rotuloInf.Text = "Não achei a stamina do jogo"
		end
	end

	local function voltarNormal()
		infLigado = false
		for v, antes in pairs(tabelas) do
			pcall(function()
				for chave, valor in pairs(antes) do
					v[chave] = valor
				end
			end)
			tabelas[v] = nil
		end
		for mod, dados in pairs(modulos) do
			pcall(function()
				for nome, fn in pairs(dados.antigas) do
					dados.lib[nome] = fn
				end
			end)
			modulos[mod] = nil
		end
		for c in pairs(sinais) do
			pcall(function()
				c:Enable()
			end)
			sinais[c] = nil
		end
		if invoke then
			-- sem a funcao antiga, devolve a stamina real (vazio travaria a kill aura)
			local resposta = invoke.antiga or function()
				for ch in pairs(personagens) do
					local vars = rawget(ch, "vars")
					if type(vars) == "table" and type(vars.stamina) == "number" then
						return vars.stamina
					end
				end
				return 100
			end
			pcall(function()
				invoke.obj.OnInvoke = resposta
			end)
			invoke = nil
		end
	end

	rotuloInf = criarOpcao(abaFuncoes, "Inf Stamina", "Desligado", function(ligado)
		if not ligado then
			desligarFuncao("stamina")
			voltarNormal()
			rotuloInf.Text = "Desligado"
			return
		end
		infLigado = true
		rotuloInf.Text = "Procurando..."
		task.spawn(function()
			procurarTabelas()
			if infLigado then
				procurarModulos()
			end
			if infLigado then
				aplicarSinais()
				mostrarEstado()
			end
		end)
		local repor, modulosEm, tabelasEm = 0, 12, 2
		ligarFuncao("stamina", function(dt)
			for ch in pairs(personagens) do
				if ehPersonagem(ch) then
					encher(ch)
				end
			end
			repor = repor - dt
			modulosEm = modulosEm - dt
			if repor <= 0 then
				repor = 0.75
				for v in pairs(tabelas) do
					pcall(ajustarTabela, v)
				end
				aplicarSinais()
			end
			if modulosEm <= 0 then
				modulosEm = 12
				task.spawn(function()
					procurarModulos()
					mostrarEstado()
				end)
			end
			if tabelasEm then
				tabelasEm = tabelasEm - dt
				if tabelasEm <= 0 then
					tabelasEm = nil -- segunda busca, uma vez so
					procurarTabelas()
					mostrarEstado()
				end
			end
		end)
	end)

	-- depois de renascer procura de novo
	table.insert(conexoes, player.CharacterAdded:Connect(function()
		for ch in pairs(personagens) do
			personagens[ch] = nil
		end
		if infLigado then
			task.delay(2, function()
				if infLigado then
					procurarTabelas()
					procurarModulos()
					mostrarEstado()
				end
			end)
		end
	end))

	limparNovas = function()
		aplicarFeno(false)
		voltarNormal()
	end
end)()

criarOpcao(abaFuncoes, "enable speed (CFrame)", "Anda mais rápido", function(ligado)
	if ligado then
		ligarFuncao("velocidade", andarRapido)
	else
		desligarFuncao("velocidade")
	end
end)
criarVelocidade(abaFuncoes)

-------------------- caixas de suprimento --------------------
;(function()
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local rotuloPegar = nil

	local function liberarBotao(botao)
		if not botao or not botao:IsA("ProximityPrompt") then
			return false
		end
		return pcall(function()
			botao.Enabled = true
			botao.HoldDuration = 0
			botao.RequiresLineOfSight = false
			botao.ClickablePrompt = true
			botao.MaxActivationDistance = 25
			botao:SetAttribute("ODistance", 25)
			for _, nome in ipairs({ "Busy", "Busy2", "Unavailable", "Unavailable2" }) do
				botao:SetAttribute(nome, false)
			end
		end)
	end

	local function abrir(drop)
		local parte = drop:FindFirstChild("GUIPart")
		if not liberarBotao(parte and parte:FindFirstChildWhichIsA("ProximityPrompt", true)) then
			liberarBotao(drop:FindFirstChildWhichIsA("ProximityPrompt", true))
		end
		local trava = drop:FindFirstChild("UnlockValue")
		if trava then
			pcall(function()
				trava.Value = 100
			end)
		end
	end

	local function cadaDrop(fn)
		local debris = workspace:FindFirstChild("Debris")
		local pasta = debris and (debris:FindFirstChild("SupplyCrates") or debris:FindFirstChild("SupplyCreates"))
		local total = 0
		if pasta then
			for _, drop in ipairs(pasta:GetChildren()) do
				if drop.Name == "Box" then
					total = total + 1
					pcall(fn, drop)
				end
			end
		end
		return total
	end

	local function pegarItens(drop)
		abrir(drop)
		local evento = ReplicatedStorage:FindFirstChild("SupplyClientEvent")
		local itens = drop:FindFirstChild("Items_Folder")
		if not (evento and evento:IsA("RemoteEvent") and itens) then
			return
		end
		for _, item in ipairs(itens:GetChildren()) do
			local pego = item:FindFirstChild("Taken")
			if not (pego and pego:IsA("ValueBase") and pego.Value == true) then
				evento:FireServer("Collect", item.Name)
			end
		end
	end

	local function repetir(intervalo, fn)
		local espera = 0
		return function(dt)
			espera = espera - dt
			if espera <= 0 then
				espera = intervalo
				fn()
			end
		end
	end

	criarOpcao(abaFuncoes, "Insta Open SupplyDrop", "Abre a caixa na hora", function(ligado)
		if ligado then
			ligarFuncao("abrirDrop", repetir(0.35, function()
				cadaDrop(abrir)
			end))
		else
			desligarFuncao("abrirDrop")
		end
	end)

	rotuloPegar = criarOpcao(abaFuncoes, "Auto Collect SupplyDrop", "Pega os itens sozinho", function(ligado)
		if ligado then
			ligarFuncao("pegarDrop", repetir(1, function()
				local total = cadaDrop(pegarItens)
				rotuloPegar.Text = total > 0 and ("Caixas no mapa: " .. total) or "Esperando uma caixa"
			end))
		else
			desligarFuncao("pegarDrop")
			rotuloPegar.Text = "Pega os itens sozinho"
		end
	end)
end)()

-------------------- aba sem arvore --------------------
-- linha com um botao de um clique
local function criarAcao(aba, nome, descricao, textoBotao, aoClicar)
	local y = aba.total * 119
	aba.total = aba.total + 1
	aba.cartao.Size = UDim2.new(0, 543, 0, aba.total * 119)
	aba.pagina.CanvasSize = UDim2.new(0, 0, 0, 160 + aba.total * 119)
	if y > 0 then
		caixa(aba.cartao, 0, y, 543, 2, BRANCO, 0.9)
	end

	texto(aba.cartao, nome, 26, y + 24, 340, 32, 26, BRANCO, Enum.Font.GothamBold)
	local rotulo = texto(aba.cartao, descricao, 26, y + 64, 350, 28, 22, Color3.fromRGB(175, 175, 180), Enum.Font.Gotham)

	local botao = novo("TextButton", {
		Position = UDim2.new(0, 390, 0, y + 30),
		Size = UDim2.new(0, 132, 0, 60),
		BackgroundColor3 = Color3.fromRGB(80, 80, 85),
		Text = textoBotao,
		TextSize = 24,
		TextColor3 = BRANCO,
		Font = Enum.Font.GothamBold,
	}, aba.cartao)
	canto(botao, 18)

	botao.Activated:Connect(function()
		tocarClique()
		aoClicar(botao, rotulo)
	end)
end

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

local function avisar(titulo, mensagem)
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", { Title = titulo, Text = mensagem, Duration = 5 })
	end)
end

local abaArvore = criarAba("sem arvore", "Sem arvore")

criarAcao(abaArvore, "corta arvore", "Remove as arvores do mapa.", "cortar", function(botao, rotulo)
	if cortando then
		return
	end
	cortando = true
	botao.BackgroundColor3 = Color3.fromRGB(52, 199, 89)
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
		rotulo.Text = #lista .. " arvores removidas"
		botao.BackgroundColor3 = Color3.fromRGB(80, 80, 85)
		cortando = false
	end)
end)

-------------------- campo limpo --------------------
local limparCampo

;(function()
	local terreno = workspace.Terrain
	local rotulo = nil
	local ligado = false
	local pedido = 0
	local usouDecoracao = false
	local decoracaoAntiga = true
	local corAntiga = nil
	local copias = {} -- pedacos do mapa antes da troca, para voltar

	-- o mapa em pedacos de 512 x 256 x 512 studs (medidas em blocos de 4)
	local LADO, ALTURA = 128, 64
	local pedacos = {}
	for x = -1024, 896, LADO do
		for z = -1024, 896, LADO do
			for y = -64, 128, ALTURA do
				table.insert(pedacos, Vector3.new(x, y, z))
			end
		end
	end

	-- tenta desligar o gramado direto no Terreno
	local function decoracao(valor)
		local ok = pcall(function()
			terreno.Decoration = valor
		end)
		if not ok and type(sethiddenproperty) == "function" then
			ok = pcall(sethiddenproperty, terreno, "Decoration", valor)
		end
		return ok
	end

	-- plano B: troca a grama por grama lisa, sem as pontas
	local function trocarGrama(meuPedido)
		if not corAntiga then
			pcall(function()
				corAntiga = terreno:GetMaterialColor(Enum.Material.LeafyGrass)
				terreno:SetMaterialColor(Enum.Material.LeafyGrass, terreno:GetMaterialColor(Enum.Material.Grass))
			end)
		end
		local falhas = 0
		for i, inicio in ipairs(pedacos) do
			if meuPedido ~= pedido then
				return
			end
			local fim = inicio + Vector3.new(LADO, ALTURA, LADO)
			local ok = pcall(function()
				if not copias[i] then
					local canto16 = Vector3int16.new(inicio.X, inicio.Y, inicio.Z)
					local ultimo = Vector3int16.new(fim.X - 1, fim.Y - 1, fim.Z - 1)
					copias[i] = { regiao = terreno:CopyRegion(Region3int16.new(canto16, ultimo)), canto = canto16 }
				end
				terreno:ReplaceMaterial(Region3.new(inicio * 4, fim * 4), 4,
					Enum.Material.Grass, Enum.Material.LeafyGrass)
			end)
			if not ok then
				falhas = falhas + 1
			end
			if i % 8 == 0 then
				rotulo.Text = "Limpando " .. math.floor(i / #pedacos * 100) .. "%"
				task.wait()
			end
		end
		rotulo.Text = falhas < #pedacos and "Campo limpo" or "Não consegui limpar"
	end

	local function devolverGrama(meuPedido)
		local feitos = 0
		for i, item in pairs(copias) do
			if meuPedido ~= pedido then
				return
			end
			pcall(function()
				terreno:PasteRegion(item.regiao, item.canto, true)
				item.regiao:Destroy()
			end)
			copias[i] = nil
			feitos = feitos + 1
			if feitos % 8 == 0 then
				task.wait()
				if meuPedido ~= pedido then
					return
				end
			end
		end
		if corAntiga then
			pcall(function()
				terreno:SetMaterialColor(Enum.Material.LeafyGrass, corAntiga)
			end)
			corAntiga = nil
		end
		rotulo.Text = "Tira o gramado do mapa"
	end

	local function mudar(valor)
		if valor == ligado then
			return
		end
		ligado = valor
		pedido = pedido + 1
		local meuPedido = pedido
		if ligado then
			pcall(function()
				decoracaoAntiga = terreno.Decoration
			end)
			usouDecoracao = decoracao(false)
			if usouDecoracao then
				rotulo.Text = "Campo limpo"
				return
			end
			task.spawn(trocarGrama, meuPedido)
		elseif usouDecoracao then
			decoracao(decoracaoAntiga)
			usouDecoracao = false
			rotulo.Text = "Tira o gramado do mapa"
		else
			rotulo.Text = "Voltando a grama..."
			task.spawn(devolverGrama, meuPedido)
		end
	end

	rotulo = criarOpcao(abaArvore, "campo limpo", "Tira o gramado do mapa", mudar)

	limparCampo = function()
		mudar(false)
	end
end)()

-------------------- abas Player e Visuals --------------------
local limparExtras

;(function()
	local ultimoSeguro = nil

	-- chama a funcao so de tempo em tempo (sem lag)
	local function aCada(intervalo, fn)
		local espera = 0
		return function(dt)
			espera = espera - dt
			if espera <= 0 then
				espera = intervalo
				fn()
			end
		end
	end

	---------------- etiquetas ----------------
	local function apagarEtiqueta(tabela, chave)
		if tabela[chave] then
			tabela[chave].bb:Destroy()
			tabela[chave] = nil
		end
	end

	local function limparEtiquetas(tabela)
		for chave in pairs(tabela) do
			apagarEtiqueta(tabela, chave)
		end
	end

	local function acharParte(alvo)
		if not alvo then
			return nil
		end
		if alvo:IsA("BasePart") then
			return alvo
		end
		if alvo:IsA("Model") and alvo.PrimaryPart then
			return alvo.PrimaryPart
		end
		return alvo:FindFirstChildWhichIsA("BasePart", true)
	end

	local function marcar(tabela, chave, alvo, escrito, cor)
		local parte = acharParte(alvo)
		if not parte then
			apagarEtiqueta(tabela, chave)
			return
		end
		local item = tabela[chave]
		if item and item.bb.Parent and item.bb.Adornee == parte then
			item.lbl.Text = escrito
			return
		end
		apagarEtiqueta(tabela, chave)

		local bb = novo("BillboardGui", {
			Name = "HubEtiqueta",
			Adornee = parte,
			Size = UDim2.new(0, 200, 0, 30),
			StudsOffset = Vector3.new(0, 2.5, 0),
			AlwaysOnTop = true,
			ResetOnSpawn = false,
		}, playerGui)
		local lbl = novo("TextLabel", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Text = escrito,
			TextColor3 = cor,
			TextStrokeTransparency = 0.2,
			TextSize = 14,
			Font = Enum.Font.GothamBold,
		}, bb)
		tabela[chave] = { bb = bb, lbl = lbl }
	end

	local function apagarSumidos(tabela, ativos)
		for chave in pairs(tabela) do
			if not ativos[chave] then
				apagarEtiqueta(tabela, chave)
			end
		end
	end

	---------------- Visuals ----------------
	local distancias, sinalizador, caixas, locais = {}, {}, {}, {}

	local function verDistancias()
		local ativos = {}
		for _, outro in ipairs(Players:GetPlayers()) do
			local char = outro.Character
			if outro ~= player and char then
				ativos[outro] = true
				local valor = outro:FindFirstChild("DistanceTravelled", true)
				local escrito = outro.Name
				if valor and valor:IsA("ValueBase") then
					escrito = escrito .. " [" .. tostring(valor.Value) .. "]"
				end
				marcar(distancias, outro, char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart"),
					escrito, Color3.fromRGB(0, 255, 120))
			end
		end
		apagarSumidos(distancias, ativos)
	end

	local function verSinalizador()
		local arma = workspace:FindFirstChild("FlareGunPickUp", true)
		if arma then
			marcar(sinalizador, "arma", arma, "Flare Gun", Color3.fromRGB(0, 225, 255))
		else
			apagarEtiqueta(sinalizador, "arma")
		end
	end

	local function verCaixas()
		local ativos = {}
		local debris = workspace:FindFirstChild("Debris")
		local pasta = debris and (debris:FindFirstChild("SupplyCrates") or debris:FindFirstChild("SupplyCreates"))
		if pasta then
			for _, filho in ipairs(pasta:GetChildren()) do
				if filho.Name == "Box" then
					ativos[filho] = true
					marcar(caixas, filho, filho, "Supply Drop", Color3.fromRGB(251, 255, 0))
				end
			end
		end
		apagarSumidos(caixas, ativos)
	end

	local function verLocais()
		local ativos = {}
		local filtro = workspace:FindFirstChild("Filter")
		local pasta = filtro and filtro:FindFirstChild("LocationPoints")
		if pasta then
			for _, local_ in ipairs(pasta:GetChildren()) do
				ativos[local_] = true
				local nome = local_.Name:gsub("MSG$", ""):gsub("_", " ")
				marcar(locais, local_, local_, "[LOCATION] " .. nome, Color3.fromRGB(255, 136, 0))
			end
		end
		apagarSumidos(locais, ativos)
	end

	local function opcaoVisual(aba, nome, descricao, chave, fn, tabela)
		criarOpcao(aba, nome, descricao, function(ligado)
			if ligado then
				ligarFuncao(chave, aCada(0.25, fn))
			else
				desligarFuncao(chave)
				limparEtiquetas(tabela)
			end
		end)
	end

	---------------- Player ----------------
	local function recuperarPosicao()
		local _, hum, root = meuPersonagem()
		if not hum or not root then
			return
		end
		local y = root.Position.Y
		local limite = tonumber(workspace.FallenPartsDestroyHeight) or -500
		if hum.FloorMaterial ~= Enum.Material.Air and hum.Health > 0 and y > limite + 35 then
			ultimoSeguro = root.CFrame
			return
		end
		if (y <= limite + 30 or root.AssemblyLinearVelocity.Y <= -175) and ultimoSeguro then
			root.CFrame = ultimoSeguro + Vector3.new(0, 4, 0)
			root.AssemblyLinearVelocity = Vector3.new()
			root.AssemblyAngularVelocity = Vector3.new()
		end
	end

	local function semEsperaDePulo()
		local _, hum = meuPersonagem()
		if not hum then
			return
		end
		hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
		if hum.UseJumpPower ~= false and hum.JumpPower <= 0 then
			hum.JumpPower = 50
		elseif hum.UseJumpPower == false and hum.JumpHeight <= 0 then
			hum.JumpHeight = 7.2
		end
	end

	---------------- controle deslizante ----------------
	local function criarControle(aba, nome, minimo, maximo, inicial, passo, aoMudar)
		local y = aba.total * 119
		aba.total = aba.total + 1
		aba.cartao.Size = UDim2.new(0, 543, 0, aba.total * 119)
		aba.pagina.CanvasSize = UDim2.new(0, 0, 0, 160 + aba.total * 119)
		if y > 0 then
			caixa(aba.cartao, 0, y, 543, 2, BRANCO, 0.9)
		end

		local formato = passo < 1 and "%.2f" or "%d"
		local rotulo = texto(aba.cartao, nome .. ": " .. string.format(formato, inicial), 26, y + 22, 490, 32, 26, BRANCO, Enum.Font.GothamBold)
		local trilho = caixa(aba.cartao, 40, y + 78, 463, 12, Color3.fromRGB(80, 80, 85), 0, 6)
		local parte = (inicial - minimo) / (maximo - minimo)
		local cheio = caixa(trilho, 0, 0, 0, 12, Color3.fromRGB(52, 199, 89), 0, 6)
		cheio.Size = UDim2.new(parte, 0, 1, 0)
		local bola = caixa(trilho, 0, 0, 34, 34, BRANCO, 0, 17)
		bola.AnchorPoint = Vector2.new(0.5, 0.5)
		bola.Position = UDim2.new(parte, 0, 0.5, 0)

		local area = botaoInvisivel(aba.cartao, 14, y + 56, 515, 58)
		local arrastando = nil

		local function mover(x)
			local p = math.clamp((x - trilho.AbsolutePosition.X) / math.max(trilho.AbsoluteSize.X, 1), 0, 1)
			local valor = minimo + math.floor(p * (maximo - minimo) / passo + 0.5) * passo
			local posicao = (valor - minimo) / (maximo - minimo)
			cheio.Size = UDim2.new(posicao, 0, 1, 0)
			bola.Position = UDim2.new(posicao, 0, 0.5, 0)
			rotulo.Text = nome .. ": " .. string.format(formato, valor)
			aoMudar(valor)
		end

		area.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
				arrastando = input
				tocarClique()
				mover(input.Position.X)
			end
		end)
		table.insert(conexoes, UserInputService.InputChanged:Connect(function(input)
			if arrastando and (input == arrastando or input.UserInputType == Enum.UserInputType.MouseMovement) then
				mover(input.Position.X)
			end
		end))
		table.insert(conexoes, UserInputService.InputEnded:Connect(function(input)
			if input == arrastando or input.UserInputType == Enum.UserInputType.MouseButton1 then
				arrastando = nil
			end
		end))
	end

	---------------- montar as abas ----------------
	local abaPlayer = criarAba("Player", "Player")

	criarOpcao(abaPlayer, "Safe Position Recovery", "Volta se cair do mapa", function(ligado)
		if ligado then
			ultimoSeguro = nil
			ligarFuncao("recuperar", recuperarPosicao)
		else
			desligarFuncao("recuperar")
		end
	end)

	criarOpcao(abaPlayer, "No Jump Cooldown", "Mantém o pulo liberado", function(ligado)
		if ligado then
			ligarFuncao("pulo", semEsperaDePulo)
		else
			desligarFuncao("pulo")
		end
	end)

	local abaVisuals = criarAba("Visuals", "Visuals")
	opcaoVisual(abaVisuals, "Show Distance Travelled", "Nome e distância andada", "distancia", verDistancias, distancias)
	opcaoVisual(abaVisuals, "Flare Gun ESP", "Marca a arma sinalizadora", "flare", verSinalizador, sinalizador)
	opcaoVisual(abaVisuals, "SupplyDrop ESP", "Marca as caixas", "drop", verCaixas, caixas)
	opcaoVisual(abaVisuals, "Location ESP", "Marca os locais", "locais", verLocais, locais)

	---------------- aba rake ataca ----------------
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local alcance = 12
	local intervaloGolpe = 0.12
	local equiparSozinho = true
	local atacando = false
	local tempoGolpe = 0
	local rakeAtual = nil
	local proximaBusca = 0
	local rotuloAura = nil

	local function avisar(escrito)
		if rotuloAura and rotuloAura.Text ~= escrito then
			rotuloAura.Text = escrito
		end
	end

	local function nomeDeRake(obj)
		local n = string.lower(obj.Name):gsub("%s", "")
		return n == "rake" or n == "therake"
	end

	local function acharRake()
		local direto = workspace:FindFirstChild("Rake")
		if direto then
			return direto
		end
		if rakeAtual and rakeAtual.Parent then
			return rakeAtual
		end
		rakeAtual = nil
		-- procura no mapa todo so 1 vez por segundo (sem lag)
		if tick() < proximaBusca then
			return nil
		end
		proximaBusca = tick() + 1
		for _, obj in ipairs(workspace:GetDescendants()) do
			if obj:IsA("Model") and nomeDeRake(obj) then
				rakeAtual = obj
				break
			end
		end
		return rakeAtual
	end

	local function ehBastao(obj)
		if not obj:IsA("Tool") then
			return false
		end
		local n = string.lower(obj.Name)
		return string.find(n, "stun", 1, true) ~= nil and string.find(n, "stick", 1, true) ~= nil
	end

	local function acharBastao(onde)
		if not onde then
			return nil
		end
		for _, obj in ipairs(onde:GetChildren()) do
			if ehBastao(obj) then
				return obj
			end
		end
		return nil
	end

	local function parteMaisPerto(rake, base, posicao)
		local melhor, menor = base, (base.Position - posicao).Magnitude
		for _, nome in ipairs({ "Head", "Torso", "UpperTorso", "LowerTorso", "HumanoidRootPart" }) do
			local parte = rake:FindFirstChild(nome)
			if parte and parte:IsA("BasePart") then
				local d = (parte.Position - posicao).Magnitude
				if d < menor then
					melhor, menor = parte, d
				end
			end
		end
		return melhor, menor
	end

	local function temForca()
		local energia = ReplicatedStorage:FindFirstChild("StationPower")
		if energia and energia:IsA("ValueBase") and energia.Value ~= true then
			avisar("Sem energia na estação")
			return false
		end
		if funcoes.stamina then
			return true
		end
		local pegar = ReplicatedStorage:FindFirstChild("GSTMNA")
		if pegar and pegar:IsA("BindableFunction") then
			local ok, valor = pcall(function()
				return pegar:Invoke()
			end)
			if ok and type(valor) == "number" and valor < 12 then
				avisar("Sem stamina")
				return false
			end
		end
		return true
	end

	local function golpear(evento, alvo)
		pcall(function()
			evento:FireServer("S")
		end)
		if not funcoes.stamina then
			local gastar = ReplicatedStorage:FindFirstChild("TKSMNA")
			if gastar and gastar:IsA("BindableEvent") then
				gastar:Fire(12)
			end
		end
		pcall(function()
			evento:FireServer("H", alvo)
		end)
	end

	local function passoDoAtaque(dt)
		tempoGolpe = tempoGolpe + dt
		local char, hum, root = meuPersonagem()
		if not hum or not root or hum.Health <= 0 then
			return
		end

		local rake = acharRake()
		if not rake then
			avisar("Rake não está no mapa")
			return
		end
		local vida = rake:FindFirstChild("Monster")
		if not (vida and vida:IsA("Humanoid")) then
			vida = rake:FindFirstChildWhichIsA("Humanoid", true)
		end
		if vida and vida.Health <= 0 then
			avisar("Rake caído")
			return
		end
		local base = rake:FindFirstChild("HumanoidRootPart", true) or acharParte(rake)
		if not base then
			return
		end
		local alvo, distancia = parteMaisPerto(rake, base, root.Position)
		if distancia > alcance then
			avisar("Rake fora do alcance")
			return
		end

		local bastao = acharBastao(char)
		if not bastao then
			local guardado = acharBastao(player:FindFirstChildOfClass("Backpack"))
			if guardado and equiparSozinho then
				pcall(function()
					hum:EquipTool(guardado)
				end)
			else
				avisar(guardado and "Equipe o StunStick" or "Você não tem o StunStick")
			end
			return
		end
		local evento = bastao:FindFirstChild("Event", true)
		if not (evento and evento:IsA("RemoteEvent")) then
			avisar("StunStick sem o Event")
			return
		end
		local ponta = bastao:FindFirstChild("HitPart", true)
		if ponta and ponta:IsA("BasePart") then
			pcall(function()
				ponta.CanTouch = true
				ponta.CanQuery = true
			end)
		end

		if tempoGolpe >= intervaloGolpe and temForca() then
			tempoGolpe = 0
			avisar("Atacando o Rake")
			golpear(evento, alvo)
		end
	end

	local abaAtaque = criarAba("rake ataca", "Rake ataca")

	local alternarAura
	rotuloAura, alternarAura = criarOpcao(abaAtaque, "Rake Killaura", "Bate no Rake perto (tecla R)", function(ligado)
		atacando = ligado
		if ligado then
			tempoGolpe = 0
			ligarFuncao("aura", passoDoAtaque)
		else
			desligarFuncao("aura")
			avisar("Bate no Rake perto (tecla R)")
		end
		pcall(function()
			game:GetService("StarterGui"):SetCore("SendNotification", {
				Title = "Rake Killaura",
				Text = atacando and "Ligado" or "Desligado",
				Duration = 1,
			})
		end)
	end)

	criarControle(abaAtaque, "Killaura Range", 6, 30, alcance, 1, function(valor)
		alcance = valor
	end)

	criarControle(abaAtaque, "Killaura Delay", 0.05, 0.6, intervaloGolpe, 0.01, function(valor)
		intervaloGolpe = valor
	end)

	criarOpcao(abaAtaque, "Killaura Auto Equip", "Equipa o StunStick sozinho", function(ligado)
		equiparSozinho = ligado
	end, equiparSozinho)

	-- Toggle Killaura: tecla R no teclado
	table.insert(conexoes, UserInputService.InputBegan:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.R and not UserInputService:GetFocusedTextBox() then
			alternarAura()
		end
	end))

	limparExtras = function()
		for _, chave in ipairs({ "recuperar", "pulo", "distancia", "flare", "drop", "locais", "aura" }) do
			desligarFuncao(chave)
		end
		for _, tabela in ipairs({ distancias, sinalizador, caixas, locais }) do
			limparEtiquetas(tabela)
		end
	end
end)()

-------------------- busca --------------------
campoBusca:GetPropertyChangedSignal("Text"):Connect(function()
	local procurado = string.lower(campoBusca.Text)
	for _, aba in ipairs(abas) do
		aba.botao.Visible = string.find(string.lower(aba.nome), procurado, 1, true) ~= nil
	end
end)

-------------------- botao abrir / fechar --------------------
local botaoAbrir = novo("ImageButton", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(865 / 2340, 0, 0, 0),
	Size = UDim2.new(0, 134, 0, 131),
	BackgroundColor3 = Color3.fromRGB(45, 48, 58),
	Image = IMG_BOTAO,
	ZIndex = 10,
}, gui)
canto(botaoAbrir, 24)
novo("UIStroke", { Color = Color3.fromRGB(65, 165, 255), Thickness = 3 }, botaoAbrir)
local escalaBotao = novo("UIScale", {}, botaoAbrir)

-------------------- tamanho na tela --------------------
local aberta = false
local telaGrande = false

local function escalas()
	local tela = gui.AbsoluteSize
	local base = math.min(tela.X / 2340, tela.Y / 1080)
	local escala = base
	if telaGrande then
		escala = math.min(tela.X / 1032, tela.Y / 855) * 0.96
	end
	return base, escala
end

local function ajustar()
	local base, escala = escalas()
	escalaBotao.Scale = base
	escalaJanela.Scale = escala
	if telaGrande then
		janela.AnchorPoint = Vector2.new(0.5, 0.5)
		janela.Position = UDim2.new(0.5, 0, 0.5, 0)
	else
		janela.AnchorPoint = Vector2.new(0.5, 0)
		janela.Position = UDim2.new(0.5, 0, 113 / 1080, 0)
	end
end

gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(ajustar)
ajustar()

-------------------- abrir e fechar --------------------
local tweenMusica = nil

local function mudarVolume(volume, tempo)
	if tweenMusica then
		tweenMusica:Cancel()
	end
	tweenMusica = TweenService:Create(musica, TweenInfo.new(tempo), { Volume = volume })
	tweenMusica:Play()
	return tweenMusica
end

local function abrir()
	aberta = true
	janela.Visible = true
	local _, escala = escalas()
	escalaJanela.Scale = escala * 0.9
	TweenService:Create(escalaJanela, TweenInfo.new(0.2), { Scale = escala }):Play()

	-- continua de onde parou e o volume volta
	if musica.IsPaused then
		musica:Resume()
	elseif not musica.IsPlaying then
		musica:Play()
	end
	mudarVolume(VOLUME_MUSICA, 1)
end

local function fechar()
	aberta = false
	janela.Visible = false

	-- o som vai parando suavemente
	local tween = mudarVolume(0, 2)
	tween.Completed:Connect(function(estado)
		if estado == Enum.PlaybackState.Completed and not aberta then
			musica:Pause()
		end
	end)
end

botaoMin.Activated:Connect(function()
	tocarClique()
	fechar()
end)

botaoX.Activated:Connect(function()
	tocarClique()
	fechar()
end)

botaoGrande.Activated:Connect(function()
	telaGrande = not telaGrande
	ajustar()
end)

-- o botao pode ser arrastado; um toque abre ou fecha
local toque = nil
local inicioToque = nil
local inicioBotao = nil
local arrastou = false

botaoAbrir.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
		toque = input
		inicioToque = input.Position
		inicioBotao = botaoAbrir.Position
		arrastou = false
	end
end)

table.insert(conexoes, UserInputService.InputChanged:Connect(function(input)
	if not toque then
		return
	end
	if input == toque or input.UserInputType == Enum.UserInputType.MouseMovement then
		local d = input.Position - inicioToque
		if math.abs(d.X) > 8 or math.abs(d.Y) > 8 then
			arrastou = true
		end
		if arrastou then
			botaoAbrir.Position = UDim2.new(
				inicioBotao.X.Scale, inicioBotao.X.Offset + d.X,
				inicioBotao.Y.Scale, inicioBotao.Y.Offset + d.Y
			)
		end
	end
end))

table.insert(conexoes, UserInputService.InputEnded:Connect(function(input)
	if input == toque then
		toque = nil
	end
end))

botaoAbrir.Activated:Connect(function()
	if arrastou then
		arrastou = false
		return
	end
	tocarClique()
	if aberta then
		fechar()
	else
		abrir()
	end
end)

_G.HubTestLimpar = function()
	for _, conexao in ipairs(conexoes) do
		conexao:Disconnect()
	end
	desligarEsp()
	desligarPlayers()
	desligarFuncao("queda")
	desligarFuncao("stamina")
	desligarFuncao("velocidade")
	desligarFuncao("abrirDrop")
	desligarFuncao("pegarDrop")
	limparNovas()
	limparCampo()
	desligarFullbright()
	limparExtras()
	espGui:Destroy()
	gui:Destroy()
end
