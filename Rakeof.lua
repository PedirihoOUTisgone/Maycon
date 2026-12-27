-- HUB 7W7 (LocalScript) - interface propria, sem HttpGet

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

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

local function criarOpcao(aba, nome, descricao, aoMudar)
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

	local ligado = false
	local function setEstado(novoEstado, disparar)
		ligado = novoEstado == true
		TweenService:Create(bolinha, TweenInfo.new(0.2), {
			Position = UDim2.new(0, ligado and 33 or 3, 0, 3),
		}):Play()
		TweenService:Create(trilho, TweenInfo.new(0.2), {
			BackgroundColor3 = ligado and Color3.fromRGB(52, 199, 89) or Color3.fromRGB(80, 80, 85),
		}):Play()
		if disparar and aoMudar then
			aoMudar(ligado)
		end
	end

	botao.Activated:Connect(function()
		tocarClique()
		setEstado(not ligado, true)
	end)

	return rotulo, {
		Set = function(_, v)
			setEstado(v == true, true)
		end,
		Get = function()
			return ligado
		end,
	}
end

local function criarControle(aba, nome, minimo, maximo, inicial, casasDecimais, aoMudar)
	local dec = casasDecimais or 0
	local mult = 10 ^ dec
	local function formatar(val)
		if dec <= 0 then
			return tostring(math.floor(val + 0.5))
		end
		return string.format("%." .. tostring(dec) .. "f", val)
	end

	local y = aba.total * 119
	aba.total = aba.total + 1
	aba.cartao.Size = UDim2.new(0, 543, 0, aba.total * 119)
	aba.pagina.CanvasSize = UDim2.new(0, 0, 0, 160 + aba.total * 119)
	if y > 0 then
		caixa(aba.cartao, 0, y, 543, 2, BRANCO, 0.9)
	end

	local rotulo = texto(aba.cartao, nome .. ": " .. formatar(inicial), 26, y + 22, 490, 32, 26, BRANCO, Enum.Font.GothamBold)
	local trilho = caixa(aba.cartao, 40, y + 78, 463, 12, Color3.fromRGB(80, 80, 85), 0, 6)
	local parte = math.clamp((inicial - minimo) / math.max(maximo - minimo, 1e-6), 0, 1)
	local cheio = caixa(trilho, 0, 0, 0, 12, Color3.fromRGB(52, 199, 89), 0, 6)
	cheio.Size = UDim2.new(parte, 0, 1, 0)
	local bola = caixa(trilho, 0, 0, 34, 34, BRANCO, 0, 17)
	bola.AnchorPoint = Vector2.new(0.5, 0.5)
	bola.Position = UDim2.new(parte, 0, 0.5, 0)

	local area = botaoInvisivel(aba.cartao, 14, y + 56, 515, 58)
	local arrastando = nil

	local function mover(x)
		local p = math.clamp((x - trilho.AbsolutePosition.X) / math.max(trilho.AbsoluteSize.X, 1), 0, 1)
		local bruto = minimo + p * (maximo - minimo)
		local valor = math.clamp(math.floor(bruto * mult + 0.5) / mult, minimo, maximo)
		local posicao = math.clamp((valor - minimo) / math.max(maximo - minimo, 1e-6), 0, 1)
		cheio.Size = UDim2.new(posicao, 0, 1, 0)
		bola.Position = UDim2.new(posicao, 0, 0.5, 0)
		rotulo.Text = nome .. ": " .. formatar(valor)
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

