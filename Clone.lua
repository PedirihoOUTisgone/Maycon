local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local eu = Players.LocalPlayer
local playerGui = eu:WaitForChild("PlayerGui")

if _G.LimparClone then
	pcall(_G.LimparClone)
end

local clone = nil
local conexoes = {}
local conexoesUI = {}
local originais = {}
local animOriginais = {}
local nomeOriginal = nil
local alvoAtual = nil
local ocupado = false

local TAMANHO = 0.7
local BRANCO = Color3.fromRGB(245, 245, 245)
local CINZA = Color3.fromRGB(130, 130, 130)
local FUNDO = Color3.fromRGB(22, 22, 22)
local CAMPO = Color3.fromRGB(34, 34, 34)
local VERDE = Color3.fromRGB(46, 196, 50)

local PADRAO_R6 = {
	idle = "http://www.roblox.com/asset/?id=180435571",
	walk = "http://www.roblox.com/asset/?id=180426354",
	run = "http://www.roblox.com/asset/?id=180426354",
	jump = "http://www.roblox.com/asset/?id=125750702",
	fall = "http://www.roblox.com/asset/?id=180436148",
	climb = "http://www.roblox.com/asset/?id=180436334",
	sit = "http://www.roblox.com/asset/?id=178130996",
	toolnone = "http://www.roblox.com/asset/?id=182393478",
}
local PADRAO_R15 = {
	idle = "http://www.roblox.com/asset/?id=507766388",
	walk = "http://www.roblox.com/asset/?id=507777826",
	run = "http://www.roblox.com/asset/?id=507767714",
	jump = "http://www.roblox.com/asset/?id=507765000",
	fall = "http://www.roblox.com/asset/?id=507767968",
	climb = "http://www.roblox.com/asset/?id=507765644",
	sit = "http://www.roblox.com/asset/?id=2506281703",
	toolnone = "http://www.roblox.com/asset/?id=507768375",
}

local function pegarIds(modelo, r15)
	local ids = {}
	for nome, id in pairs(r15 and PADRAO_R15 or PADRAO_R6) do
		ids[nome] = id
	end
	local animate = modelo:FindFirstChild("Animate")
	if animate then
		for nome in pairs(ids) do
			local pasta = animate:FindFirstChild(nome)
			local anim = pasta and pasta:FindFirstChildOfClass("Animation")
			if anim and anim.AnimationId ~= "" then
				ids[nome] = anim.AnimationId
			end
		end
	end
	return ids
end

local function reiniciarAnimate(char)
	local animate = char:FindFirstChild("Animate")
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not animate or not hum then
		return
	end
	animate.Disabled = true
	for _, track in ipairs(hum:GetPlayingAnimationTracks()) do
		track:Stop(0)
	end
	task.wait()
	animate.Disabled = false
end

local function copiarAnimacoes(origem, meu)
	local a = origem:FindFirstChild("Animate")
	local b = meu:FindFirstChild("Animate")
	if not a or not b then
		return
	end
	for _, pasta in ipairs(a:GetChildren()) do
		local minhaPasta = b:FindFirstChild(pasta.Name)
		if minhaPasta then
			for _, anim in ipairs(pasta:GetChildren()) do
				local minha = minhaPasta:FindFirstChild(anim.Name)
				if anim:IsA("Animation") and minha and minha:IsA("Animation") then
					if animOriginais[minha] == nil then
						animOriginais[minha] = minha.AnimationId
					end
					minha.AnimationId = anim.AnimationId
				end
			end
		end
	end
	reiniciarAnimate(meu)
end