local function criarTecla(aba, nome, teclaInicial, aoAcionar)
	local y = aba.total * 119
	aba.total = aba.total + 1
	aba.cartao.Size = UDim2.new(0, 543, 0, aba.total * 119)
	aba.pagina.CanvasSize = UDim2.new(0, 0, 0, 160 + aba.total * 119)
	if y > 0 then
		caixa(aba.cartao, 0, y, 543, 2, BRANCO, 0.9)
	end

	local teclaAtual = teclaInicial or Enum.KeyCode.R
	local ouvindo = false
	texto(aba.cartao, nome, 26, y + 24, 340, 32, 26, BRANCO, Enum.Font.GothamBold)
	texto(aba.cartao, "Clique para trocar a tecla", 26, y + 64, 350, 28, 22, Color3.fromRGB(175, 175, 180), Enum.Font.Gotham)

	local botao = novo("TextButton", {
		Position = UDim2.new(0, 380, 0, y + 30),
		Size = UDim2.new(0, 142, 0, 60),
		BackgroundColor3 = Color3.fromRGB(80, 80, 85),
		Text = teclaAtual.Name,
		TextSize = 20,
		TextColor3 = BRANCO,
		Font = Enum.Font.GothamBold,
	}, aba.cartao)
	canto(botao, 18)

	botao.Activated:Connect(function()
		tocarClique()
		ouvindo = true
		botao.BackgroundColor3 = Color3.fromRGB(65, 165, 255)
		botao.Text = "..."
	end)

	table.insert(conexoes, UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if ouvindo then
			if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode ~= Enum.KeyCode.Unknown then
				teclaAtual = input.KeyCode
				ouvindo = false
				botao.BackgroundColor3 = Color3.fromRGB(80, 80, 85)
				botao.Text = teclaAtual.Name
			end
			return
		end
		if not gameProcessed and input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == teclaAtual then
			if aoAcionar then
				aoAcionar()
			end
		end
	end))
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

	local inicio = Vector2.new(camera.ViewportSize.X / 2, 0)
	local fim = Vector2.new(meio, minY)
	local d = fim - inicio
	v.risco.Position = UDim2.new(0, (inicio.X + fim.X) / 2, 0, (inicio.Y + fim.Y) / 2)
	v.risco.Size = UDim2.new(0, d.Magnitude, 0, 1)
	v.risco.Rotation = math.deg(math.atan2(d.Y, d.X))
	v.risco.Visible = true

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

	if vel.Y < -35 then
		root.AssemblyLinearVelocity = Vector3.new(vel.X, -35, vel.Z)
	end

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

local function ehStamina(nome)
	local n = string.lower(nome)
	for _, ruim in ipairs({ "max", "min", "regen", "drain", "cost", "speed", "stamp", "rate", "delay" }) do
		if string.find(n, ruim) then
			return false
		end
	end
	for _, bom in ipairs({ "stam", "energy", "energia", "folego", "breath" }) do
		if string.find(n, bom) then
			return true
		end
	end
	return false
end

local achados = {}
local anteriores = {}
local tempoBusca = 0

local function olharObjeto(obj)
	if (obj:IsA("NumberValue") or obj:IsA("IntValue")) and ehStamina(obj.Name) then
		table.insert(achados, { obj = obj })
	end
	local ok, atributos = pcall(function()
		return obj:GetAttributes()
	end)
	if ok then
		for nome, valor in pairs(atributos) do
			if type(valor) == "number" and ehStamina(nome) then
				table.insert(achados, { obj = obj, atributo = nome })
			end
		end
	end
end

local function procurarStamina()
	achados = {}
	local lugares = { player }
	if player.Character then
		table.insert(lugares, player.Character)
	end
	local pasta = ReplicatedStorage:FindFirstChild(player.Name, true)
	if pasta then
		table.insert(lugares, pasta)
	end
	for _, lugar in ipairs(lugares) do
		olharObjeto(lugar)
		for _, obj in ipairs(lugar:GetDescendants()) do
			olharObjeto(obj)
		end
	end
end

local function encherStamina()
	for _, item in ipairs(achados) do
		local obj = item.obj
		local chave = item.atributo or "Value"
		local atual, maximo
		if item.atributo then
			atual = obj:GetAttribute(item.atributo)
			maximo = obj:GetAttribute("Max" .. item.atributo)
		else
			atual = obj.Value
			local irmao = obj.Parent and obj.Parent:FindFirstChild("Max" .. obj.Name)
			if irmao and (irmao:IsA("NumberValue") or irmao:IsA("IntValue")) then
				maximo = irmao.Value
			end
		end
		if type(atual) == "number" then
			anteriores[obj] = anteriores[obj] or {}
			local antes = anteriores[obj][chave]
			if antes and atual < antes then
				local subiu = antes + (antes - atual)
				if type(maximo) == "number" then
					subiu = math.max(antes, math.min(subiu, maximo))
				end
				if item.atributo then
					obj:SetAttribute(item.atributo, subiu)
				else
					obj.Value = subiu
				end
				atual = subiu
			end
			anteriores[obj][chave] = atual
		end
	end
end

-------------------- rake combat / killaura --------------------
_G.RakeKillAura = false
_G.RakeAuraRange = 12
_G.RakeAuraDelay = 0.12
_G.RakeAuraAutoEquip = true

local auraT = 0
local aura = {
	rk = nil,
	rr = nil,
	rh = nil,
	stick = nil,
	ev = nil,
	hp = nil,
	bp = nil,
}

local function auraClearRake()
	aura.rk = nil
	aura.rr = nil
	aura.rh = nil
end

local function auraClearStick()
	aura.stick = nil
	aura.ev = nil
	aura.hp = nil
end

local function auraIsStick(v)
	if not (v and v:IsA("Tool")) then
		return false
	end
	local n = string.lower(v.Name)
	return n == "stunstick" or (string.find(n, "stun", 1, true) and string.find(n, "stick", 1, true)) ~= nil
end

local function auraGetRake()
	local rk = aura.rk
	if not (rk and rk.Parent) then
		rk = Workspace:FindFirstChild("Rake", true)
		aura.rk = rk
		aura.rr = nil
		aura.rh = nil
	end
	if not rk then
		return nil
	end
	local rh = aura.rh
	if not (rh and rh.Parent) then
		rh = rk:FindFirstChild("Monster") or rk:FindFirstChildWhichIsA("Humanoid", true)
		aura.rh = rh
	end
	if rh and rh.Health and rh.Health <= 0 then
		return nil
	end
	local rr = aura.rr
	if not (rr and rr.Parent) then
		rr = rk:FindFirstChild("HumanoidRootPart") or rk:FindFirstChild("HumanoidRootPart", true)
		aura.rr = rr
	end
	if not rr then
		return nil
	end
	return rk, rr, rh
end

local function auraGetPart(rk, rr, pos)
	local best = rr
	local bd = rr and (rr.Position - pos).Magnitude or math.huge
	local names = { "Head", "Torso", "UpperTorso", "LowerTorso", "HumanoidRootPart" }
	for i = 1, #names do
		local v = rk:FindFirstChild(names[i], true)
		if v and v:IsA("BasePart") then
			local d = (v.Position - pos).Magnitude
			if d < bd then
				best = v
				bd = d
			end
		end
	end
	return best
end

local function auraGetStick()
	local ch, hum = meuPersonagem()
	if not ch then
		return nil
	end
	local s = aura.stick
	if not (s and s.Parent) then
		s = nil
		for _, v in ipairs(ch:GetChildren()) do
			if auraIsStick(v) then
				s = v
				break
			end
		end
		if not s then
			local bp = aura.bp
			if not (bp and bp.Parent) then
				bp = player:FindFirstChild("Backpack")
				aura.bp = bp
			end
			if bp then
				for _, v in ipairs(bp:GetChildren()) do
					if auraIsStick(v) then
						s = v
						break
					end
				end
			end
			if s and _G.RakeAuraAutoEquip == true then
				if hum then
					pcall(function()
						hum:EquipTool(s)
					end)
				end
				return nil
			end
		end
		aura.stick = s
		aura.ev = nil
		aura.hp = nil
	end
	if not (s and s.Parent == ch) then
		if s and _G.RakeAuraAutoEquip == true then
			if hum then
				pcall(function()
					hum:EquipTool(s)
				end)
			end
			auraClearStick()
		end
		return nil
	end
	local ev = aura.ev
	if not (ev and ev.Parent) then
		ev = s:FindFirstChild("Event", true)
		aura.ev = ev
	end
	local hp = aura.hp
	if not (hp and hp.Parent) then
		hp = s:FindFirstChild("HitPart", true)
		aura.hp = hp
	end
	return s, ev, hp
end

local function auraHasPower()
	local p = ReplicatedStorage:FindFirstChild("StationPower")
	if p and p:IsA("BoolValue") and p.Value ~= true then
		return false
	end
	return true
end

local function auraHasStamina()
	if _G.InfStamina == true then
		return true
	end
	local g = ReplicatedStorage:FindFirstChild("GSTMNA")
	if not g or not g:IsA("BindableFunction") then
		return true
	end
	local ok, val = pcall(function()
		return g:Invoke()
	end)
	return not ok or not val or val >= 12
end

local function auraTakeStamina()
	if _G.InfStamina == true then
		return
	end
	local tks = ReplicatedStorage:FindFirstChild("TKSMNA")
	if tks and tks:IsA("BindableEvent") then
		pcall(function()
			tks:Fire(12)
		end)
	end
end

local function auraPrepHitpart(hp)
	if not hp or not hp:IsA("BasePart") then
		return
	end
	pcall(function()
		hp.CanTouch = true
		hp.CanQuery = true
	end)
end

local function auraSwing(ev, hit)
	if not (ev and hit) then
		return
	end
	pcall(function()
		ev:FireServer("S")
	end)
	auraTakeStamina()
	pcall(function()
		ev:FireServer("H", hit)
	end)
end

table.insert(conexoes, Workspace.DescendantAdded:Connect(function(obj)
	if obj and obj.Name == "Rake" then
		auraClearRake()
		aura.rk = obj
	end
end))