local function animarSozinho(cHum, ids, char, hum, raiz)
	local animator = cHum:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = cHum
	end

	local tracks = {}
	for nome, id in pairs(ids) do
		local anim = Instance.new("Animation")
		anim.AnimationId = id
		local ok, track = pcall(function()
			return animator:LoadAnimation(anim)
		end)
		if ok and track then
			track.Looped = (nome ~= "jump")
			if nome == "toolnone" then
				track.Priority = Enum.AnimationPriority.Action
			else
				track.Priority = Enum.AnimationPriority.Core
			end
			tracks[nome] = track
		end
	end

	local atual = nil
	table.insert(conexoes, RunService.Heartbeat:Connect(function()
		local estado = hum:GetState()
		local vel = raiz.Velocity
		local rapidez = Vector3.new(vel.X, 0, vel.Z).Magnitude
		local nome = "idle"
		local ritmo = 1

		if estado == Enum.HumanoidStateType.Seated then
			nome = "sit"
		elseif estado == Enum.HumanoidStateType.Jumping then
			nome = "jump"
		elseif estado == Enum.HumanoidStateType.Freefall then
			nome = "fall"
		elseif estado == Enum.HumanoidStateType.Climbing then
			nome = "climb"
			ritmo = vel.Y / 12
		elseif rapidez > 9 then
			nome = "run"
			ritmo = rapidez / 16
		elseif rapidez > 0.5 then
			nome = "walk"
			ritmo = rapidez / 8
		end

		if nome ~= atual then
			if atual and tracks[atual] then
				tracks[atual]:Stop(0.15)
			end
			atual = nome
			if tracks[nome] then
				tracks[nome]:Play(0.15)
			end
		end
		if tracks[nome] then
			tracks[nome]:AdjustSpeed(ritmo)
		end

		local segurando = char:FindFirstChildOfClass("Tool") ~= nil
		local t = tracks.toolnone
		if t then
			if segurando and not t.IsPlaying then
				t:Play(0.1)
			elseif not segurando and t.IsPlaying then
				t:Stop(0.1)
			end
		end
	end))
end

local function voltarNormal()
	for _, c in ipairs(conexoes) do
		c:Disconnect()
	end
	conexoes = {}

	if clone then
		clone:Destroy()
		clone = nil
	end

	for obj, valor in pairs(originais) do
		if obj.Parent then
			obj.Transparency = valor
		end
	end
	originais = {}

	for anim, id in pairs(animOriginais) do
		if anim.Parent then
			anim.AnimationId = id
		end
	end
	animOriginais = {}

	local char = eu.Character
	if char then
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum and nomeOriginal then
			hum.DisplayName = nomeOriginal
		end
		reiniciarAnimate(char)
	end
	nomeOriginal = nil
end

local function playerExato(texto)
	texto = string.lower(texto)
	for _, p in ipairs(Players:GetPlayers()) do
		if string.lower(p.Name) == texto then
			return p
		end
	end
	for _, p in ipairs(Players:GetPlayers()) do
		if string.lower(p.DisplayName) == texto then
			return p
		end
	end
	return nil
end

local function criarModelo(texto, meuRig)
	local p = playerExato(texto)

	if p and p.Character then
		local char = p.Character
		local antes = char.Archivable
		char.Archivable = true
		local copia = char:Clone()
		char.Archivable = antes
		return copia, p.DisplayName
	end

	local ok, modelo = pcall(function()
		local id = Players:GetUserIdFromNameAsync(texto)
		local desc = Players:GetHumanoidDescriptionFromUserId(id)
		return Players:CreateHumanoidModelFromDescription(desc, meuRig)
	end)
	if ok and modelo then
		return modelo, texto
	end
	return nil, nil
end

local function alturaRaiz(hum, raiz)
	if hum.RigType == Enum.HumanoidRigType.R15 then
		return hum.HipHeight + raiz.Size.Y / 2
	end
	return 3
end

local function prenderAcessorios(modelo)
	for _, acc in ipairs(modelo:GetChildren()) do
		if acc:IsA("Accessory") then
			local handle = acc:FindFirstChild("Handle")
			if handle and not handle:FindFirstChildWhichIsA("JointInstance")
				and not handle:FindFirstChildWhichIsA("WeldConstraint") then
				local a1 = handle:FindFirstChildWhichIsA("Attachment")
				if a1 then
					for _, a0 in ipairs(modelo:GetDescendants()) do
						if a0:IsA("Attachment") and a0.Name == a1.Name and a0.Parent ~= handle then
							local w = Instance.new("Weld")
							w.Name = "AccessoryWeld"
							w.Part0 = handle
							w.Part1 = a0.Parent
							w.C0 = a1.CFrame
							w.C1 = a0.CFrame
							w.Parent = handle
							break
						end
					end
				end
			end
		end
	end