table.insert(conexoes, Workspace.DescendantRemoved:Connect(function(obj)
	if obj == aura.rk or (obj and obj.Name == "Rake") then
		auraClearRake()
	end
end))

table.insert(conexoes, player.CharacterAdded:Connect(function()
	auraClearStick()
end))

table.insert(conexoes, RunService.Heartbeat:Connect(function(dt)
	if _G.RakeKillAura ~= true then
		auraT = 0
		return
	end
	auraT = auraT + dt
	pcall(function()
		local _, _, root = meuPersonagem()
		if not root then
			return
		end
		local rk, rr = auraGetRake()
		if not (rk and rr) then
			return
		end
		local range = math.clamp(tonumber(_G.RakeAuraRange) or 12, 6, 30)
		if (rr.Position - root.Position).Magnitude > range then
			return
		end
		local stick, ev, hp = auraGetStick()
		if not (stick and ev) then
			return
		end
		local hit = auraGetPart(rk, rr, root.Position)
		if not hit or (hit.Position - root.Position).Magnitude > range then
			return
		end
		auraPrepHitpart(hp)
		local delay = math.clamp(tonumber(_G.RakeAuraDelay) or 0.12, 0.05, 0.6)
		if auraT >= delay and auraHasPower() and auraHasStamina() then
			auraT = 0
			auraSwing(ev, hit)
		end
	end)
end))

-------------------- fullbright --------------------
local forcados = {}
local conexaoLuz = nil

local function forcar(obj, prop, valor)
	local item = { obj = obj, prop = prop, original = obj[prop] }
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

-------------------- aba rake ataca --------------------
local abaRakeAtaca = criarAba("rake ataca", "Rake Combat")

local _, killauraControle = criarOpcao(abaRakeAtaca, "Rake Killaura", "Ataca o Rake automaticamente", function(ligado)
	_G.RakeKillAura = ligado == true
	if not _G.RakeKillAura then
		auraT = 0
	end
end)

criarControle(abaRakeAtaca, "Killaura Range", 6, 30, _G.RakeAuraRange, 0, function(valor)
	_G.RakeAuraRange = valor
end)

criarControle(abaRakeAtaca, "Killaura Delay", 0.05, 0.6, _G.RakeAuraDelay, 2, function(valor)
	_G.RakeAuraDelay = valor
end)

criarOpcao(abaRakeAtaca, "Killaura Auto Equip", "Equipa o stunstick sozinho", function(ligado)
	_G.RakeAuraAutoEquip = ligado == true
end)

criarTecla(abaRakeAtaca, "Toggle Killaura", Enum.KeyCode.R, function()
	killauraControle:Set(not killauraControle:Get())
end)

-------------------- aba function --------------------
local abaFuncoes = criarAba("function", "function")

criarOpcao(abaFuncoes, "Delete fall damage", "Queda lenta e sem contar altura", function(ligado)
	if ligado then
		ligarFuncao("queda", semDanoDeQueda)
	else
		desligarFuncao("queda")
	end
end)

local textoStamina = nil
textoStamina = criarOpcao(abaFuncoes, "Infinite Stamina", "Desligado", function(ligado)
	if ligado then
		tempoBusca = 0
		anteriores = {}
		ligarFuncao("stamina", function(dt)
			tempoBusca = tempoBusca - dt
			if tempoBusca <= 0 then
				tempoBusca = 1
				procurarStamina()
				textoStamina.Text = #achados > 0 and "Stamina encontrada" or "Não achei a stamina"
			end
			encherStamina()
		end)
	else
		desligarFuncao("stamina")
		textoStamina.Text = "Desligado"
	end
end)

criarOpcao(abaFuncoes, "enable speed (CFrame)", "Anda mais rápido", function(ligado)
	if ligado then
		ligarFuncao("velocidade", andarRapido)
	else
		desligarFuncao("velocidade")
	end
end)
criarVelocidade(abaFuncoes)
-------------------- aba sem arvore --------------------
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

-------------------- abas Player e Visuals --------------------
local limparExtras

;(function()
	local ultimoSeguro = nil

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

	limparExtras = function()
		for _, chave in ipairs({ "recuperar", "pulo", "distancia", "flare", "drop", "locais" }) do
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
	_G.RakeKillAura = false
	for _, conexao in ipairs(conexoes) do
		conexao:Disconnect()
	end
	desligarEsp()
	desligarPlayers()
	desligarFuncao("queda")
	desligarFuncao("stamina")
	desligarFuncao("velocidade")
	desligarFullbright()
	limparExtras()
	espGui:Destroy()
	gui:Destroy()
end