end

local function ehJunta(obj)
	return obj:IsA("Motor6D") or obj.ClassName == "AnimationConstraint"
end

local function aplicar(texto)
	local char = eu.Character
	if not char then
		return false, "Sem personagem"
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local raiz = char:FindFirstChild("HumanoidRootPart")
	if not hum or not raiz then
		return false, "Sem personagem"
	end

	voltarNormal()

	local modelo, apelido = criarModelo(texto, hum.RigType)
	if not modelo then
		return false, "Nao achei"
	end
	if eu.Character ~= char then
		modelo:Destroy()
		return false, "Tente de novo"
	end

	local cHum = modelo:FindFirstChildOfClass("Humanoid")
	local cRaiz = modelo:FindFirstChild("HumanoidRootPart")
	if not cHum or not cRaiz then
		modelo:Destroy()
		return false, "Nao carregou"
	end

	local mesmoCorpo = cHum.RigType == hum.RigType
	local ids = pegarIds(modelo, cHum.RigType == Enum.HumanoidRigType.R15)
	if mesmoCorpo then
		copiarAnimacoes(modelo, char)
	end

	for _, d in ipairs(modelo:GetDescendants()) do
		if d:IsA("BaseScript") or d:IsA("Tool") or d:IsA("Animator") or d:IsA("ForceField") then
			d:Destroy()
		end
	end

	cHum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	cHum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	cHum.BreakJointsOnDeath = false
	cHum.RequiresNeck = false
	pcall(function()
		cHum.EvaluateStateMachine = false
	end)

	for _, d in ipairs(modelo:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Anchored = false
			d.CanCollide = false
			d.Massless = true
			pcall(function()
				d.CanQuery = false
			end)
			pcall(function()
				d.CanTouch = false
			end)
		end
	end

	local desvio = CFrame.new(0, alturaRaiz(cHum, cRaiz) - alturaRaiz(hum, raiz), 0)
	modelo.Name = "CloneVisual"
	cRaiz.CFrame = raiz.CFrame * desvio

	local solda = Instance.new("Weld")
	solda.Part0 = raiz
	solda.Part1 = cRaiz
	solda.C0 = desvio
	solda.Parent = cRaiz

	modelo.Parent = workspace
	prenderAcessorios(modelo)
	clone = modelo

	nomeOriginal = hum.DisplayName
	hum.DisplayName = apelido

	local pares = {}
	if mesmoCorpo then
		local minhas = {}
		for _, d in ipairs(char:GetDescendants()) do
			if ehJunta(d) then
				minhas[d.Parent.Name .. "/" .. d.Name] = d
			end
		end
		for _, d in ipairs(modelo:GetDescendants()) do
			if ehJunta(d) then
				local m = minhas[d.Parent.Name .. "/" .. d.Name]
				if m then
					table.insert(pares, { m, d })
				end
			end
		end
	else
		animarSozinho(cHum, ids, char, hum, raiz)
	end

	table.insert(conexoes, RunService.Stepped:Connect(function()
		for _, par in ipairs(pares) do
			par[2].Transform = par[1].Transform
		end
		for _, d in ipairs(char:GetDescendants()) do
			if (d:IsA("BasePart") or d:IsA("Decal")) and not d:FindFirstAncestorOfClass("Tool") then
				if originais[d] == nil then
					originais[d] = d.Transparency
				end
				d.Transparency = 1
			end
		end
		for _, d in ipairs(modelo:GetDescendants()) do
			if d:IsA("BasePart") then
				d.CanCollide = false
			end
		end
	end))

	table.insert(conexoes, RunService.RenderStepped:Connect(function()
		local cabeca = char:FindFirstChild("Head")
		if not cabeca then
			return
		end
		local dist = (workspace.CurrentCamera.CFrame.Position - cabeca.Position).Magnitude
		local valor = 0
		if dist < 1.5 then
			valor = 1
		end
		for _, d in ipairs(modelo:GetDescendants()) do
			if d:IsA("BasePart") then
				d.LocalTransparencyModifier = valor
			end
		end
	end))

	return true, apelido
end

local function novo(classe, props, pai)
	local obj = Instance.new(classe)
	for k, v in pairs(props) do
		obj[k] = v
	end
	obj.Parent = pai
	return obj
end

local function canto(obj, raio)
	novo("UICorner", { CornerRadius = UDim.new(0, raio) }, obj)
end

local tela = novo("ScreenGui", { Name = "MorphAvatar", ResetOnSpawn = false, DisplayOrder = 50,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, playerGui)

local janela = novo("Frame", {
	Size = UDim2.new(0, 284, 0, 150),
	Position = UDim2.new(1, -212, 0, 8),
	BackgroundColor3 = FUNDO,
	BorderSizePixel = 0,
	Active = true,
}, tela)
canto(janela, 10)
novo("UIScale", { Scale = TAMANHO }, janela)

local topo = novo("Frame", {
	Size = UDim2.new(1, 0, 0, 36),
	BackgroundTransparency = 1,
	Active = true,
}, janela)

novo("TextLabel", {
	Size = UDim2.new(0, 170, 1, 0),
	Position = UDim2.new(0, 13, 0, 0),
	BackgroundTransparency = 1,
	Text = "Morph Avatar",
	Font = Enum.Font.GothamBold,
	TextSize = 16,
	TextColor3 = BRANCO,
	TextStrokeTransparency = 0.3,
	TextXAlignment = Enum.TextXAlignment.Left,
}, topo)

local function botaoTopo(texto, x, cor)
	return novo("TextButton", {
		Size = UDim2.new(0, 30, 0, 30),
		Position = UDim2.new(0, x, 0, 3),
		BackgroundTransparency = 1,
		Text = texto,
		Font = Enum.Font.GothamBold,
		TextSize = 18,
		TextColor3 = cor,
	}, topo)
end

local btMin = botaoTopo("-", 210, BRANCO)
local btFechar = botaoTopo("X", 247, Color3.fromRGB(205, 40, 40))

local corpo = novo("Frame", {
	Size = UDim2.new(1, 0, 1, -36),
	Position = UDim2.new(0, 0, 0, 36),
	BackgroundTransparency = 1,
}, janela)

local circulo = novo("Frame", {
	Size = UDim2.new(0, 72, 0, 72),
	Position = UDim2.new(0, 13, 0, 15),
	BackgroundColor3 = Color3.fromRGB(45, 45, 45),
	BorderSizePixel = 0,
}, corpo)
canto(circulo, 36)
novo("UIStroke", { Color = BRANCO, Thickness = 3 }, circulo)

local icone = novo("Frame", {
	Size = UDim2.new(0, 30, 0, 26),
	Position = UDim2.new(0.5, -15, 0.5, -13),
	BackgroundTransparency = 1,
}, circulo)
canto(icone, 4)
novo("UIStroke", { Color = CINZA, Thickness = 2 }, icone)
local sol = novo("Frame", {
	Size = UDim2.new(0, 6, 0, 6),
	Position = UDim2.new(0, 5, 0, 5),
	BackgroundTransparency = 1,
}, icone)
canto(sol, 3)
novo("UIStroke", { Color = CINZA, Thickness = 1.5 }, sol)

local function linha(x1, y1, x2, y2)
	local dx, dy = x2 - x1, y2 - y1
	novo("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, (x1 + x2) / 2, 0, (y1 + y2) / 2),
		Size = UDim2.new(0, math.sqrt(dx * dx + dy * dy), 0, 2),
		Rotation = math.deg(math.atan2(dy, dx)),
		BackgroundColor3 = CINZA,
		BorderSizePixel = 0,
	}, icone)
end

linha(2, 23, 11, 14)
linha(11, 14, 17, 20)
linha(17, 20, 21, 16)
linha(21, 16, 28, 23)

local foto = novo("ImageLabel", {
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundColor3 = Color3.fromRGB(45, 45, 45),
	Visible = false,
	ZIndex = 3,
}, circulo)
canto(foto, 36)

local caixa = novo("TextBox", {
	Size = UDim2.new(0, 172, 0, 39),
	Position = UDim2.new(0, 98, 0, 14),
	BackgroundColor3 = CAMPO,
	BorderSizePixel = 0,
	Text = "",
	PlaceholderText = "Enter Username",
	PlaceholderColor3 = CINZA,
	TextColor3 = BRANCO,
	Font = Enum.Font.Gotham,
	TextSize = 15,
	ClearTextOnFocus = false,
	ClipsDescendants = true,
}, corpo)
canto(caixa, 7)

local aplicarBt = novo("TextButton", {
	Size = UDim2.new(0, 146, 0, 31),
	Position = UDim2.new(0, 111, 0, 66),
	BackgroundColor3 = VERDE,
	BorderSizePixel = 0,
	Text = "Apply",
	Font = Enum.Font.GothamBold,
	TextSize = 15,
	TextColor3 = BRANCO,
}, corpo)
canto(aplicarBt, 6)

local sugestaoBt = novo("TextButton", {
	Size = UDim2.new(0, 172, 0, 13),
	Position = UDim2.new(0, 98, 0, 53),
	BackgroundTransparency = 1,
	Text = "",
	Font = Enum.Font.Gotham,
	TextSize = 13,
	TextStrokeTransparency = 0.3,
	TextColor3 = VERDE,
}, corpo)

local abaBt = novo("TextButton", {
	Size = UDim2.new(0, 90, 0, 24),
	Position = UDim2.new(0, 10, 1, 4),
	BackgroundColor3 = FUNDO,
	BorderSizePixel = 0,
	Text = "Players",
	Font = Enum.Font.GothamBold,
	TextSize = 13,
	TextColor3 = BRANCO,
}, janela)
canto(abaBt, 7)

local lista = novo("ScrollingFrame", {
	Size = UDim2.new(1, 0, 0, 170),
	Position = UDim2.new(0, 0, 1, 32),
	BackgroundColor3 = FUNDO,
	BorderSizePixel = 0,
	ScrollBarThickness = 4,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	Visible = false,
}, janela)
canto(lista, 10)

local function mostrarFoto(userId)
	if userId then
		foto.Image = "rbxthumb://type=AvatarHeadShot&id=" .. userId .. "&w=150&h=150"
		foto.Visible = true
	else
		foto.Visible = false
	end
end

local function usar(nome)
	if ocupado then
		return
	end
	ocupado = true
	aplicarBt.Text = "..."
	local ok, resultado, info = pcall(aplicar, nome)
	if ok and resultado then
		alvoAtual = nome
		aplicarBt.Text = "Apply"
	else
		if not ok then
			warn("Morph Avatar: " .. tostring(resultado))
			pcall(voltarNormal)
			info = "Erro"
		end
		aplicarBt.Text = info or "Erro"
		task.delay(1.5, function()
			aplicarBt.Text = "Apply"
		end)
	end
	ocupado = false
end

local function normal()
	if ocupado then
		return
	end
	alvoAtual = nil
	voltarNormal()
	caixa.Text = ""
	mostrarFoto(nil)
end

local function distancia(a, b)
	local antes = {}
	for j = 0, #b do
		antes[j] = j
	end
	for i = 1, #a do
		local agora = { [0] = i }
		for j = 1, #b do
			local custo = 1
			if string.sub(a, i, i) == string.sub(b, j, j) then
				custo = 0
			end
			agora[j] = math.min(agora[j - 1] + 1, antes[j] + 1, antes[j - 1] + custo)
		end
		antes = agora
	end
	return antes[#b]
end

local function emOrdem(texto, nome)
	local pos = 1
	for i = 1, #texto do
		local achou = string.find(nome, string.sub(texto, i, i), pos, true)
		if not achou then
			return false
		end
		pos = achou + 1
	end
	return true
end

local function pontos(texto, nome)
	nome = string.lower(nome)
	if nome == texto then
		return 1000
	end
	if string.sub(nome, 1, #texto) == texto then
		return 900 - #nome
	end
	if #texto < 2 then
		return 0
	end
	if string.find(nome, texto, 1, true) then
		return 800 - #nome
	end
	if #texto >= 3 and string.sub(nome, 1, 1) == string.sub(texto, 1, 1) and emOrdem(texto, nome) then
		return 700 - #nome
	end
	if #texto >= 4 then
		local d = distancia(texto, string.sub(nome, 1, #texto))
		if d <= math.floor(#texto / 3) then
			return 500 - d * 10
		end
	end
	return 0
end

local amigos = {}
local contas = {}

task.spawn(function()
	local ok, erro = pcall(function()
		local paginas = Players:GetFriendsAsync(eu.UserId)
		while true do
			for _, a in ipairs(paginas:GetCurrentPage()) do
				table.insert(amigos, { Name = a.Username, DisplayName = a.DisplayName, UserId = a.Id })
			end
			if paginas.IsFinished then
				break
			end
			paginas:AdvanceToNextPageAsync()
		end
	end)
	if not ok then
		warn("Morph Avatar (amigos): " .. tostring(erro))
	end
end)

local function melhorDe(lista_, texto)
	local melhor, maior = nil, 0
	for _, p in ipairs(lista_) do
		if p.UserId ~= eu.UserId then
			local n = math.max(pontos(texto, p.Name), pontos(texto, p.DisplayName))
			if n > maior then
				melhor, maior = p, n
			end
		end
	end
	return melhor
end

local function parecido(texto)
	texto = string.lower(texto)
	if texto == "" then
		return nil
	end
	local p = melhorDe(Players:GetPlayers(), texto)
	if p then
		return p, "no servidor"
	end
	p = melhorDe(amigos, texto)
	if p then
		return p, "amigo"
	end
	return nil
end

local versao = 0
local preenchendo = false

local function limpo()
	return (string.gsub(caixa.Text, "%s+", ""))
end

local function completar(p)
	preenchendo = true
	caixa.Text = p.Name
	preenchendo = false
	sugestaoBt.Text = ""
	mostrarFoto(p.UserId)
end

table.insert(conexoesUI, caixa:GetPropertyChangedSignal("Text"):Connect(function()
	if preenchendo then
		return
	end
	versao = versao + 1
	local minha = versao
	local texto = limpo()

	local p, onde = parecido(texto)
	if p then
		sugestaoBt.Text = p.Name .. " - " .. onde
		mostrarFoto(p.UserId)
		return
	end

	sugestaoBt.Text = ""
	mostrarFoto(nil)
	if #texto < 3 then
		return
	end

	local chave = string.lower(texto)
	if contas[chave] then
		sugestaoBt.Text = texto .. " - conta"
		mostrarFoto(contas[chave])
		return
	end

	task.spawn(function()
		local ok, id = pcall(function()
			return Players:GetUserIdFromNameAsync(texto)
		end)
		if ok then
			contas[chave] = id
		end
		if minha ~= versao then
			return
		end
		if ok then
			sugestaoBt.Text = texto .. " - conta"
			mostrarFoto(id)
		else
			sugestaoBt.Text = "nao achei"
			warn("Morph Avatar (busca): " .. tostring(id))
		end
	end)
end))

table.insert(conexoesUI, caixa.FocusLost:Connect(function(enter)
	local p = parecido(limpo())
	if p then
		completar(p)
	end
	if enter and limpo() ~= "" then
		usar(limpo())
	end
end))

table.insert(conexoesUI, sugestaoBt.Activated:Connect(function()
	local p = parecido(limpo())
	if p then
		completar(p)
	end
end))

table.insert(conexoesUI, aplicarBt.Activated:Connect(function()
	local texto = limpo()
	if texto == "" then
		normal()
		return
	end
	local p = parecido(texto)
	if p then
		completar(p)
	end
	usar(limpo())
end))

local function linhaLista(ordem, texto, userId, aoClicar)
	local item = novo("TextButton", {
		Size = UDim2.new(1, -12, 0, 36),
		Position = UDim2.new(0, 6, 0, 6 + ordem * 40),
		BackgroundColor3 = CAMPO,
		BorderSizePixel = 0,
		Text = "",
	}, lista)
	canto(item, 7)
	if userId then
		local img = novo("ImageLabel", {
			Size = UDim2.new(0, 28, 0, 28),
			Position = UDim2.new(0, 4, 0, 4),
			BackgroundColor3 = FUNDO,
			Image = "rbxthumb://type=AvatarHeadShot&id=" .. userId .. "&w=150&h=150",
		}, item)
		canto(img, 14)
	end
	novo("TextLabel", {
		Size = UDim2.new(1, -46, 1, 0),
		Position = UDim2.new(0, 40, 0, 0),
		BackgroundTransparency = 1,
		Text = texto,
		Font = Enum.Font.Gotham,
		TextSize = 13,
		TextColor3 = BRANCO,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, item)
	item.Activated:Connect(aoClicar)
end

local function atualizarLista(saindo)
	for _, filho in ipairs(lista:GetChildren()) do
		if filho:IsA("TextButton") then
			filho:Destroy()
		end
	end
	linhaLista(0, "Voltar ao normal", nil, normal)
	local ordem = 1
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= eu and p ~= saindo then
			linhaLista(ordem, p.DisplayName .. "  @" .. p.Name, p.UserId, function()
				completar(p)
				usar(p.Name)
			end)
			ordem = ordem + 1
		end
	end
	lista.CanvasSize = UDim2.new(0, 0, 0, ordem * 40 + 8)
end

atualizarLista()
table.insert(conexoesUI, Players.PlayerAdded:Connect(function() atualizarLista() end))
table.insert(conexoesUI, Players.PlayerRemoving:Connect(function(p) atualizarLista(p) end))

table.insert(conexoesUI, abaBt.Activated:Connect(function()
	lista.Visible = not lista.Visible
end))

local minimizado = false
table.insert(conexoesUI, btMin.Activated:Connect(function()
	minimizado = not minimizado
	corpo.Visible = not minimizado
	abaBt.Visible = not minimizado
	if minimizado then
		lista.Visible = false
		janela.Size = UDim2.new(0, 284, 0, 36)
		btMin.Text = "+"
	else
		janela.Size = UDim2.new(0, 284, 0, 150)
		btMin.Text = "-"
	end
end))

local arrastando, inicio, posInicial = nil, nil, nil
table.insert(conexoesUI, topo.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch
		or input.UserInputType == Enum.UserInputType.MouseButton1 then
		arrastando = input
		inicio = input.Position
		posInicial = janela.Position
	end
end))
table.insert(conexoesUI, UserInputService.InputChanged:Connect(function(input)
	if not arrastando then
		return
	end
	if input == arrastando or input.UserInputType == Enum.UserInputType.MouseMovement then
		local d = input.Position - inicio
		janela.Position = UDim2.new(posInicial.X.Scale, posInicial.X.Offset + d.X,
			posInicial.Y.Scale, posInicial.Y.Offset + d.Y)
	end
end))
table.insert(conexoesUI, UserInputService.InputEnded:Connect(function(input)
	if input == arrastando or input.UserInputType == Enum.UserInputType.MouseButton1 then
		arrastando = nil
	end
end))

table.insert(conexoesUI, eu.CharacterAdded:Connect(function(char)
	voltarNormal()
	char:WaitForChild("Humanoid")
	char:WaitForChild("HumanoidRootPart")
	task.wait(1.5)
	if alvoAtual and eu.Character == char then
		usar(alvoAtual)
	end
end))

local function fechar()
	alvoAtual = nil
	for _, c in ipairs(conexoesUI) do
		c:Disconnect()
	end
	conexoesUI = {}
	tela:Destroy()
	voltarNormal()
end

btFechar.Activated:Connect(fechar)
_G.LimparClone = fechar
