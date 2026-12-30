-- HUB 7W7 | V2 (by nicole): bloco, coloca, cubo, letra, texturas, corredor, bola, jaula GEF, puxar, combate e anti lag
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")

local player = Players.LocalPlayer
local env = (getgenv and getgenv()) or _G
if env.ConstrutorLimpar then pcall(env.ConstrutorLimpar) end
if _G.HubTestLimpar then pcall(_G.HubTestLimpar) end

local CIMA = Vector3.new(0, 1, 0)
local LARGURA, ESPESSURA = 2, 0.5 -- mesmo tamanho da madeira do jogo
local comprimento, velocidade = 15, 5
local blocoLigado, colocaLigado, paralisado = false, false, false
local semCd = false
local rodada = 0
-- aba Inabitavel: construir no ar. altura = studs acima dos seus pes
local ar = {ligado = false, altura = 10, pilha = 0}
local obra = nil -- construcao em andamento
local cdAuto = function() end -- definida no martelo dourado
local MINIMO = 1.1 -- o jogo recusa madeira com 1 stud ou menos

local bloco, contorno = nil, nil
local centro, lado, frente, refY = nil, nil, nil, 0
local base, alvoA, alvoB = nil, nil, nil
local valido = false
local conexao = nil
local gui, status = nil, nil

local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude

local function aviso(texto)
	if status and status.Text ~= texto then status.Text = texto end
end

local function ferramenta()
	local char = player.Character
	if not char then return nil end
	for _, t in ipairs(char:GetChildren()) do
		if t:IsA("Tool") and t:FindFirstChild("BuildPlank") then return t end
	end
	return nil
end

local function limite()
	local t = ferramenta()
	local m = t and t:FindFirstChild("MaxSize")
	return (m and m.Value or 20) - 1.05
end

local function tamanho()
	return comprimento
end

local function partir(lista, a, b, normal, onda, camada, maximo, emFila)
	local comp = (b - a).Magnitude
	if comp < 0.05 then return end
	if comp < MINIMO then
		local meio, metade = (a + b) / 2, (b - a).Unit * (MINIMO / 2)
		a, b = meio - metade, meio + metade
	end
	local n = math.max(1, math.ceil((b - a).Magnitude / maximo - 0.001))
	for j = 0, n - 1 do
		local o = onda
		if emFila then o = onda + j end
		table.insert(lista, {a = a:Lerp(b, j / n), b = a:Lerp(b, (j + 1) / n),
			n = normal, onda = o, camada = camada})
	end
end

local function pontas(altura)
	local meio = lado * (tamanho() / 2)
	local c = Vector3.new(centro.X, altura or base, centro.Z)
	return c - meio, c + meio
end

-- ========= PUXAR ITENS E COMBATE =========
-- tudo dentro de um bloco: o Roblox aceita no maximo 200 variaveis de uma vez
local extra = {}
do
local ITENS_VERDES = {
	"Food",
	"Medkit",
	"Bat",
	"Crowbar",
	"Bullets",
	"Hammer",
	"GPS",
	"Shells",
	"Shotgun",
	"Lantern",
	"Handgun",
	"Money",
	"Soda"
}

local NOMES_PT = {
	Food = "Comida", Medkit = "Kit médico", Bat = "Taco", Crowbar = "Pé de cabra", Bullets = "Balas",
	Hammer = "Martelo", GPS = "GPS", Shells = "Cartuchos", Shotgun = "Escopeta", Lantern = "Lanterna",
	Handgun = "Pistola", Money = "Dinheiro", Soda = "Refrigerante",
}
local modoTP = true
local distanciaMinima = 20

-- ========= COMBATE (ANIMACAO, AUTO ATTACK E HITBOX) =========
local SPEED_MULTIPLIER = 8
local AUTO_ATTACK_DELAY = 0.05
local HITBOX_SIZE = 60
local UPDATE_INTERVAL = 0.1

local animEnabled = false
local autoEnabled = false
local hitboxEnabled = false
local autoRunning = false

local toolCache = nil
local lastToolCheck = 0
local lastHitboxUpdate = 0
local originalSizes = {}
-- ========= FUNCOES DE COMBATE =========
local function getArmaCombate()
	local character = player.Character
	if not character then return nil end
	local tool = character:FindFirstChildOfClass("Tool")
	if tool and (tool.Name == "Bat" or tool.Name == "Crowbar") then
		return tool
	end
	return nil
end

local function accelerateAnimationTool()
	local character = player.Character
	if not character then return end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then return end
	local animator = humanoid:FindFirstChildOfClass("Animator") or humanoid

	for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
		local animName = track.Name:lower()
		if animName == "rightkick" or string.find(animName, "kick") or string.find(animName, "swing") then
			track:AdjustSpeed(SPEED_MULTIPLIER)
		end
	end
end

local function applyHitbox(tool)
	if not tool then return end
	for _, part in ipairs(tool:GetDescendants()) do
		if part:IsA("BasePart") and not originalSizes[part] then
			originalSizes[part] = part.Size
			local orig = part.Size
			part.Size = Vector3.new(
				orig.X + HITBOX_SIZE,
				orig.Y + HITBOX_SIZE,
				orig.Z + HITBOX_SIZE
			)
			part.CanCollide = false
			part.Transparency = 0.7
			part.Material = Enum.Material.ForceField
			part.Color = Color3.fromRGB(255, 0, 100)
		end
	end
end

local function restoreHitbox(tool)
	if tool then
		for _, part in ipairs(tool:GetDescendants()) do
			if part:IsA("BasePart") and originalSizes[part] then
				part.Size = originalSizes[part]
				part.CanCollide = true
				part.Transparency = 0
				part.Material = Enum.Material.Plastic
			end
		end
	else
		for part, origSize in pairs(originalSizes) do
			if part and part.Parent then
				pcall(function()
					part.Size = origSize
					part.CanCollide = true
					part.Transparency = 0
					part.Material = Enum.Material.Plastic
				end)
			end
		end
	end
	originalSizes = {}
end

local function autoAttackLoop()
	while autoRunning do
		local tool = getArmaCombate()
		if tool then
			if tool:FindFirstChild("Activated") then
				pcall(function() tool.Activated:FireServer() end)
			end
			pcall(function() tool:Activate() end)
		end
		task.wait(AUTO_ATTACK_DELAY)
	end
end

local conexaoCombate = RunService.Heartbeat:Connect(function()
	-- Combate: animacao e hitbox
	if animEnabled or hitboxEnabled then
		local now = os.clock()
		if now - lastToolCheck >= UPDATE_INTERVAL then
			lastToolCheck = now
			toolCache = getArmaCombate()
			if animEnabled and toolCache then
				accelerateAnimationTool()
			end
		end
		if hitboxEnabled and toolCache and now - lastHitboxUpdate >= 0.2 then
			lastHitboxUpdate = now
			applyHitbox(toolCache)
		end
	end
end)

-- ========= PUXAR ITENS (APENAS ITENS DE LONGE) =========
local function obterPosicaoItem(inst)
	if inst:IsA("Model") then
		return inst:GetPivot().Position
	elseif inst:IsA("BasePart") then
		return inst.Position
	end
	return nil
end

local function acionarColetaItem(raiz)
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")

	for _, d in ipairs(raiz:GetDescendants()) do
		if d:IsA("ProximityPrompt") and fireproximityprompt then
			pcall(function()
				local hold = d.HoldDuration
				d.HoldDuration = 0
				fireproximityprompt(d)
				d.HoldDuration = hold
			end)
		elseif d:IsA("ClickDetector") and fireclickdetector then
			pcall(fireclickdetector, d)
		end
	end

	if root and firetouchinterest then
		local alvoPart = raiz:IsA("BasePart") and raiz or raiz:FindFirstChildWhichIsA("BasePart", true)
		if alvoPart then
			pcall(function()
				firetouchinterest(root, alvoPart, 0)
				task.wait(0.05)
				firetouchinterest(root, alvoPart, 1)
			end)
		end
	end
end

local function ehItemRaiz(obj, alvoNome, char)
	if obj:IsDescendantOf(char) or obj:IsDescendantOf(player) then return false end
	if string.lower(obj.Name) ~= alvoNome then return false end
	if not (obj:IsA("BasePart") or obj:IsA("Model")) then return false end

	if obj.Parent and obj.Parent:IsA("Model") and string.lower(obj.Parent.Name) == alvoNome then
		return false
	end
	return true
end

local function buscarItensLonge(nomeItem, posJogador)
	local char = player.Character
	if not char then return {} end

	local alvoNome = string.lower(nomeItem)
	local encontrados = {}
	local vistos = {}

	local function adicionar(obj)
		if vistos[obj] then return end
		if ehItemRaiz(obj, alvoNome, char) then
			local pos = obterPosicaoItem(obj)
			if pos and (pos - posJogador).Magnitude >= distanciaMinima then
				vistos[obj] = true
				table.insert(encontrados, obj)
			end
		end
	end

	local pastasBusca = {"Pickups", "Items", "Drops", "Loot", "WorldItems", "Spawns"}
	for _, nomePasta in ipairs(pastasBusca) do
		local pasta = workspace:FindFirstChild(nomePasta)
		if pasta then
			for _, obj in ipairs(pasta:GetDescendants()) do
				adicionar(obj)
			end
		end
	end

	if #encontrados == 0 then
		for _, obj in ipairs(workspace:GetDescendants()) do
			adicionar(obj)
		end
	end

	return encontrados
end

local function pegarItem(nomeItem)
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then
		aviso("Personagem nao encontrado")
		return
	end

	local encontrados = buscarItensLonge(nomeItem, root.Position)
	if #encontrados == 0 then
		aviso("Não achei " .. NOMES_PT[nomeItem] .. " longe (" .. distanciaMinima .. "+ studs)")
		return
	end

	table.sort(encontrados, function(a, b)
		local pa, pb = obterPosicaoItem(a), obterPosicaoItem(b)
		if not pa then return false end
		if not pb then return true end
		return (pa - root.Position).Magnitude < (pb - root.Position).Magnitude
	end)

	local alvo = encontrados[1]
	local posAlvo = obterPosicaoItem(alvo)
	if not posAlvo then
		aviso("Não achei onde está: " .. NOMES_PT[nomeItem])
		return
	end

	if modoTP then
		local voltar = root.CFrame
		root.CFrame = CFrame.new(posAlvo + Vector3.new(0, 2, 0))
		task.wait(0.15)
		acionarColetaItem(alvo)
		task.wait(0.2)
		if root and root.Parent then
			root.CFrame = voltar
		end
		aviso("Pegou " .. NOMES_PT[nomeItem] .. " (" .. math.floor((posAlvo - voltar.Position).Magnitude) .. " studs)")
	else
		local destino = CFrame.new(root.Position + root.CFrame.LookVector * 3 + Vector3.new(0, 1, 0))
		local ok = false
		if alvo:IsA("Model") then
			ok = pcall(function() alvo:PivotTo(destino) end)
		elseif alvo:IsA("BasePart") then
			ok = pcall(function() alvo.CFrame = destino end)
		end
		if ok then
			acionarColetaItem(alvo)
			aviso("Trouxe: " .. NOMES_PT[nomeItem])
		else
			aviso("Não deu para trazer: " .. NOMES_PT[nomeItem])
		end
	end
end

function extra.montar(abaPuxar, abaCombate, criarOpcao, criarNumero, criarAcao)
-- ---- ABA PUXAR ----
criarOpcao(abaPuxar, "Ir buscar e voltar", "Desligado: traz o item até você.", function(v)
	modoTP = v
end, nil, true)
criarNumero(abaPuxar, "Distância mín.", function() return distanciaMinima end,
	function(v) distanciaMinima = v end, 5, 5, false)

for _, nomeItem in ipairs(ITENS_VERDES) do
	criarAcao(abaPuxar, NOMES_PT[nomeItem], "No jogo: " .. nomeItem, "Pegar", function()
		pegarItem(nomeItem)
	end, Color3.fromRGB(40, 150, 70))
end

-- ---- ABA COMBATE ----
criarOpcao(abaCombate, "Golpe rápido", "Acelera o golpe da sua arma.", function(v)
	animEnabled = v
	aviso(v and "Golpe rápido ligado" or "Golpe rápido desligado")
end)

criarNumero(abaCombate, "Rapidez", function() return SPEED_MULTIPLIER end,
	function(v) SPEED_MULTIPLIER = v end, 1, 1, false)

criarOpcao(abaCombate, "Atacar sozinho", "Bate sem você precisar tocar.", function(v)
	autoEnabled = v
	if v then
		autoRunning = true
		task.spawn(autoAttackLoop)
		aviso("Atacar sozinho ligado")
	else
		autoRunning = false
		aviso("Atacar sozinho desligado")
	end
end)

criarNumero(abaCombate, "Espera (x0,1s)", function() return math.max(1, math.floor(AUTO_ATTACK_DELAY * 10 + 0.5)) end,
	function(v) AUTO_ATTACK_DELAY = math.max(0.05, v / 10) end, 1, 1, false)

criarOpcao(abaCombate, "Alcance gigante", "Acerta de longe (60 studs).", function(v)
	hitboxEnabled = v
	if v then
		local t = getArmaCombate()
		if t then
			toolCache = t
			applyHitbox(t)
		end
		aviso("Alcance gigante ligado")
	else
		restoreHitbox(getArmaCombate())
		aviso("Alcance gigante desligado")
	end
end)
end

function extra.desligar()
	conexaoCombate:Disconnect()
	autoRunning, autoEnabled, animEnabled, hitboxEnabled = false, false, false, false
	restoreHitbox(getArmaCombate())
end
end

-- ========= ANTI LAG =========
do
	local Lighting = game:GetService("Lighting")
	local DIST_MIN, DIST_MAX = 50, 5000
	local distancia = 400
	local ativo, lendo = false, false

	local lista, indice = {}, {}  -- partes do mapa
	local escondidas = {}         -- parte -> CastShadow original
	local emissores = {}          -- particulas, rastros etc.
	local desligados = {}         -- efeito -> Enabled original
	local sombrasOriginais = true
	local conexoes = {}
	local cursor = 0

	local function ehEfeito(obj)
		return obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam")
			or obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Sparkles")
	end

	local function desligarEfeito(obj)
		if desligados[obj] == nil then
			desligados[obj] = obj.Enabled
			obj.Enabled = false
		end
	end

	local function mostrar(parte)
		local sombra = escondidas[parte]
		if sombra ~= nil then
			parte.LocalTransparencyModifier = 0
			parte.CastShadow = sombra
			escondidas[parte] = nil
		end
	end

	local function atualizarParte(parte, origem, personagem)
		local longe = false
		if ativo and not (personagem and parte:IsDescendantOf(personagem)) then
			-- desconta o tamanho: chao grande nao some debaixo do jogador
			local d = (parte.Position - origem).Magnitude - parte.Size.Magnitude / 2
			longe = d > distancia
		end
		if longe then
			if escondidas[parte] == nil then
				escondidas[parte] = parte.CastShadow
				parte.CastShadow = false
			end
			if parte.LocalTransparencyModifier ~= 1 then
				parte.LocalTransparencyModifier = 1
			end
		else
			mostrar(parte)
		end
	end

	local function adicionar(obj)
		if obj:IsA("BasePart") then
			if not obj:IsA("Terrain") and not indice[obj] then
				table.insert(lista, obj)
				indice[obj] = #lista
			end
		elseif ehEfeito(obj) then
			emissores[obj] = true
			if ativo then desligarEfeito(obj) end
		end
	end

	local function remover(obj)
		emissores[obj] = nil
		if desligados[obj] ~= nil then
			obj.Enabled = desligados[obj]
			desligados[obj] = nil
		end
		local i = indice[obj]
		if i then
			mostrar(obj)
			local ultimo = lista[#lista]
			lista[i] = ultimo
			indice[ultimo] = i
			lista[#lista] = nil
			indice[obj] = nil
		end
	end

	-- so comeca a ler o mapa na primeira vez que ligar (nao pesa antes disso)
	local function comecar()
		if lendo then return end
		lendo = true
		table.insert(conexoes, workspace.DescendantAdded:Connect(adicionar))
		table.insert(conexoes, workspace.DescendantRemoving:Connect(remover))

		task.spawn(function()
			local todos = workspace:GetDescendants()
			for i = 1, #todos do
				if not lendo then return end
				if todos[i]:IsDescendantOf(workspace) then adicionar(todos[i]) end
				if i % 500 == 0 then task.wait() end
			end
		end)

		-- um pouco por frame (no maximo 1,5 ms)
		table.insert(conexoes, RunService.Heartbeat:Connect(function()
			if #lista == 0 or (not ativo and next(escondidas) == nil) then return end
			local camera = workspace.CurrentCamera
			if not camera then return end
			local origem = camera.CFrame.Position
			local personagem = player.Character
			local inicio = os.clock()
			for _ = 1, math.min(#lista, 500) do
				cursor = cursor + 1
				if cursor > #lista then cursor = 1 end
				atualizarParte(lista[cursor], origem, personagem)
				if os.clock() - inicio > 0.0015 then break end
			end
		end))
	end

	local function ligar(v)
		if v == ativo then return end
		ativo = v
		if v then
			comecar()
			sombrasOriginais = Lighting.GlobalShadows
			Lighting.GlobalShadows = false
			for _, obj in ipairs(Lighting:GetDescendants()) do
				if obj:IsA("PostEffect") then desligarEfeito(obj) end
			end
			for obj in pairs(emissores) do desligarEfeito(obj) end
		else
			Lighting.GlobalShadows = sombrasOriginais
			for obj, estado in pairs(desligados) do obj.Enabled = estado end
			desligados = {}
		end
	end

	function extra.montarAntiLag(aba, criarOpcao, criarNumero)
		criarOpcao(aba, "Ligar anti lag", "Esconde o que está longe.", ligar)
		criarNumero(aba, "Ver até (studs)", function() return distancia end,
			function(v) distancia = math.max(DIST_MIN, math.min(DIST_MAX, v)) end, 50, DIST_MIN, false)
	end

	function extra.desligarAntiLag()
		ligar(false)
		lendo = false
		for _, c in ipairs(conexoes) do c:Disconnect() end
		conexoes = {}
		for parte in pairs(escondidas) do mostrar(parte) end
	end
end

-- ========= TERRENO =========
local function raio(pos, topo, ignorar, filtro)
	filtro = filtro or params
	for _ = 1, 6 do
		local hit = workspace:Raycast(Vector3.new(pos.X, topo, pos.Z), Vector3.new(0, -200, 0), filtro)
		if not hit then return nil end
		local p = hit.Instance
		local planks = workspace:FindFirstChild("Planks")
		if p:IsA("Terrain") or (planks and p:IsDescendantOf(planks))
			or (p.CanCollide and p.Transparency < 0.95) then
			return hit.Position.Y, p
		end
		table.insert(ignorar, p)
		filtro.FilterDescendantsInstances = ignorar
	end
	return nil
end

-- madeira ja colocada (da lista) mais perto do ponto
function ar.perto(lista, pt)
	local melhor, menor = nil, math.huge
	for _, o in ipairs(lista) do
		if o.feita and o.peca and o.peca.Parent then
			local ab = o.b - o.a
			local t = math.max(0, math.min(1, (pt - o.a):Dot(ab) / math.max(ab:Dot(ab), 0.01)))
			local d = (o.a + ab * t - pt).Magnitude
			if d < menor then melhor, menor = o.peca, d end
		end
	end
	return melhor
end

function ar.chao(pos)
	local ignorar = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Character then table.insert(ignorar, p.Character) end
	end
	for _, nome in ipairs({"GEFs", "Pickups", "Planks"}) do
		local pasta = workspace:FindFirstChild(nome)
		if pasta then table.insert(ignorar, pasta) end
	end
	params.FilterDescendantsInstances = ignorar
	for _ = 1, 6 do
		local _, peca = raio(pos, pos.Y, ignorar)
		if not peca then break end
		if peca.Anchored ~= false then return peca end
		table.insert(ignorar, peca) -- peca solta cairia junto
		params.FilterDescendantsInstances = ignorar
	end
	return workspace:FindFirstChild("Baseplate") or workspace:FindFirstChildOfClass("Terrain")
end

local function lerTerreno()
	if ar.ligado then -- no ar: a altura vem de voce, nao do terreno
		base = refY - 3 + ar.altura + ar.pilha
		alvoA = ar.chao(Vector3.new(centro.X, refY, centro.Z))
		alvoB = alvoA
		return
	end
	local ignorar = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Character then table.insert(ignorar, p.Character) end
	end
	for _, nome in ipairs({"GEFs", "Pickups"}) do
		local pasta = workspace:FindFirstChild(nome)
		if pasta then table.insert(ignorar, pasta) end
	end
	params.FilterDescendantsInstances = ignorar

	local tam = tamanho()
	local topo = refY + 6
	if (paralisado or colocaLigado) and base then topo = math.max(topo, base + 4) end

	local passos = math.max(2, math.min(math.ceil(tam / 2.5), 24))
	local maior, pecaMaior = nil, nil
	for i = 0, passos do
		local ao = -tam / 2 + tam * i / passos
		for j = -1, 1 do
			local y, p = raio(centro + lado * ao + frente * (j * 0.9), topo, ignorar)
			if y and (not maior or y > maior) then maior, pecaMaior = y, p end
		end
	end
	if not maior then return end
	base = maior

	local _, pa = raio(centro - lado * (tam / 2 - 0.1), topo, ignorar)
	local _, pb = raio(centro + lado * (tam / 2 - 0.1), topo, ignorar)
	alvoA, alvoB = pa or pecaMaior, pb or pecaMaior
end

local function checar()
	if not alvoA or not alvoB or (base < 0 and not ar.ligado) then return false end
	if CollectionService:HasTag(alvoA, "NoPlanks") or CollectionService:HasTag(alvoB, "NoPlanks") then
		return false
	end
	local planks = workspace:FindFirstChild("Planks")
	local lista = {}
	if planks then table.insert(lista, planks) end
	local predios = workspace:FindFirstChild("Buildings")
	if predios then table.insert(lista, predios) end
	local filtro = OverlapParams.new()
	filtro.FilterType = Enum.RaycastFilterType.Include
	filtro.FilterDescendantsInstances = lista
	local porta, madeira = false, false
	local caixa = Vector3.new(LARGURA, ESPESSURA, math.max(tamanho() - 1, 1))
	for _, p in ipairs(workspace:GetPartBoundsInBox(bloco.CFrame, caixa, filtro)) do
		if p.Name == "Door" or p.Name == "WindowFrame" or p.Parent.Name == "DoorFrame" then
			porta = true
		elseif p.Parent == planks then
			madeira = true
		end
	end
	return not (porta and madeira)
end

-- ========= BLOCO =========
local function criarBloco()
	if bloco then bloco:Destroy() end
	bloco = Instance.new("Part")
	bloco.Name = "BlocoGuia"
	bloco.Anchored = true
	bloco.CanCollide = false
	bloco.CanTouch = false
	bloco.CanQuery = false
	bloco.CastShadow = false
	bloco.Transparency = 0.5
	bloco.Parent = workspace

	contorno = Instance.new("BoxHandleAdornment")
	contorno.Adornee = bloco
	contorno.AlwaysOnTop = true
	contorno.ZIndex = 5
	contorno.Transparency = 0.7
	contorno.Parent = bloco
end

local function seguirOlhar()
	local camera = workspace.CurrentCamera
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local look = camera.CFrame.LookVector
	local plano = Vector3.new(look.X, 0, look.Z)
	if plano.Magnitude < 0.01 then return end
	frente = plano.Unit
	local dist = 20
	if look.Y < -0.05 then
		local t = (root.Position.Y - 3 - camera.CFrame.Position.Y) / look.Y
		dist = (camera.CFrame.Position + look * t - root.Position):Dot(frente)
	end
	centro = root.Position + frente * math.clamp(dist, 6, 40)
	lado = frente:Cross(CIMA).Unit
	refY = root.Position.Y
end

local function desenhar()
	if not base then return end
	local a, b = pontas()
	local meio = (a + b) / 2 + CIMA * (ESPESSURA / 2)
	local tam = Vector3.new(LARGURA, ESPESSURA, tamanho())
	bloco.Size = tam
	contorno.Size = tam
	bloco.CFrame = CFrame.lookAt(meio, meio + (b - a))
	local cor = paralisado and Color3.fromRGB(60, 170, 255) or Color3.fromRGB(60, 230, 90)
	if not valido then cor = Color3.fromRGB(255, 60, 60) end
	bloco.Color = cor
	contorno.Color3 = cor
end

local function atualizarTudo()
	lerTerreno()
	if base then
		valido = checar()
		desenhar()
	end
end

local tempo, parado, ultimaLeitura = 0, 0, ""
conexao = RunService.Heartbeat:Connect(function(dt)
	if not blocoLigado then return end
	if not bloco or bloco.Parent ~= workspace then criarBloco() ultimaLeitura = "" end
	local travado = paralisado or (colocaLigado and (semCd or ar.ligado))
	if not travado or not centro then seguirOlhar() end
	if not centro then return end
	tempo, parado = tempo + dt, parado + dt
	if tempo >= 0.1 then
		tempo = 0
		local leitura = math.floor(centro.X * 2) .. " " .. math.floor(centro.Z * 2) .. " "
			.. math.floor(lado.X * 50) .. " " .. math.floor(lado.Z * 50) .. " " .. comprimento
			.. " " .. math.floor(refY) .. " " .. tostring(paralisado)
			.. " " .. tostring(ar.ligado) .. " " .. ar.altura .. " " .. ar.pilha
		-- parado: rele o terreno so 2 vezes por segundo
		if leitura ~= ultimaLeitura or parado >= 0.5 then
			ultimaLeitura, parado = leitura, 0
			atualizarTudo()
		end
	elseif not travado then
		desenhar()
	end
end)

-- ========= COLOCA =========
local function ignorados()
	local lista = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Character then table.insert(lista, p.Character) end
	end
	for _, nome in ipairs({"GEFs", "Pickups"}) do
		local pasta = workspace:FindFirstChild(nome)
		if pasta then table.insert(lista, pasta) end
	end
	return lista
end

local paramsApoio = RaycastParams.new()
paramsApoio.FilterType = Enum.RaycastFilterType.Exclude

-- pronto = a lista ja foi colocada no filtro (uma vez por quadro)
local function pecaEmbaixo(pos, lista, pronto)
	lista = lista or ignorados()
	if not pronto then paramsApoio.FilterDescendantsInstances = lista end
	return raio(pos, pos.Y, lista, paramsApoio)
end

local function apoio(ponta, outra, normal, reserva, ignorar)
	local dir = (outra - ponta).Unit
	local planks = workspace:FindFirstChild("Planks")
	if normal.Y ~= 0 and planks then
		local y, peca = pecaEmbaixo(ponta - dir * 0.25 + Vector3.new(0, 2, 0), ignorar, true)
		if peca and y >= ponta.Y - 0.1 and peca:IsDescendantOf(planks) then return peca end
	end
	local q = ponta + dir * 0.25 + Vector3.new(0, 0.3, 0)
	if normal.Y == 0 then q = q + normal * 0.25 end
	local _, peca = pecaEmbaixo(q, ignorar, true)
	return peca or reserva
end

local function enviarLote(lote, reserva, continuar, aoColocar, desistir)
	local planks = workspace:FindFirstChild("Planks")
	if not planks then return 0 end
	local total, prontas, ultimaVez = #lote, 0, os.clock()
	local maiorOrdem, ping = 0, 0.4

	local mapa = {}
	local function chave(x, y, z)
		return x .. "," .. y .. "," .. z
	end
	local function casa(v)
		return math.floor(v) + 0
	end
	for _, m in ipairs(lote) do
		m.centro, m.feita, m.ordem = (m.a + m.b) / 2 + m.n * (ESPESSURA / 2), false, 0
		local k = chave(casa(m.centro.X), casa(m.centro.Y), casa(m.centro.Z))
		mapa[k] = mapa[k] or {}
		table.insert(mapa[k], m)
	end

	local escuta = planks.ChildAdded:Connect(function(p)
		task.defer(function()
			if not p:IsA("BasePart") then return end
			local pos = p.Position
			local melhor, perto = nil, 0.4
			for x = casa(pos.X - 0.4), casa(pos.X + 0.4) do
				for y = casa(pos.Y - 0.4), casa(pos.Y + 0.4) do
					for z = casa(pos.Z - 0.4), casa(pos.Z + 0.4) do
						for _, m in ipairs(mapa[chave(x, y, z)] or {}) do
							local d = (pos - m.centro).Magnitude
							if not m.feita and d < perto then melhor, perto = m, d end
						end
					end
				end
			end
			if melhor then
				melhor.feita, melhor.peca = true, p
				prontas = prontas + 1
				ultimaVez = os.clock()
				if melhor.ordem > 0 then
					maiorOrdem = math.max(maiorOrdem, melhor.ordem)
					ping = ping * 0.9 + (ultimaVez - melhor.em) * 0.1
				end
				if aoColocar then aoColocar() end
			end
		end)
	end)

	local ok, erro = pcall(function()
		local taxa, credito, dt = 500, 20, 1 / 60
		local proxima, ordem = 1, 0
		local esperando, cabeca = {}, 1
		local reenviar, vez = {}, 1
		local depois = {} -- recusadas muitas vezes: tenta de novo no fim
		local camadaAtual = nil
		local marco, mandadas, recusadas, reforco = os.clock(), 0, 0, os.clock()

		local function recusada(m)
			m.vezes = (m.vezes or 0) + 1
			if m.vezes % 6 == 0 then
				table.insert(depois, m)
			else
				table.insert(reenviar, m)
			end
		end

		local function mandar(m, t, ignorar)
			ordem = ordem + 1
			m.ordem, m.em = ordem, os.clock()
			local pa, pb
			if m.fixo or ((m.vezes or 0) % 3 == 2 and reserva) then
				pa, pb = reserva, reserva
			elseif m.vizinhos then
				pa = ar.perto(m.vizinhos, m.a) or reserva
				pb = ar.perto(m.vizinhos, m.b) or reserva
			else
				pa = apoio(m.a, m.b, m.n, reserva, ignorar)
				pb = apoio(m.b, m.a, m.n, reserva, ignorar)
			end
			t.BuildPlank:FireServer(m.a, m.b, pa, pb, m.n)
			table.insert(esperando, {m = m, ordem = ordem})
			mandadas = mandadas + 1
		end

		while prontas < total and continuar() do
			local agora = os.clock()
			local t = ferramenta()
			if not t or agora - ultimaVez > (desistir or 30) then
				break
			end
			while esperando[cabeca] do
				local item = esperando[cabeca]
				if item.m.feita or item.m.ordem ~= item.ordem then
					cabeca = cabeca + 1
				elseif maiorOrdem > item.ordem + 15 then
					recusada(item.m)
					recusadas = recusadas + 1
					cabeca = cabeca + 1
				else
					break
				end
			end

			local espera = prontas > 0 and math.max(0.7, ping * 2.5) or 2
			if agora - ultimaVez > espera and agora - reforco > espera then
				for i = cabeca, #esperando do
					local item = esperando[i]
					if not item.m.feita and item.m.ordem == item.ordem then
						recusada(item.m)
					end
				end
				cabeca, reforco = #esperando + 1, agora
			end

			-- so sobraram as recusadas: nova rodada
			if proxima > total and not reenviar[vez] and cabeca > #esperando and #depois > 0 then
				reenviar, vez, depois = depois, 1, {}
				task.wait(0.3)
			end

			if agora - marco > 0.5 then
				if recusadas > mandadas * 0.3 then
					taxa = math.max(60, taxa * 0.6)
				else
					taxa = math.min(1000, taxa * 1.2)
				end
				marco, mandadas, recusadas = agora, 0, 0
			end

			if t then
				credito = math.min(credito + dt * taxa, 20)
				local ignorar, comeco = ignorados(), os.clock()
				paramsApoio.FilterDescendantsInstances = ignorar
				while credito >= 1 and #esperando - cabeca < 500 and os.clock() - comeco < 0.005 do
					local m
					if reenviar[vez] then
						m, vez = reenviar[vez], vez + 1
					elseif proxima <= total then
						m = lote[proxima]
						if m.porCamada and not m.fixo and m.onda ~= camadaAtual then
							if cabeca <= #esperando then break end -- camada de baixo a caminho
							camadaAtual = m.onda
						end
						proxima = proxima + 1
					else
						break
					end
					if not m.feita then
						mandar(m, t, ignorar)
						credito = credito - 1
					end
				end
			end
			dt = RunService.Heartbeat:Wait()
		end
	end)
	escuta:Disconnect()
	if not ok then warn("[Construtor] " .. tostring(erro)) end
	return prontas
end

local function colocar(minha)
	if not ferramenta() or not workspace:FindFirstChild("Planks") then return false end
	atualizarTudo()
	if not base or not valido then return false end

	local a, b = pontas()
	local lista = {}
	partir(lista, a, b, CIMA, 0, 0, limite())
	for _, m in ipairs(lista) do m.fixo = ar.ligado end
	local n = enviarLote(lista, alvoA or alvoB, function()
		return colocaLigado and minha == rodada and not semCd and ferramenta() ~= nil
	end, nil, 3)
	if ar.ligado and n == #lista then ar.pilha = ar.pilha + ESPESSURA end
	return n == #lista
end

local function colocarRapido(minha)
	local planks = workspace:FindFirstChild("Planks")
	if not planks or not centro then task.wait(0.3) return end
	local pendentes, feitas, credito = 0, 0, 1
	local proxima, relogio = nil, os.clock()
	local ultimas, meios, pedacos = {}, {}, 1

	local escuta = planks.ChildAdded:Connect(function(p)
		task.defer(function()
			if not p:IsA("BasePart") then return end
			for i, meio in ipairs(meios) do
				if Vector2.new(p.Position.X - meio.X, p.Position.Z - meio.Z).Magnitude < 1 then
					ultimas[i] = p
					pendentes = math.max(pendentes - 1, 0)
					feitas = feitas + 1
					relogio = os.clock()
					if feitas % 5 == 0 or feitas < 5 then aviso("Madeiras: " .. feitas) end
					break
				end
			end
		end)
	end)

	local function ativo()
		return colocaLigado and minha == rodada and semCd and blocoLigado and ferramenta() ~= nil
	end

	local ok, erro = pcall(function()
		while ativo() do
			local dt = RunService.Heartbeat:Wait()
			credito = math.min(credito + dt * velocidade * 3, math.max(3, velocidade / 10))
			if pendentes > 0 and os.clock() - relogio > 1.2 then
				pendentes, proxima, ultimas = 0, nil, {}
				aviso("Sincronizando...")
			end
			while credito >= 1 and pendentes < 8 * pedacos and ativo() do
				if not proxima then
					atualizarTudo()
					proxima = base
				end
				if not proxima or not valido then
					proxima = nil
					task.wait(0.2)
					break
				end
				local a, b = pontas(proxima)
				local lista = {}
				partir(lista, a, b, CIMA, 0, 0, limite())
				pedacos = #lista
				if pendentes == 0 then relogio = os.clock() end
				for i, m in ipairs(lista) do
					meios[i] = (m.a + m.b) / 2
					local peca = not ar.ligado and ultimas[i] and ultimas[i].Parent and ultimas[i]
					ferramenta().BuildPlank:FireServer(m.a, m.b, peca or alvoA, peca or alvoB, CIMA)
					pendentes = pendentes + 1
				end
				for i = #meios, #lista + 1, -1 do meios[i], ultimas[i] = nil, nil end
				proxima = proxima + ESPESSURA
				if ar.ligado then ar.pilha = ar.pilha + ESPESSURA end
				credito = credito - 1
			end
		end
	end)
	escuta:Disconnect()
	if not ok then warn("[Construtor] " .. tostring(erro)) task.wait(0.5) end
end

local function ligarColoca(ligar)
	if ligar and obra then aviso("Espere a construção terminar") return end
	colocaLigado = ligar
	rodada = rodada + 1
	local minha = rodada
	if not ligar then cdAuto(false) aviso("Parado") return end
	cdAuto(true)
	ar.pilha = 0
	task.spawn(function()
		local feitas = 0
		while colocaLigado and minha == rodada do
			if not blocoLigado then
				aviso("Ligue a guia primeiro")
				task.wait(0.2)
			elseif not ferramenta() then
				aviso("Segure o martelo")
				task.wait(0.2)
			elseif semCd then
				colocarRapido(minha)
				task.wait()
			else
				local comeco = os.clock()
				local ok, feita = pcall(colocar, minha)
				if minha ~= rodada then break end
				if ok and feita then
					feitas = feitas + 1
					aviso("Madeiras: " .. feitas)
					local resto = 1 / velocidade - (os.clock() - comeco)
					if resto > 0 then task.wait(resto) end
				else
					aviso("Não aceitou, tentando...")
					task.wait(0.4)
				end
			end
		end
	end)
end

local function ligarBloco(ligar)
	blocoLigado = ligar
	if ligar then
		criarBloco()
	else
		if bloco then bloco:Destroy() bloco = nil end
		centro, base = nil, nil
	end
end

-- ========= CONSTRUCOES (casa, plataforma, escada, corredor, bola) =========
local projetos = {
	casa = {nome = "Casa", chao = true, largura = 10, altura = 10, grossura = 4, frente = false, frenteDist = 12},
	plataforma = {nome = "Plataforma", largura = 12, camadas = 5, frente = false, frenteDist = 12},
	escada = {nome = "Escada", largura = 8, altura = 10, comprimento = 20, camadas = 1, frente = false, frenteDist = 12},
	corredor = {nome = "Corredor", largura = 8, altura = 10, comprimento = 24, grossura = 2, chao = 1, teto = true, frente = false, frenteDist = 12},
	bola = {nome = "Esfera", entrada = true, lisa = true, raio = 8, grossura = 1, frente = false, frenteDist = 12, entradaLargura = 4, entradaAltura = 6},
}
for _, p in pairs(projetos) do p.previa, p.partes, p.pasta = false, {}, nil end
projetos.casa.viraPorta, projetos.bola.viraPorta = true, true

-- Configurações da janela (dentro da casa)
projetos.casa.janela = true
projetos.casa.janelaLargura = 4
projetos.casa.janelaAltura = 4
projetos.casa.janelaAlturaPe = 3

local function pedacos(comp)
	return math.max(1, math.ceil(comp / limite() - 0.001))
end

-- Onde construir: em cima de você (padrão) OU na sua frente (com distância ajustável)
local function lugar(p)
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return nil end
	local look = workspace.CurrentCamera.CFrame.LookVector
	local plano = Vector3.new(look.X, 0, look.Z)
	if plano.Magnitude < 0.01 then return nil end
	local dir = plano.Unit
	local onde = root.Position

	if p and p.frente then
		-- nunca nasce em cima de voce
		local metade = 0
		if p == projetos.casa or p == projetos.plataforma then metade = p.largura / 2 end
		if p == projetos.corredor then metade = p.comprimento / 2 end
		if p == projetos.bola then metade = p.raio end
		if p == projetos.gef then metade = p.largura / 2 end
		if p == projetos.letra then metade = p.fundura end
		if p == projetos.predio then
			local h, d = p.medidas()
			metade = math.max(h, d)
		end
		local dist = math.max(p.frenteDist or 12, metade > 0 and metade + 2 or 0)
		onde = root.Position + dir * dist
	end

	local piso, chaoPeca
	if ar.ligado then
		piso = root.Position.Y - 3 + ar.altura
		chaoPeca = ar.chao(root.Position)
	else
		piso, chaoPeca = pecaEmbaixo(onde)
		if not piso then piso, chaoPeca = pecaEmbaixo(root.Position) end
		if not piso then return nil end
	end
	-- porta virada para voce
	if p and p.frente and p.viraPorta then dir = -dir end
	return onde, dir, piso, chaoPeca
end

local function ponto(meio, f, x, y, z)
	local r = f:Cross(CIMA).Unit
	return Vector3.new(meio.X + r.X * x + f.X * z, y, meio.Z + r.Z * x + f.Z * z)
end

local function somar(lista, a, b, normal, onda, emFila)
	partir(lista, a, b, normal, onda, 0, limite(), emFila)
end

-- ----- casa (com suporte a janelas perfeitas) -----
local function grossuraReal(p)
	return math.min(p.grossura, p.largura - 2)
end

-- quais fileiras ficam abertas e a meia largura da janela
local function vaoJanela(p, piso)
	local JW = math.min(p.janelaLargura or 4, p.largura - 4)
	local JH = math.min(p.janelaAltura or 4, p.altura - 4)
	if not p.janela or JW < 1 or JH < 1 then return nil end
	local y0 = piso + (p.janelaAlturaPe or 3)
	local primeira, ultima
	for i = 0, p.altura / 2 - 1 do
		local y = piso + 0.5 + 2 * i
		if y >= y0 and y <= y0 + JH then
			primeira = primeira or i
			ultima = i
		end
	end
	if not primeira then return nil end
	return primeira, ultima, JW / 2
end

function projetos.casa.plano(meio, f, piso)
	local p = projetos.casa
	local r = f:Cross(CIMA).Unit
	local G, h, linhas = grossuraReal(p), p.largura / 2, p.altura / 2
	local e = h - G * ESPESSURA
	local lista = {}
	local function parede(x1, z1, x2, z2, y, normal, onda)
		somar(lista, ponto(meio, f, x1, y, z1), ponto(meio, f, x2, y, z2), normal, onda)
	end

	if p.chao then
		for k = 0, h - 1 do
			local x = -h + 1 + 2 * k
			somar(lista, ponto(meio, f, x, piso, -h), ponto(meio, f, x, piso, h), CIMA, -1000, true)
		end
	end

	local primeira, ultima, meia = vaoJanela(p, piso)
	-- nas laterais a janela precisa caber entre as paredes da frente e do fundo
	local meiaLado = primeira and math.min(meia, e - MINIMO) or 0
	local barra = nil -- fileira do meio (cruz), so em janela com 3 ou mais
	if primeira and ultima - primeira >= 2 then barra = math.floor((primeira + ultima) / 2) end

	for i = 0, linhas - 1 do
		local y = piso + 0.5 + 2 * i
		local aberta = primeira and i >= primeira and i <= ultima and i ~= barra

		for c = 0, G - 1 do
			local z = e + c * ESPESSURA

			if i < 3 then
				parede(-h, z, -2, z, y, f, i)
				parede(2, z, h, z, y, f, i)
			else
				parede(-h, z, h, z, y, f, i)
			end

			if aberta then
				parede(-h, -z, -meia, -z, y, -f, i)
				parede(meia, -z, h, -z, y, -f, i)
				if meia >= 2 then parede(-0.55, -z, 0.55, -z, y, -f, i) end
			else
				parede(-h, -z, h, -z, y, -f, i)
			end

			for _, s in ipairs({-1, 1}) do
				local x, normal = z * s, r * s
				if aberta and meiaLado >= 0.5 then
					parede(x, -e, x, -meiaLado, y, normal, i)
					parede(x, meiaLado, x, e, y, normal, i)
					if meiaLado >= 2 then parede(x, -0.55, x, 0.55, y, normal, i) end
				else
					parede(x, -e, x, e, y, normal, i)
				end
			end
		end
	end

	for c = 0, G - 1 do
		local y = piso + p.altura + (c - 1) * ESPESSURA
		for k = 0, h - 1 do
			local x = -h + 1 + 2 * k
			somar(lista, ponto(meio, f, x, y, -h), ponto(meio, f, x, y, h), CIMA, linhas + c, true)
		end
	end
	return lista
end

function projetos.casa.total()
	local p = projetos.casa
	local G, h, linhas = grossuraReal(p), p.largura / 2, p.altura / 2
	local inteira, porta = pedacos(p.largura), pedacos(h - 2)
	local lado = pedacos(p.largura - 2 * G * ESPESSURA)
	local paredes = 3 * 2 * porta + (linhas - 3) * inteira + linhas * inteira + linhas * 2 * lado
	return G * paredes + G * h * inteira + (p.chao and h * inteira or 0)
end

local function caixa(lista, meio, f, x1, x2, y1, y2, z1, z2)
	table.insert(lista, {
		centro = ponto(meio, f, (x1 + x2) / 2, (y1 + y2) / 2, (z1 + z2) / 2),
		tamanho = Vector3.new(x2 - x1, y2 - y1, z2 - z1),
		direcao = f,
	})
end

function projetos.casa.caixas(meio, f, piso)
	local p = projetos.casa
	local T, h = grossuraReal(p) * ESPESSURA, p.largura / 2
	local e = h - T
	local base, topo, porta = piso - 0.5, piso + p.altura - 0.5, piso + 5.5
	local lista = {}
	caixa(lista, meio, f, -h, -2, base, porta, e, h)
	caixa(lista, meio, f, 2, h, base, porta, e, h)
	if topo > porta then caixa(lista, meio, f, -h, h, porta, topo, e, h) end
	caixa(lista, meio, f, -h, h, base, topo, -h, -e)
	caixa(lista, meio, f, -h, -e, base, topo, -e, e)
	caixa(lista, meio, f, e, h, base, topo, -e, e)
	caixa(lista, meio, f, -h, h, topo, topo + T, -h, h)
	if p.chao then caixa(lista, meio, f, -h, h, piso, piso + ESPESSURA, -h, h) end

	local primeira, ultima, meia = vaoJanela(p, piso)
	if primeira then
		local y0, y1 = piso - 0.5 + 2 * primeira, piso + 1.5 + 2 * ultima
		caixa(lista, meio, f, -meia, meia, y0, y1, -h, -e)
		local lado = math.min(meia, e - MINIMO)
		if lado >= 0.5 then
			caixa(lista, meio, f, -h, -e, y0, y1, -lado, lado)
			caixa(lista, meio, f, e, h, y0, y1, -lado, lado)
		end
	end
	return lista
end

-- ----- plataforma -----
local function avanco()
	return 0 -- a distancia "Na frente" ja e feita em lugar()
end

function projetos.plataforma.plano(meio, f, piso)
	local p = projetos.plataforma
	local h = p.largura / 2
	local lista = {}
	for c = 0, p.camadas - 1 do
		local y = piso + c * ESPESSURA
		for k = 0, h - 1 do
			local x = -h + 1 + 2 * k
			somar(lista, ponto(meio, f, x, y, avanco(p) - h), ponto(meio, f, x, y, avanco(p) + h), CIMA, c, true)
		end
	end
	return lista
end

function projetos.plataforma.total()
	local p = projetos.plataforma
	return p.camadas * (p.largura / 2) * pedacos(p.largura)
end

function projetos.plataforma.caixas(meio, f, piso)
	local p = projetos.plataforma
	local h = p.largura / 2
	local lista = {}
	caixa(lista, meio, f, -h, h, piso, piso + p.camadas * ESPESSURA, avanco(p) - h, avanco(p) + h)
	return lista
end

-- ----- escada lisa -----
local INICIO = 2

local function medidaRampa(p)
	local comp = math.sqrt(p.comprimento ^ 2 + p.altura ^ 2)
	return comp, ESPESSURA * comp / p.comprimento
end

function projetos.escada.plano(meio, f, piso)
	local p = projetos.escada
	local h = p.largura / 2
	local _, passo = medidaRampa(p)
	local lista = {}
	for c = 0, p.camadas - 1 do
		local y = piso + c * passo
		for k = 0, h - 1 do
			local x = -h + 1 + 2 * k
			somar(lista, ponto(meio, f, x, y, INICIO),
				ponto(meio, f, x, y + p.altura, INICIO + p.comprimento), CIMA, c, true)
		end
	end
	return lista
end

function projetos.escada.total()
	local p = projetos.escada
	return p.camadas * (p.largura / 2) * pedacos((medidaRampa(p)))
end

function projetos.escada.caixas(meio, f, piso)
	local p = projetos.escada
	local comp, passo = medidaRampa(p)
	local a = ponto(meio, f, 0, piso, INICIO)
	local b = ponto(meio, f, 0, piso + p.altura, INICIO + p.comprimento)
	local sobe = ESPESSURA / 2 + (p.camadas - 1) * passo / 2
	return {{
		centro = (a + b) / 2 + CIMA * sobe,
		tamanho = Vector3.new(p.largura, p.camadas * ESPESSURA, comp),
		direcao = (b - a).Unit,
	}}
end

-- ----- corredor -----
local function corredorGrossura(p)
	return math.max(1, math.min(p.grossura, math.floor((p.largura - 2) / (2 * ESPESSURA))))
end

function projetos.corredor.plano(meio, f, piso)
	local p = projetos.corredor
	local r = f:Cross(CIMA).Unit
	local G = corredorGrossura(p)
	local h = p.largura / 2
	local linhas = math.max(1, math.ceil(p.altura / 2))
	local e = h - G * ESPESSURA
	local comp = p.comprimento
	local z0, z1 = -comp / 2, comp / 2

	local lista = {}

	local function parede(x1, z1p, x2, z2p, y, normal, onda)
		somar(lista, ponto(meio, f, x1, y, z1p), ponto(meio, f, x2, y, z2p), normal, onda)
	end

	for i = 0, linhas - 1 do
		local y = piso + 0.5 + 2 * i
		for c = 0, G - 1 do
			local x = e + c * ESPESSURA
			parede(-x, z0, -x, z1, y, -r, i)
			parede(x, z0, x, z1, y, r, i)
		end
	end

	if p.teto then
		-- atravessado: cada madeira apoia nas duas paredes
		for c = 0, G - 1 do
			local y = piso + p.altura + (c - 1) * ESPESSURA
			for k = 0, math.ceil(comp / LARGURA) - 1 do
				local z = z0 + 1 + 2 * k
				somar(lista, ponto(meio, f, -h, y, z), ponto(meio, f, h, y, z), CIMA, linhas + c, true)
			end
		end
	end

	if p.chao and p.chao > 0 then
		local nFileiras = math.max(1, math.ceil(p.largura / LARGURA))
		local passo = p.largura / nFileiras
		for c = 0, p.chao - 1 do
			local y = piso + 0.5 + c * ESPESSURA
			for i = 0, nFileiras - 1 do
				local desl = -h + passo * (i + 0.5)
				somar(lista,
					ponto(meio, f, desl, y, z0),
					ponto(meio, f, desl, y, z1),
					CIMA, 100000 + c * 1000 + i, false)
			end
		end
	end
	return lista
end

function projetos.corredor.total()
	local p = projetos.corredor
	local G = corredorGrossura(p)
	local linhas = math.max(1, math.ceil(p.altura / 2))
	local nFileiras = math.max(1, math.ceil(p.largura / LARGURA))
	local compPecas = pedacos(p.comprimento)
	local paredes = 2 * G * linhas * compPecas
	local teto = p.teto and (G * math.ceil(p.comprimento / LARGURA) * pedacos(p.largura)) or 0
	local chao = (p.chao or 0) * nFileiras * compPecas
	return paredes + teto + chao
end

function projetos.corredor.caixas(meio, f, piso)
	local p = projetos.corredor
	local G = corredorGrossura(p)
	local T = G * ESPESSURA
	local h = p.largura / 2
	local comp = p.comprimento
	local z0, z1 = -comp / 2, comp / 2
	local base = piso - 0.5
	local topo = piso + p.altura - 0.5
	local lista = {}
	caixa(lista, meio, f, -h, -h + T, base, topo, z0, z1)
	caixa(lista, meio, f, h - T, h, base, topo, z0, z1)
	if p.teto then
		caixa(lista, meio, f, -h, h, topo, topo + T, z0, z1)
	end
	if p.chao and p.chao > 0 then
		caixa(lista, meio, f, -h, h, base, base + p.chao * ESPESSURA, z0, z1)
	end
	return lista
end

-- ============================================================
-- BOLA FECHADA COM ENTRADA NA FRENTE
-- ============================================================
-- cada camada e um anel de madeiras deitadas, apoiado no anel de baixo
local PASSO_RAIO = 0.7 -- quanto um anel pode passar do anel de baixo

local function raiosDaBola(R)
	local raios, n = {}, math.floor(R / ESPESSURA * 2)
	for k = 1, n do
		local d = (k - 0.5) * ESPESSURA - R
		raios[k] = math.sqrt(math.max(R * R - d * d, 0))
	end
	for k = 2, n do raios[k] = math.min(raios[k], raios[k - 1] + PASSO_RAIO) end
	for k = n - 1, 1, -1 do raios[k] = math.min(raios[k], raios[k + 1] + PASSO_RAIO) end
	return raios
end

function projetos.bola.degraus(meio, f, piso)
	local p = projetos.bola
	local r = f:Cross(CIMA).Unit
	local G = math.max(1, p.grossura)
	local meiaPorta = (p.entradaLargura or 4) / 2
	local alturaPorta = p.entradaAltura or 6
	local raios = raiosDaBola(p.raio)
	local lista = {}
	local vergaFeita = {}

	local function madeira(a, b, onda)
		local antes = #lista
		somar(lista, a, b, CIMA, onda, false)
		for i = antes + 1, #lista do lista[i].porCamada = true end
	end

	for k, raio in ipairs(raios) do
		local y = piso + (k - 1) * ESPESSURA
		local naPorta = (k - 0.5) * ESPESSURA < alturaPorta
		for c = 0, G - 1 do
			local rr = raio + c * LARGURA
			local n = math.max(6, math.ceil(2 * math.pi * rr / 2.5))
			-- x = lado, z = frente; o anel comeca e termina atras
			local function ponta(j)
				local ang = -math.pi / 2 + j / n * math.pi * 2
				return rr * math.cos(ang), rr * math.sin(ang)
			end
			local function mundo(x, z)
				return Vector3.new(meio.X + r.X * x + f.X * z, y, meio.Z + r.Z * x + f.Z * z)
			end
			local vaoA, vaoB = nil, nil
			for j = 0, n - 1 do
				local x1, z1 = ponta(j)
				local x2, z2 = ponta(j + 1)
				local naFrente = p.entrada and z1 + z2 > 0 and math.min(x1, x2) < meiaPorta and math.max(x1, x2) > -meiaPorta
				if naFrente and (naPorta or not vergaFeita[c]) then
					vaoA = vaoA or mundo(x1, z1)
					vaoB = mundo(x2, z2)
				else
					madeira(mundo(x1, z1), mundo(x2, z2), k * 10)
				end
			end
			-- a primeira camada acima da porta ganha uma viga inteira por cima do vao
			if not naPorta and not vergaFeita[c] then
				vergaFeita[c] = true
				if vaoA then madeira(vaoA, vaoB, k * 10 + 1) end
			end
		end
		-- tampa o furo do chao e o do topo
		if k == 1 or k == #raios then
			local x = r * raio
			local c = Vector3.new(meio.X, y, meio.Z)
			madeira(c - x, c + x, k * 10 + 2)
		end
	end
	return lista
end

-- esfera lisa: cada madeira deitada na curva, anel por anel de baixo para cima
function projetos.bola.liso(meio, f, piso)
	local p = projetos.bola
	local r = f:Cross(CIMA).Unit
	local G = math.max(1, p.grossura)
	local meiaPorta = (p.entradaLargura or 4) / 2
	local alturaPorta = p.entradaAltura or 6
	local lista = {}
	local anterior = {}

	for c = 0, G - 1 do
		local R = p.raio + c * ESPESSURA
		local centro = Vector3.new(meio.X, piso + p.raio + 0.5, meio.Z)
		local aneis = math.ceil(math.pi * R / 1.5)
		anterior = {}
		for k = 0, aneis do
			local ang = math.pi * k / aneis -- 0 = fundo, pi = topo
			local y = centro.Y - R * math.cos(ang)
			local atual = {}
			local function madeira(a, b, normal)
				local antes = #lista
				somar(lista, a, b, normal, c * 10000 + k, false)
				for i = antes + 1, #lista do
					lista[i].porCamada = true
					table.insert(atual, lista[i])
				end
			end

			if k == 0 or k == aneis then -- tampa do fundo e do topo
				local yy = (k == 0) and (centro.Y - R - 0.5) or y
				local meioTampa = Vector3.new(centro.X, yy, centro.Z)
				madeira(meioTampa - r, meioTampa + r, CIMA)
			else
				local rr = R * math.sin(ang)
				local n = math.max(8, math.ceil(2 * math.pi * rr / 1.8))
				for j = 0, n - 1 do
					local a1 = -math.pi / 2 + j / n * math.pi * 2
					local a2 = -math.pi / 2 + (j + 1) / n * math.pi * 2
					local x1, z1 = rr * math.cos(a1), rr * math.sin(a1)
					local x2, z2 = rr * math.cos(a2), rr * math.sin(a2)
					local a = Vector3.new(centro.X + r.X * x1 + f.X * z1, y, centro.Z + r.Z * x1 + f.Z * z1)
					local b = Vector3.new(centro.X + r.X * x2 + f.X * z2, y, centro.Z + r.Z * x2 + f.Z * z2)
					local porta = p.entrada and z1 + z2 > 0 and math.min(x1, x2) < meiaPorta and math.max(x1, x2) > -meiaPorta
						and y > piso + 0.8 and y < piso + alturaPorta + 0.7
					if not porta then
						madeira(a, b, ((a + b) / 2 - centro).Unit)
					end
				end
			end

			-- apoio: o anel de baixo e o proprio anel
			local vizinhos = {}
			for _, m in ipairs(anterior) do table.insert(vizinhos, m) end
			for _, m in ipairs(atual) do table.insert(vizinhos, m) end
			for _, m in ipairs(atual) do
				if k > 0 then m.vizinhos = vizinhos end
			end
			anterior = atual
		end
	end
	return lista
end

function projetos.bola.plano(meio, f, piso)
	if projetos.bola.lisa then return projetos.bola.liso(meio, f, piso) end
	return projetos.bola.degraus(meio, f, piso)
end

function projetos.bola.total()
	local p = projetos.bola
	return math.floor(8 * p.raio * p.raio * math.max(1, p.grossura))
end

function projetos.bola.caixas(meio, f, piso)
	local p = projetos.bola
	local R = p.raio
	return {{
		centro = Vector3.new(meio.X, piso + R, meio.Z),
		tamanho = Vector3.new(R * 2, R * 2, R * 2),
		direcao = f,
	}}
end

-- ----- jaula do GEF -----
do
	local p = {nome = "Jaula", largura = 24, altura = 16, espaco = 2, grossura = 2,
		teto = true, chao = false, frente = false, frenteDist = 20}
	p.previa, p.partes, p.pasta = false, {}, nil
	projetos.gef = p

	-- onde fica cada barra em um lado (de -h a h)
	local function posicoes(h)
		local n = math.max(2, math.floor((p.largura - 2) / (p.espaco + 2)) + 1)
		local t = {}
		for i = 0, n - 1 do t[i + 1] = -h + 1 + (p.largura - 2) * i / (n - 1) end
		return t
	end

	local function marcar(lista, a, b, normal, onda, emFila)
		local antes = #lista
		somar(lista, a, b, normal, onda, emFila)
		for i = antes + 1, #lista do lista[i].porCamada = true end
	end

	-- barras: chama fn(x, z, lado de fora) para cada uma
	local function barras(f, fn)
		local r = f:Cross(CIMA).Unit
		local h = p.largura / 2
		local t = posicoes(h)
		for c = 0, p.grossura - 1 do
			local e = h - p.grossura * ESPESSURA + c * ESPESSURA
			for i, v in ipairs(t) do
				fn(v, e, f)
				fn(v, -e, -f)
				if i > 1 and i < #t then
					fn(e, v, r)
					fn(-e, v, -r)
				end
			end
		end
	end

	function p.plano(meio, f, piso)
		local h, topo = p.largura / 2, piso + p.altura
		local lista = {}
		local function pt(x, y, z) return ponto(meio, f, x, y, z) end
		if p.chao then
			for k = 0, h - 1 do
				local x = -h + 1 + 2 * k
				marcar(lista, pt(x, piso, -h), pt(x, piso, h), CIMA, -1000, true)
			end
		end
		barras(f, function(x, z, fora)
			marcar(lista, pt(x, piso, z), pt(x, topo, z), fora, 0, true)
		end)
		-- viga em cima das barras
		marcar(lista, pt(-h, topo, h - 1), pt(h, topo, h - 1), CIMA, 1000, true)
		marcar(lista, pt(-h, topo, -h + 1), pt(h, topo, -h + 1), CIMA, 1000, true)
		marcar(lista, pt(h - 1, topo, -h + 2), pt(h - 1, topo, h - 2), CIMA, 1500, true)
		marcar(lista, pt(-h + 1, topo, -h + 2), pt(-h + 1, topo, h - 2), CIMA, 1500, true)
		if p.teto then
			for k = 0, h - 1 do
				local z = -h + 1 + 2 * k
				marcar(lista, pt(-h, topo + ESPESSURA, z), pt(h, topo + ESPESSURA, z), CIMA, 2000, true)
			end
		end
		-- vigas e teto se apoiam na madeira pronta mais perto
		for _, m in ipairs(lista) do
			if m.onda >= 1000 then m.vizinhos = lista end
		end
		return lista
	end

	function p.total()
		local n = #posicoes(p.largura / 2)
		local t = (4 * n - 4) * p.grossura * pedacos(p.altura) + 4 * pedacos(p.largura)
		local tampa = (p.largura / 2) * pedacos(p.largura)
		return t + (p.teto and tampa or 0) + (p.chao and tampa or 0)
	end

	function p.caixas(meio, f, piso)
		local h, topo, T = p.largura / 2, piso + p.altura, p.grossura * ESPESSURA
		local lista = {}
		local t = posicoes(h)
		local function barra(x1, x2, z1, z2) caixa(lista, meio, f, x1, x2, piso, topo, z1, z2) end
		for i, v in ipairs(t) do
			barra(v - 1, v + 1, h - T, h)
			barra(v - 1, v + 1, -h, -h + T)
			if i > 1 and i < #t then
				barra(h - T, h, v - 1, v + 1)
				barra(-h, -h + T, v - 1, v + 1)
			end
		end
		if p.teto then caixa(lista, meio, f, -h, h, topo, topo + 1, -h, h) end
		if p.chao then caixa(lista, meio, f, -h, h, piso, piso + ESPESSURA, -h, h) end
		return lista
	end
end

-- ----- letras 3D -----
do
	local p = {nome = "Letra", texto = "P", tamanho = 2, fundura = 1, frente = true, frenteDist = 16}
	p.previa, p.partes, p.pasta = false, {}, nil
	projetos.letra = p

	-- cada letra: 7 linhas de 5 quadradinhos (de cima para baixo)
	local FONTE = {
		A = "01110 10001 10001 11111 10001 10001 10001", B = "11110 10001 10001 11110 10001 10001 11110",
		C = "01111 10000 10000 10000 10000 10000 01111", D = "11110 10001 10001 10001 10001 10001 11110",
		E = "11111 10000 10000 11110 10000 10000 11111", F = "11111 10000 10000 11110 10000 10000 10000",
		G = "01111 10000 10000 10111 10001 10001 01111", H = "10001 10001 10001 11111 10001 10001 10001",
		I = "11111 00100 00100 00100 00100 00100 11111", J = "00111 00010 00010 00010 00010 10010 01100",
		K = "10001 10010 10100 11000 10100 10010 10001", L = "10000 10000 10000 10000 10000 10000 11111",
		M = "10001 11011 10101 10101 10001 10001 10001", N = "10001 11001 11001 10101 10011 10011 10001",
		O = "01110 10001 10001 10001 10001 10001 01110", P = "11110 10001 10001 11110 10000 10000 10000",
		Q = "01110 10001 10001 10001 10101 10010 01101", R = "11110 10001 10001 11110 10100 10010 10001",
		S = "01111 10000 10000 01110 00001 00001 11110", T = "11111 00100 00100 00100 00100 00100 00100",
		U = "10001 10001 10001 10001 10001 10001 01110", V = "10001 10001 10001 10001 10001 01010 00100",
		W = "10001 10001 10001 10101 10101 11011 10001", X = "10001 10001 01010 00100 01010 10001 10001",
		Y = "10001 10001 01010 00100 00100 00100 00100", Z = "11111 00001 00010 00100 01000 10000 11111",
		["0"] = "01110 10001 10011 10101 11001 10001 01110", ["1"] = "00100 01100 00100 00100 00100 00100 01110",
		["2"] = "01110 10001 00001 00010 00100 01000 11111", ["3"] = "11110 00001 00001 01110 00001 00001 11110",
		["4"] = "00010 00110 01010 10010 11111 00010 00010", ["5"] = "11111 10000 11110 00001 00001 10001 01110",
		["6"] = "00110 01000 10000 11110 10001 10001 01110", ["7"] = "11111 00001 00010 00100 01000 01000 01000",
		["8"] = "01110 10001 10001 01110 10001 10001 01110", ["9"] = "01110 10001 10001 01111 00001 00010 01100",
		["!"] = "00100 00100 00100 00100 00100 00000 00100", ["?"] = "01110 10001 00001 00010 00100 00000 00100",
		["-"] = "00000 00000 00000 11111 00000 00000 00000", ["+"] = "00000 00100 00100 11111 00100 00100 00000",
		["."] = "00000 00000 00000 00000 00000 00000 00100",
	}
	local ACENTOS = {["á"] = "a", ["à"] = "a", ["â"] = "a", ["ã"] = "a", ["é"] = "e", ["ê"] = "e",
		["í"] = "i", ["ó"] = "o", ["ô"] = "o", ["õ"] = "o", ["ú"] = "u", ["ç"] = "c",
		["Á"] = "A", ["À"] = "A", ["Â"] = "A", ["Ã"] = "A", ["É"] = "E", ["Ê"] = "E",
		["Í"] = "I", ["Ó"] = "O", ["Ô"] = "O", ["Õ"] = "O", ["Ú"] = "U", ["Ç"] = "C"}

	-- grade[py][coluna], py = 0 embaixo
	local function grade()
		local t = p.texto
		for com, sem in pairs(ACENTOS) do t = string.gsub(t, com, sem) end
		t = string.upper(t)
		local g, largura = {}, 0
		for py = 0, 6 do g[py] = {} end
		for i = 1, #t do
			local ch = string.sub(t, i, i)
			local desenho = FONTE[ch]
			if desenho then
				if largura > 0 then largura = largura + 1 end
				local linha = 0
				for pontos in string.gmatch(desenho, "%d+") do
					for c = 1, 5 do
						if string.sub(pontos, c, c) == "1" then g[6 - linha][largura + c - 1] = true end
					end
					linha = linha + 1
				end
				largura = largura + 5
			elseif ch == " " and largura > 0 then
				largura = largura + 3
			end
		end
		return g, largura
	end

	-- trechos seguidos de uma linha da grade
	local function trechos(linha, largura, fn)
		local inicio = nil
		for c = 0, largura do
			local cheio = c < largura and linha[c]
			if cheio and not inicio then
				inicio = c
			elseif not cheio and inicio then
				fn(inicio, c - 1)
				inicio = nil
			end
		end
	end

	-- ordem de construcao: comeca no chao e vai passando de quadradinho em
	-- quadradinho vizinho, assim cada madeira encosta em uma que ja existe
	local function ordem(g, largura)
		local nivel, desce = {}, {}
		for py = 0, 6 do nivel[py], desce[py] = {}, {} end
		local RETOS = {{0, 1}, {0, -1}, {1, 0}, {-1, 0}}
		local CANTOS = {{1, 1}, {-1, 1}, {1, -1}, {-1, -1}}
		local prontos, n = {}, 0
		for c = 0, largura - 1 do
			if g[0][c] then
				nivel[0][c] = 0
				prontos[#prontos + 1] = {c, 0}
			end
		end
		local function vizinhos(lados)
			local novos = {}
			for _, q in ipairs(prontos) do
				for _, d in ipairs(lados) do
					local c, py = q[1] + d[1], q[2] + d[2]
					if g[py] and g[py][c] then
						if not nivel[py][c] then
							nivel[py][c] = n + 1
							desce[py][c] = d[2] < 0 -- pendurado: monta de cima para baixo
							novos[#novos + 1] = {c, py}
						elseif nivel[py][c] == n + 1 and d[2] >= 0 then
							desce[py][c] = false
						end
					end
				end
			end
			return novos
		end
		while true do
			-- primeiro os de lado/em cima; na diagonal so se nao tiver outro jeito
			local novos = vizinhos(RETOS)
			if #novos == 0 then novos = vizinhos(CANTOS) end
			-- partes soltas (como o "-") comecam uma nova sequencia
			for py = 0, 6 do
				for c = 0, largura - 1 do
					if #novos == 0 and g[py][c] and not nivel[py][c] then
						nivel[py][c] = n + 1
						novos[1] = {c, py}
					end
				end
			end
			if #novos == 0 then return nivel, desce end
			for _, q in ipairs(novos) do prontos[#prontos + 1] = q end
			n = n + 1
		end
	end

	function p.plano(meio, f, piso)
		local g, largura = grade()
		local nivel, desce = ordem(g, largura)
		local S = p.tamanho
		local x0 = -largura * S / 2
		local camadas = math.floor(S / ESPESSURA)
		local lista = {}
		for py = 0, 6 do
			local c = 0
			while c < largura do
				if g[py][c] then
					local fim = c
					while fim + 1 < largura and g[py][fim + 1] and nivel[py][fim + 1] == nivel[py][c]
						and desce[py][fim + 1] == desce[py][c] do
						fim = fim + 1
					end
					for l = 0, camadas - 1 do
						local y = piso + py * S + l * ESPESSURA
						local passo = desce[py][c] and (camadas - 1 - l) or l
						for d = 0, p.fundura - 1 do
							local z = (d - (p.fundura - 1) / 2) * LARGURA
							local antes = #lista
							somar(lista, ponto(meio, f, x0 + c * S, y, z), ponto(meio, f, x0 + (fim + 1) * S, y, z),
								CIMA, nivel[py][c] * camadas + passo, false)
							for i = antes + 1, #lista do lista[i].porCamada = true end
						end
					end
					c = fim + 1
				else
					c = c + 1
				end
			end
		end
		table.sort(lista, function(a, b) return a.onda < b.onda end)
		-- cada madeira se apoia na madeira pronta mais perto dela
		for _, m in ipairs(lista) do m.vizinhos = lista end
		return lista
	end

	function p.total()
		return #p.texto * 14 * math.floor(p.tamanho / ESPESSURA) * p.fundura
	end

	function p.caixas(meio, f, piso)
		local g, largura = grade()
		local S, meiaF = p.tamanho, p.fundura * LARGURA / 2
		local x0 = -largura * S / 2
		local lista = {}
		for py = 0, 6 do
			trechos(g[py], largura, function(c1, c2)
				caixa(lista, meio, f, x0 + c1 * S, x0 + (c2 + 1) * S, piso + py * S, piso + (py + 1) * S, -meiaF, meiaF)
			end)
		end
		return lista
	end
end

-- ----- predio com andares e escadas -----
do
	local p = {nome = "Prédio", andares = 3, largura = 20, comprimento = 24, altura = 10, grossura = 2,
		rampa = 4, janela = true, chao = true, frente = true, frenteDist = 16, viraPorta = true}
	p.previa, p.partes, p.pasta = false, {}, nil
	projetos.predio = p

	local PATAMAR = 4 -- chao livre antes e depois de cada escada

	-- medidas usadas de verdade (nao deixa a escada ficar em pe nem tapar a porta)
	function p.medidas()
		local T = math.min(p.grossura, 4) * ESPESSURA
		local E = p.rampa
		local W = math.max(p.largura, 4 * math.ceil((2 * (E + T) + 6) / 4))
		local D = math.max(p.comprimento, p.altura + 10 + 2 * math.ceil(T))
		return W / 2, D / 2, T, E, D / 2 - T - PATAMAR
	end

	-- uma parede de a ate b, pulando os buracos (porta e janelas)
	local function trechos(a, b, buracos, fn)
		local ini = a
		for _, v in ipairs(buracos) do
			if v[1] - ini >= MINIMO then fn(ini, v[1]) end
			ini = math.max(ini, v[2])
		end
		if b - ini >= MINIMO then fn(ini, b) end
	end

	local function janelas(meia)
		if meia * 2 >= 20 then
			local c = meia / 2
			return {{-c - 2, -c + 2}, {c - 2, c + 2}}
		end
		return {{-2, 2}}
	end

	-- escada do andar r (comeca no 0): um lado e um sentido diferentes a cada andar
	local function escadaDo(r)
		local lado = (r % 2 == 0) and -1 or 1
		return lado, -lado
	end

	local function alturasEscada(r, piso)
		local y0 = (r == 0) and piso or (piso + r * p.altura - 0.5)
		return y0, piso + (r + 1) * p.altura - 0.5
	end

	function p.plano(meio, f, piso)
		local h, d, T, E, zr = p.medidas()
		local r = f:Cross(CIMA).Unit
		local H, N = p.altura, p.andares
		local G = math.min(p.grossura, 4)
		local ex, ez = h - T, d - T
		local linhas = H / 2
		local j1 = math.max(1, math.min(2, linhas - 3))
		local lista = {}

		local function peca(a, b, normal, onda, emFila)
			local antes = #lista
			somar(lista, a, b, normal, onda, emFila)
			for i = antes + 1, #lista do lista[i].porCamada = true end
			return antes
		end
		local function pt(x, y, z) return ponto(meio, f, x, y, z) end

		if p.chao then
			for k = 0, h - 1 do
				local x = -h + 1 + 2 * k
				peca(pt(x, piso, -d), pt(x, piso, d), CIMA, -1000, true)
			end
		end

		for andar = 0, N - 1 do
			-- paredes
			for i = 0, linhas - 1 do
				local y = piso + andar * H + 0.5 + 2 * i
				local onda = andar * 1000 + i
				local temJanela = p.janela and i >= j1 and i <= j1 + 1
				local frenteB, fundoB, ladoB = {}, {}, {}
				if temJanela then
					frenteB, fundoB, ladoB = janelas(h), janelas(h), janelas(ez)
				end
				if andar == 0 then -- terreo: porta no meio da frente
					frenteB = {}
					if i < 3 then frenteB = {{-2, 2}} end
					if temJanela then
						local c, meiaJ = (h + 2) / 2, math.min(4, h - 5) / 2
						local porta = (i < 3) and {-2, 2} or nil
						frenteB = {{-c - meiaJ, -c + meiaJ}}
						if porta then table.insert(frenteB, porta) end
						table.insert(frenteB, {c - meiaJ, c + meiaJ})
					end
				end
				for c = 0, G - 1 do
					local z = ez + c * ESPESSURA
					local x = ex + c * ESPESSURA
					trechos(-h, h, frenteB, function(a, b) peca(pt(a, y, z), pt(b, y, z), f, onda) end)
					trechos(-h, h, fundoB, function(a, b) peca(pt(a, y, -z), pt(b, y, -z), -f, onda) end)
					for _, s in ipairs({-1, 1}) do
						trechos(-ez, ez, ladoB, function(a, b)
							peca(pt(x * s, y, a), pt(x * s, y, b), r * s, onda)
						end)
					end
				end
			end

			-- laje em cima deste andar (com o buraco da escada, menos no telhado)
			local ylaje = piso + (andar + 1) * H - 0.5
			local lado = escadaDo(andar)
			for k = 0, h - 1 do
				local x = -h + 1 + 2 * k
				local naEscada = andar < N - 1 and (x * lado + 1) > (ex - E) + 0.01 and (x * lado - 1) < ex - 0.01
				local onda = andar * 1000 + 500
				local antes = #lista
				if naEscada then
					peca(pt(x, ylaje, -d), pt(x, ylaje, -zr), CIMA, onda, true)
					peca(pt(x, ylaje, d), pt(x, ylaje, zr), CIMA, onda, true)
				else
					peca(pt(x, ylaje, -d), pt(x, ylaje, d), CIMA, onda, true)
				end
				for i = antes + 1, #lista do lista[i].vizinhos = lista end
			end

			-- escada lisa ate o proximo andar
			if andar < N - 1 then
				local _, sentido = escadaDo(andar)
				local y0, y1 = alturasEscada(andar, piso)
				for k = 0, E / 2 - 1 do
					local x = lado * (ex - 1 - 2 * k)
					local antes = #lista
					peca(pt(x, y0, -zr * sentido), pt(x, y1, zr * sentido), CIMA, andar * 1000 + 600, true)
					for i = antes + 1, #lista do lista[i].vizinhos = lista end
				end
			end
		end
		table.sort(lista, function(a, b) return a.onda < b.onda end)
		return lista
	end

	function p.total() -- estimativa; a conta exata vem do plano
		local h, d = p.medidas()
		local parede = 4 * (p.altura / 2) * math.min(p.grossura, 4) * pedacos(2 * math.max(h, d))
		return p.andares * (parede + h * pedacos(2 * d) + p.rampa / 2)
	end

	function p.caixas(meio, f, piso)
		local h, d, T, E, zr = p.medidas()
		local H, N = p.altura, p.andares
		local ex, ez = h - T, d - T
		local lista = {}
		for andar = 0, N - 1 do
			local base, topo = piso + andar * H - 0.5, piso + (andar + 1) * H - 0.5
			if andar == 0 then -- porta aberta na frente
				caixa(lista, meio, f, -h, -2, base, topo, ez, d)
				caixa(lista, meio, f, 2, h, base, topo, ez, d)
				caixa(lista, meio, f, -2, 2, piso + 5.5, topo, ez, d)
				if p.chao then caixa(lista, meio, f, -h, h, piso, piso + ESPESSURA, -d, d) end
			else
				caixa(lista, meio, f, -h, h, base, topo, ez, d)
			end
			caixa(lista, meio, f, -h, h, base, topo, -d, -ez)
			caixa(lista, meio, f, -h, -ex, base, topo, -ez, ez)
			caixa(lista, meio, f, ex, h, base, topo, -ez, ez)

			local lado, sentido = escadaDo(andar)
			if andar < N - 1 then
				-- laje em volta do buraco
				local dentro = lado * (ex - E)
				caixa(lista, meio, f, math.min(dentro, -lado * h), math.max(dentro, -lado * h),
					topo, topo + ESPESSURA, -d, d)
				local a1, a2 = math.min(dentro, lado * h), math.max(dentro, lado * h)
				caixa(lista, meio, f, a1, a2, topo, topo + ESPESSURA, -d, -zr)
				caixa(lista, meio, f, a1, a2, topo, topo + ESPESSURA, zr, d)

				local y0, y1 = alturasEscada(andar, piso)
				local x = lado * (ex - E / 2)
				local a = ponto(meio, f, x, y0, -zr * sentido)
				local b = ponto(meio, f, x, y1, zr * sentido)
				table.insert(lista, {
					centro = (a + b) / 2 + CIMA * (ESPESSURA / 2),
					tamanho = Vector3.new(E, ESPESSURA, (b - a).Magnitude),
					direcao = (b - a).Unit,
				})
			else
				caixa(lista, meio, f, -h, h, topo, topo + ESPESSURA, -d, d)
			end
		end
		return lista
	end
end

-- ----- previa (olho) -----
local function apagarPrevia(p)
	if p.pasta then p.pasta:Destroy() end
	p.pasta, p.partes, p.marca = nil, {}, nil
end

local function desenharPrevia(p)
	if not p.previa or (obra and obra.projeto == p) then return end
	local meio, f, piso = lugar(p)
	if not meio then return end
	local marca = {math.floor(meio.X * 4), math.floor(meio.Z * 4), math.floor(piso * 4),
		math.floor(f.X * 100), math.floor(f.Z * 100)}
	for _, k in ipairs({"largura", "altura", "comprimento", "camadas", "grossura", "raio", "chao", "teto",
		"janela", "janelaLargura", "janelaAlturaPe", "entradaLargura", "entradaAltura",
		"lisa",
		"entrada", "espaco", "texto", "tamanho", "fundura", "andares", "rampa"}) do
		table.insert(marca, tostring(p[k]))
	end
	marca = table.concat(marca, " ")
	if p.marca == marca and p.pasta and p.pasta.Parent == workspace then return end
	if not p.pasta or p.pasta.Parent ~= workspace then
		apagarPrevia(p)
		p.pasta = Instance.new("Folder")
		p.pasta.Name = "Previa" .. p.nome
		p.pasta.Parent = workspace
	end
	local caixas = p.caixas(meio, f, piso)
	for i, c in ipairs(caixas) do
		local parte = p.partes[i]
		if not parte then
			parte = Instance.new("Part")
			parte.Anchored = true
			parte.CanCollide = false
			parte.CanTouch = false
			parte.CanQuery = false
			parte.CastShadow = false
			parte.Material = Enum.Material.SmoothPlastic
			parte.Color = Color3.fromRGB(40, 255, 120)
			parte.Transparency = 0.65
			local contornoRoxo = Instance.new("SelectionBox")
			contornoRoxo.Color3 = Color3.fromRGB(170, 60, 255)
			contornoRoxo.LineThickness = 0.08
			contornoRoxo.Adornee = parte
			contornoRoxo.Parent = parte
			parte.Parent = p.pasta
			p.partes[i] = parte
		end
		if p == projetos.bola then
			parte.Shape = Enum.PartType.Ball
		else
			parte.Shape = Enum.PartType.Block
		end
		parte.Size = c.tamanho
		parte.CFrame = CFrame.lookAt(c.centro, c.centro + c.direcao)
	end
	for i = #p.partes, #caixas + 1, -1 do
		p.partes[i]:Destroy()
		p.partes[i] = nil
	end
	p.marca = marca
end

local relogioPrevia = 0
local conexaoPrevia = RunService.Heartbeat:Connect(function(dt)
	relogioPrevia = relogioPrevia + dt
	if relogioPrevia < 0.1 then return end
	relogioPrevia = 0
	for _, p in pairs(projetos) do
		if p.previa then desenharPrevia(p) end
	end
end)

-- ----- construir -----
-- o plano inteiro numa fila so, de baixo para cima, sem pausa entre as fileiras
local function montarFila(plano)
	local ondas, chaves = {}, {}
	for _, m in ipairs(plano) do
		if not ondas[m.onda] then
			ondas[m.onda] = {}
			table.insert(chaves, m.onda)
		end
		table.insert(ondas[m.onda], m)
	end
	table.sort(chaves)
	local fila = {}
	for _, o in ipairs(chaves) do
		for _, m in ipairs(ondas[o]) do table.insert(fila, m) end
	end
	return fila
end

local function construir(p, aoTerminar)
	local meio, f, piso, chaoPeca = lugar(p)
	if not ferramenta() then aviso("Segure o martelo") return aoTerminar() end
	if colocaLigado then aviso("Desligue Colocar sozinho") return aoTerminar() end
	if not meio then aviso("Fique no chão e olhe para frente") return aoTerminar() end

	desenharPrevia(p)
	local noAr = ar.ligado
	local esta = {projeto = p}
	obra = esta
	cdAuto(true)

	task.spawn(function()
		local feitas, total, mostrado = 0, 0, 0
		local function continuar()
			return obra == esta
		end
		local function contou()
			feitas = feitas + 1
			if os.clock() - mostrado >= 0.1 then
				mostrado = os.clock()
				aviso(p.nome .. ": " .. feitas .. "/" .. total)
			end
		end
		local ok, erro = pcall(function()
			aviso("Preparando...")
			task.wait()
			local fila = montarFila(p.plano(meio, f, piso))
			total = #fila
			for _, m in ipairs(fila) do m.fixo = noAr end
			local lisa = p == projetos.bola and p.lisa
			-- no ar ou bola lisa: se o jogo nao aceitar, percebe logo
			enviarLote(fila, chaoPeca, continuar, contou, (noAr or lisa) and 8 or nil)
			if lisa and feitas < total * 0.2 and continuar() then
				aviso("Jogo recusou a lisa, fazendo em degraus")
				fila = montarFila(p.degraus(meio, f, piso))
				for _, m in ipairs(fila) do m.fixo = noAr end
				feitas, total = 0, #fila
				enviarLote(fila, chaoPeca, continuar, contou, noAr and 8 or nil)
			end
		end)
		if not ok then warn("[Construtor] " .. tostring(erro)) end
		task.wait()
		if esta.guardou or not ferramenta() then
			aviso(p.nome .. ": parou, martelo guardado")
		elseif not continuar() then
			aviso(p.nome .. ": parou")
		elseif not ok then
			aviso("Erro na construção")
		elseif noAr and feitas == 0 then
			aviso("O jogo não aceitou madeira no ar")
		elseif feitas < total then
			aviso("O jogo recusou " .. (total - feitas) .. " madeiras")
		else
			aviso(p.nome .. ": pronto")
		end
		if obra == esta then obra = nil end
		cdAuto(false)
		aoTerminar()
	end)
end

-- ========= MARTELO DOURADO =========
local function itemNaMao()
	local char = player.Character
	return char and char:FindFirstChildOfClass("Tool")
end

local NOMES_CD = {"cooldown", "cool", "delay", "debounce", "interval"}
local originais, vistos = {}, {}

local function ehEspera(nome)
	nome = string.lower(nome)
	for _, k in ipairs(NOMES_CD) do
		if string.find(nome, k, 1, true) then return true end
	end
	return false
end

local function trocarValor(inst, chave, atual, novo, escrever)
	vistos[inst] = vistos[inst] or {}
	if not vistos[inst][chave] then
		vistos[inst][chave] = true
		table.insert(originais, function() escrever(atual) end)
	end
	escrever(novo)
end

local function zerar(inst)
	for nome, v in pairs(inst:GetAttributes()) do
		if ehEspera(nome) and ((type(v) == "number" and v > 0) or v == true) then
			local novo = 0
			if v == true then novo = false end
			trocarValor(inst, "@" .. nome, v, novo, function(x) inst:SetAttribute(nome, x) end)
		end
	end
	if inst:IsA("ValueBase") and ehEspera(inst.Name) then
		local v = inst.Value
		if (type(v) == "number" and v > 0) or v == true then
			local novo = 0
			if v == true then novo = false end
			trocarValor(inst, "Value", v, novo, function(x) inst.Value = x end)
		end
	end
end

local function restaurarEsperas()
	for _, desfazer in ipairs(originais) do pcall(desfazer) end
	originais, vistos = {}, {}
end

local NOMES_MUN = {
	ammo = true, currentammo = true, clip = true, mag = true, magazine = true, bullets = true,
	rounds = true, reserve = true, wood = true, woodcount = true, planks = true, plankcount = true,
	madeira = true, municao = true
}
local CHEIO = 9999999999
local municoes = {}
local escaneando = false

local function aplicarMunicao()
	for _, m in ipairs(municoes) do
		pcall(function()
			local v = m.ler()
			if type(v) == "number" and v ~= CHEIO then m.escrever(CHEIO) end
		end)
	end
end

local function restaurarMunicao()
	for _, m in ipairs(municoes) do pcall(m.escrever, m.original) end
	municoes = {}
end

local function achar(nome, ler, escrever)
	local v = ler()
	if type(v) == "number" and #municoes < 100 then
		table.insert(municoes, {nome = nome, ler = ler, escrever = escrever, original = v})
	end
end

local function reescanear()
	if escaneando then return end
	escaneando = true
	aviso("Escaneando...")
	task.spawn(function()
		local ok, erro = pcall(function()
			restaurarMunicao()
			local raizes = {player, player.Character, itemNaMao()}
			for _, raiz in pairs(raizes) do
				local lista = raiz:GetDescendants()
				table.insert(lista, raiz)
				for _, d in ipairs(lista) do
					for nome in pairs(d:GetAttributes()) do
						if NOMES_MUN[string.lower(nome)] then
							achar(nome, function() return d:GetAttribute(nome) end,
								function(x) d:SetAttribute(nome, x) end)
						end
					end
					if (d:IsA("IntValue") or d:IsA("NumberValue")) and NOMES_MUN[string.lower(d.Name)] then
						achar(d.Name, function() return d.Value end, function(x) d.Value = x end)
					end
				end
			end
			if getgc then
				local marco = os.clock()
				for _, t in ipairs(getgc(true)) do
					if type(t) == "table" then
						for k, v in next, t do
							if type(k) == "string" and type(v) == "number" and NOMES_MUN[string.lower(k)] then
								achar(k, function() return rawget(t, k) end, function(x)
									if setreadonly then pcall(setreadonly, t, false) end
									rawset(t, k, x)
								end)
							end
						end
					end
					if os.clock() - marco > 0.004 then
						task.wait()
						marco = os.clock()
					end
				end
			end
			aplicarMunicao()
		end)
		escaneando = false
		if not ok then
			warn("[Construtor] " .. tostring(erro))
			aviso("Erro ao escanear")
		elseif #municoes == 0 then
			aviso("Não achei a contagem de madeira")
		else
			aviso("Achei " .. #municoes .. " valores")
		end
	end)
end

local function diagnostico()
	local tool = itemNaMao()
	if not tool then return "Segure o martelo primeiro" end
	local linhas = {"ITEM: " .. tool.Name}
	local function add(inst)
		if #linhas >= 80 then return end
		local linha = inst.ClassName .. " " .. inst.Name
		if inst:IsA("ValueBase") then linha = linha .. " = " .. tostring(inst.Value) end
		table.insert(linhas, linha)
		for nome, v in pairs(inst:GetAttributes()) do
			table.insert(linhas, "  atributo " .. nome .. " = " .. tostring(v))
		end
	end
	add(tool)
	for _, d in ipairs(tool:GetDescendants()) do add(d) end
	table.insert(linhas, "BuildPlank: " .. tostring(tool:FindFirstChild("BuildPlank") ~= nil))
	for nome, v in pairs(player:GetAttributes()) do
		table.insert(linhas, "jogador " .. nome .. " = " .. tostring(v))
	end
	for nome, v in pairs(player.Character:GetAttributes()) do
		table.insert(linhas, "personagem " .. nome .. " = " .. tostring(v))
	end
	for _, m in ipairs(municoes) do
		table.insert(linhas, "municao " .. m.nome .. " (era " .. tostring(m.original) .. ")")
	end
	return table.concat(linhas, "\n")
end

local autoCd, cdDoScript = true, false
local acumulado = 0
local conexaoCd = RunService.Heartbeat:Connect(function(dt)
	-- soltou ou guardou o martelo: cancela na hora e nao volta sozinho
	if (obra or colocaLigado) and not ferramenta() then
		if obra then
			obra.guardou = true
			obra = nil
		end
		if colocaLigado then
			ligarColoca(false)
			if ar.soltarColoca then ar.soltarColoca() end
		end
		aviso("Parado: voce guardou o martelo")
	end
	if not semCd then return end
	acumulado = acumulado + dt
	if acumulado < 0.15 then return end
	acumulado = 0
	local tool
	if cdDoScript then tool = ferramenta() else tool = itemNaMao() end
	if tool then
		tool.Enabled = true
		pcall(zerar, tool)
		for _, d in ipairs(tool:GetDescendants()) do pcall(zerar, d) end
		pcall(zerar, player.Character)
	end
	aplicarMunicao()
end)

local mostrarCd = nil -- liga/desliga o interruptor na tela

cdAuto = function(ligar)
	if ligar then
		if autoCd and not semCd then
			semCd, cdDoScript = true, true
			if mostrarCd then mostrarCd(true) end
		end
	elseif cdDoScript and not obra and not colocaLigado then
		semCd, cdDoScript = false, false
		if mostrarCd then mostrarCd(false) end
		restaurarEsperas()
		for _, m in ipairs(municoes) do pcall(m.escrever, m.original) end
	end
end

-- ----- menos lag: madeiras sem sombra (so na sua tela) -----
local semSombra = {}
local escutaSombra = nil

local function tirarSombra(p)
	if p:IsA("BasePart") and p.CastShadow ~= false then
		p.CastShadow = false
		semSombra[p] = true
	end
end

local function ligarMenosLag(ligar)
	if escutaSombra then escutaSombra:Disconnect() escutaSombra = nil end
	local planks = workspace:FindFirstChild("Planks")
	if ligar then
		if planks then
			for _, p in ipairs(planks:GetChildren()) do tirarSombra(p) end
			escutaSombra = planks.ChildAdded:Connect(tirarSombra)
		end
	else
		for p in pairs(semSombra) do p.CastShadow = true end
		semSombra = setmetatable({}, {__mode = "k"})
	end
end
setmetatable(semSombra, {__mode = "k"})

-- ========= INTERFACE HUB 7W7 =========
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local playerGui = player:WaitForChild("PlayerGui")

local TITULO = "HUB 7W7 | V2"
local SUBTITULO = "by nicole"

local function imagem(id)
	return "rbxthumb://type=Asset&id=" .. id .. "&w=420&h=420"
end

local IMG_FUNDO = imagem("127957198258216")
local IMG_BOTAO_ABRIR_FECHAR = imagem("18463649483")
local IMG_LOGO = imagem("114082256467029")
local SOM_MUSICA = "rbxassetid://113498325718677"
local SOM_CLIQUE = "rbxassetid://125894130015347"
local VOLUME_MUSICA = 0.5

local BRANCO = Color3.new(1, 1, 1)
local CINZA = Color3.fromRGB(165, 165, 172)
local DESCRICAO_COR = Color3.fromRGB(205, 205, 212)
local APAGADO = Color3.fromRGB(80, 80, 85)
local VERDE = Color3.fromRGB(52, 199, 89)
local ROXO = Color3.fromRGB(140, 70, 210)
local conexoesTela = {}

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

local function canto(obj, arredondado)
	novo("UICorner", { CornerRadius = UDim.new(0, arredondado) }, obj)
end

local function quadro(pai, x, y, w, h, cor, transparencia, arredondado)
	local f = novo("Frame", {
		Position = UDim2.new(0, x, 0, y),
		Size = UDim2.new(0, w, 0, h),
		BackgroundColor3 = cor or BRANCO,
		BackgroundTransparency = transparencia or 0,
	}, pai)
	if arredondado then
		canto(f, arredondado)
	end
	return f
end

local function texto(pai, conteudo, x, y, w, h, tamanhoLetra, cor, fonte)
	return novo("TextLabel", {
		Position = UDim2.new(0, x, 0, y),
		Size = UDim2.new(0, w, 0, h),
		BackgroundTransparency = 1,
		Text = conteudo,
		TextSize = tamanhoLetra,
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

local function traco(pai, cx, cy, comprimentoTraco, angulo, cor)
	local f = quadro(pai, cx, cy, comprimentoTraco, 3, cor or CINZA, 0, 2)
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Rotation = angulo
	return f
end

local function anel(pai, x, y, medida, cor)
	local f = quadro(pai, x, y, medida, medida, BRANCO, 1, medida)
	novo("UIStroke", { Color = cor or CINZA, Thickness = 3 }, f)
	return f
end

-------------------- tela e sons --------------------
gui = novo("ScreenGui", {
	Name = "HubTest",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 50,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, (gethui and gethui()) or playerGui)

local musica = novo("Sound", { SoundId = SOM_MUSICA, Looped = true, Volume = 0 }, gui)
local clique = novo("Sound", { SoundId = SOM_CLIQUE, Volume = 1 }, gui)

musica.Loaded:Connect(function()
	if musica.TimeLength <= 0 then
		warn("[HUB 7W7] Musica carregou com duracao 0 (ID invalido ou sem permissao): " .. SOM_MUSICA)
	end
end)

local function tocarClique()
	clique.TimePosition = 0
	clique:Play()
end

local function arrastavel(alca, alvo, aoToque)
	local dedo, inicio, posInicial, moveu = nil, nil, nil, false
	alca.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dedo, inicio, posInicial, moveu = i, i.Position, alvo.Position, false
		end
	end)
	table.insert(conexoesTela, UserInputService.InputChanged:Connect(function(i)
		if not dedo then return end
		local mouse = dedo.UserInputType == Enum.UserInputType.MouseButton1
			and i.UserInputType == Enum.UserInputType.MouseMovement
		if i ~= dedo and not mouse then return end
		local d = i.Position - inicio
		if d.Magnitude > 8 then moveu = true end
		if moveu then
			alvo.Position = UDim2.new(posInicial.X.Scale, posInicial.X.Offset + d.X,
				posInicial.Y.Scale, posInicial.Y.Offset + d.Y)
		end
	end))
	table.insert(conexoesTela, UserInputService.InputEnded:Connect(function(i)
		if not dedo then return end
		local mouse = dedo.UserInputType == Enum.UserInputType.MouseButton1
			and i.UserInputType == Enum.UserInputType.MouseButton1
		if i ~= dedo and not mouse then return end
		dedo = nil
		if not moveu and aoToque then aoToque() end
	end))
end

-------------------- janela --------------------
local janela = quadro(gui, 0, 0, 1032, 855, Color3.fromRGB(18, 19, 22), 0.08, 36)
janela.Visible = false
janela.Active = true
local escalaJanela = novo("UIScale", {}, janela)

local fundo = novo("ImageLabel", {
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	Image = IMG_FUNDO,
	ImageTransparency = 0.55,
	ScaleType = Enum.ScaleType.Crop,
}, janela)
canto(fundo, 36)

local logo = novo("ImageLabel", {
	Position = UDim2.new(0, 32, 0, 25),
	Size = UDim2.new(0, 40, 0, 40),
	BackgroundColor3 = Color3.new(0, 0, 0),
	Image = IMG_LOGO,
}, janela)
canto(logo, 8)
texto(janela, TITULO, 103, 19, 600, 32, 27)
texto(janela, SUBTITULO, 103, 49, 600, 26, 22, Color3.fromRGB(205, 205, 212), Enum.Font.Gotham)
local barra = botaoInvisivel(janela, 0, 0, 780, 88)
arrastavel(barra, janela)

traco(janela, 826, 46, 20, 0)
local quadradinho = quadro(janela, 894, 34, 24, 24, BRANCO, 1, 6)
novo("UIStroke", { Color = CINZA, Thickness = 3 }, quadradinho)
traco(janela, 986, 46, 28, 45)
traco(janela, 986, 46, 28, -45)

local botaoMin = botaoInvisivel(janela, 798, 18, 56, 56)
local botaoGrande = botaoInvisivel(janela, 878, 18, 56, 56)
local botaoX = botaoInvisivel(janela, 958, 18, 56, 56)

-------------------- lado esquerdo --------------------
local busca = quadro(janela, 13, 92, 378, 70, Color3.fromRGB(16, 17, 20), 0.25, 18)
anel(busca, 27, 21, 22)
traco(busca, 52, 46, 12, 45)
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

anel(janela, 37, 200, 22, Color3.fromRGB(165, 165, 172))
texto(janela, "HUB 7W7 Functions", 81, 196, 260, 30, 22, Color3.fromRGB(190, 190, 198))
local seta1 = traco(janela, 345, 211, 14, -40)
local seta2 = traco(janela, 355, 211, 14, 40)
local botaoSecao = botaoInvisivel(janela, 13, 186, 370, 50)

local listaAbas = novo("ScrollingFrame", {
	Position = UDim2.new(0, 13, 0, 240),
	Size = UDim2.new(0, 361, 0, 394),
	BackgroundColor3 = Color3.fromRGB(16, 17, 20),
	BackgroundTransparency = 0.35,
	ScrollBarThickness = 8,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	CanvasSize = UDim2.new(0, 0, 0, 0),
}, janela)
canto(listaAbas, 18)
novo("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, listaAbas)
quadro(janela, 386, 186, 4, 436, BRANCO, 0.85, 2)

status = texto(janela, "Parado", 26, 650, 350, 90, 24, Color3.fromRGB(120, 230, 150), Enum.Font.GothamBold)
status.TextWrapped = true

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
local painel = quadro(janela, 404, 92, 614, 750, Color3.fromRGB(15, 16, 19), 0.16, 24)
novo("UIStroke", { Color = Color3.fromRGB(255, 255, 255), Thickness = 1, Transparency = 0.88 }, painel)

local abas = {}

local function selecionar(escolhida)
	for _, aba in ipairs(abas) do
		local ativa = aba == escolhida
		aba.botao.BackgroundColor3 = ativa and Color3.fromRGB(55, 58, 66) or Color3.fromRGB(16, 17, 20)
		aba.botao.BackgroundTransparency = ativa and 0.25 or 0.45
		aba.pagina.Visible = ativa
	end
end

local function criarAba(nome, tituloAba)
	local botao = novo("TextButton", {
		Size = UDim2.new(1, 0, 0, 64),
		BackgroundColor3 = Color3.fromRGB(16, 17, 20),
		BackgroundTransparency = 0.45,
		Text = "",
		AutoButtonColor = false,
		LayoutOrder = #abas + 1,
	}, listaAbas)
	canto(botao, 18)
	anel(botao, 21, 20, 24, Color3.fromRGB(185, 185, 192))
	quadro(botao, 30, 29, 6, 6, CINZA, 0, 3)
	texto(botao, nome, 63, 0, 280, 64, 26)

	local pagina = novo("ScrollingFrame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		ScrollBarThickness = 8,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		Visible = false,
	}, painel)
	texto(pagina, tituloAba, 35, 40, 540, 30, 26, BRANCO, Enum.Font.GothamBold)
	local cartao = quadro(pagina, 36, 90, 543, 0, Color3.fromRGB(20, 22, 26), 0.14, 32)
	novo("UIStroke", { Color = Color3.fromRGB(255, 255, 255), Thickness = 1, Transparency = 0.9 }, cartao)

	local aba = { busca = string.lower(nome), botao = botao, pagina = pagina, cartao = cartao, altura = 0 }
	table.insert(abas, aba)
	listaAbas.CanvasSize = UDim2.new(0, 0, 0, #abas * 74 - 10)

	botao.Activated:Connect(function()
		tocarClique()
		selecionar(aba)
	end)
	return aba
end

-------------------- tipos de opcao --------------------
local function reservar(aba, alturaLinha, palavra)
	local y = aba.altura
	aba.altura = y + alturaLinha
	aba.cartao.Size = UDim2.new(0, 543, 0, aba.altura)
	aba.pagina.CanvasSize = UDim2.new(0, 0, 0, 120 + aba.altura)
	if y > 0 then
		quadro(aba.cartao, 0, y, 543, 2, BRANCO, 0.88)
	end
	if palavra then aba.busca = aba.busca .. " " .. string.lower(palavra) end
	return y
end

local function criarTitulo(aba, nome)
	local y = reservar(aba, 70, nome)
	local faixa = texto(aba.cartao, nome, 26, y + 18, 490, 36, 28, Color3.fromRGB(210, 165, 255),
		Enum.Font.GothamBold)
	faixa.TextXAlignment = Enum.TextXAlignment.Center
end

local function criarOpcao(aba, nome, descricao, aoMudar, corLigado, inicial)
	local y = reservar(aba, 119, nome)
	texto(aba.cartao, nome, 26, y + 24, 390, 32, 26, BRANCO, Enum.Font.GothamBold)
	texto(aba.cartao, descricao, 26, y + 64, 390, 28, 22, DESCRICAO_COR, Enum.Font.Gotham)

	local trilho = quadro(aba.cartao, 430, y + 19, 92, 42, APAGADO, 0, 21)
	local bolinha = quadro(trilho, 3, 3, 56, 36, BRANCO, 0, 18)
	local botao = botaoInvisivel(aba.cartao, 0, y, 543, 119)

	local ligado = false
	local function mostrar(v)
		ligado = v
		TweenService:Create(bolinha, TweenInfo.new(0.2), {
			Position = UDim2.new(0, ligado and 33 or 3, 0, 3),
		}):Play()
		TweenService:Create(trilho, TweenInfo.new(0.2), {
			BackgroundColor3 = ligado and (corLigado or VERDE) or APAGADO,
		}):Play()
	end
	if inicial then mostrar(true) end
	botao.Activated:Connect(function()
		mostrar(not ligado)
		tocarClique()
		if aoMudar then
			aoMudar(ligado)
		end
	end)
	return mostrar
end

local function criarAcao(aba, nome, descricao, textoBotao, aoTocar, corBotao)
	local y = reservar(aba, 119, nome)
	texto(aba.cartao, nome, 26, y + 24, 350, 32, 26, BRANCO, Enum.Font.GothamBold)
	local linhaDescricao = texto(aba.cartao, descricao, 26, y + 64, 360, 40, 21,
		DESCRICAO_COR, Enum.Font.Gotham)
	linhaDescricao.TextWrapped = true
	local botao = novo("TextButton", {
		Position = UDim2.new(0, 394, 0, y + 30),
		Size = UDim2.new(0, 128, 0, 60),
		BackgroundColor3 = corBotao or Color3.fromRGB(45, 110, 200),
		Text = textoBotao,
		TextColor3 = BRANCO,
		TextSize = 24,
		Font = Enum.Font.GothamBold,
	}, aba.cartao)
	canto(botao, 16)
	botao.Activated:Connect(function()
		tocarClique()
		aoTocar()
	end)
	return botao, linhaDescricao
end

local function criarNumero(aba, nome, ler, gravar, passo, minimo, par, aoMudar)
	local y = reservar(aba, 96, nome)
	texto(aba.cartao, nome, 26, y + 32, 230, 32, 26, BRANCO, Enum.Font.GothamBold)
	local function botaoSinal(x, sinal)
		local b = novo("TextButton", {
			Position = UDim2.new(0, x, 0, y + 18),
			Size = UDim2.new(0, 62, 0, 60),
			BackgroundColor3 = APAGADO,
			Text = sinal,
			TextColor3 = BRANCO,
			TextSize = 34,
			Font = Enum.Font.GothamBold,
		}, aba.cartao)
		canto(b, 16)
		return b
	end
	local menos = botaoSinal(260, "-")
	local campo = novo("TextBox", {
		Position = UDim2.new(0, 332, 0, y + 18),
		Size = UDim2.new(0, 118, 0, 60),
		BackgroundColor3 = Color3.fromRGB(10, 12, 15),
		Text = tostring(ler()),
		TextColor3 = BRANCO,
		TextSize = 28,
		Font = Enum.Font.GothamBold,
		ClearTextOnFocus = true,
	}, aba.cartao)
	canto(campo, 16)
	local mais = botaoSinal(460, "+")

	local function mudar(v)
		v = math.floor(v)
		if par then v = v + v % 2 end
		gravar(math.floor(math.max(v, minimo)))
		campo.Text = tostring(ler())
		if aoMudar then aoMudar() end
	end
	menos.Activated:Connect(function() tocarClique() mudar(ler() - passo) end)
	mais.Activated:Connect(function() tocarClique() mudar(ler() + passo) end)
	campo.FocusLost:Connect(function()
		local digitado = tonumber(string.match(campo.Text, "%d+"))
		if digitado and digitado < 100000 then
			mudar(digitado)
		else
			campo.Text = tostring(ler())
		end
	end)
end

-------------------- abas e opcoes --------------------
local abaBloco = criarAba("Madeira Automática", "Colocar madeira sozinho")
local abaCubo = criarAba("Casa e Letras", "Construir casa e letras")
local abaPredio = criarAba("Prédio", "Construir prédio com andares")
local abaTexturas = criarAba("Plataforma e Escada", "Construir plataforma e escada")
local abaCorredor = criarAba("Corredor", "Construir corredor")
local abaBola = criarAba("Esfera", "Construir esfera (bola)")
local abaGEF = criarAba("Jaula do GEF", "Construir jaula para o GEF")
local abaPuxar = criarAba("Pegar Itens", "Pegar itens que estão longe")
local abaCombate = criarAba("Combate", "Atacar com taco ou pé de cabra")
local abaMartelo = criarAba("Martelo Rápido", "Deixar o martelo mais rápido")
do
	local aba = criarAba("Construir no Ar", "Construir sem precisar de apoio")
	criarOpcao(aba, "Ligar modo no ar", "Constrói sem precisar de apoio.", function(v)
		ar.ligado, ar.pilha = v, 0
		aviso(v and "Modo no ar ligado" or "Modo no chão")
	end, Color3.fromRGB(60, 140, 220))
	criarNumero(aba, "Altura", function() return ar.altura end,
		function(v) ar.altura = v end, 2, 0, false)
end

criarOpcao(abaBloco, "Mostrar guia", "Bloco verde onde vai a madeira.", ligarBloco)
criarOpcao(abaBloco, "Travar guia", "A guia para de seguir a câmera.", function(v) paralisado = v end)
local mostrarColoca
ar.soltarColoca = function() mostrarColoca(false) end
mostrarColoca = criarOpcao(abaBloco, "Colocar sozinho", "Coloca madeira na guia sem parar.", function(v)
	ligarColoca(v)
	if v and not colocaLigado then mostrarColoca(false) end -- construindo: nao liga
end)
criarNumero(abaBloco, "Velocidade", function() return velocidade end,
	function(v) velocidade = v end, 1, 1, false)
criarNumero(abaBloco, "Comprimento", function() return comprimento end,
	function(v) comprimento = v end, 3, 3, false)

local function secaoObra(aba, p, nome, campos)
	local botao, info
	local function textoInfo()
		-- conta exata; em obra gigante usa a estimativa para nao travar
		local quantas = p.total()
		if quantas < 20000 then
			quantas = #p.plano(Vector3.new(0, 0, 0), Vector3.new(0, 0, -1), 0)
		end
		local t = "Usa " .. math.floor(quantas) .. " madeiras"
		if p == projetos.casa then
			t = t .. ", porta na frente"
			if p.janela then t = t .. ", com janela" end
		end
		if p == projetos.escada then
			t = t .. ", " .. math.floor(math.deg(math.atan(p.altura / p.comprimento))) .. " graus"
		end
		if p == projetos.corredor then
			t = t .. ", aberto nas pontas"
		end
		if p == projetos.bola then
			t = t .. (p.entrada and ", com porta" or ", fechada")
		end
		if p == projetos.predio then
			t = t .. ", " .. p.andares .. " andares, porta na frente"
		end
		return t
	end
	local function atualizar()
		info.Text = textoInfo()
		desenharPrevia(p)
	end
	p.atualizar = atualizar
	botao, info = criarAcao(aba, nome, textoInfo(), "Criar", function()
		if obra then
			if obra.projeto == p then obra = nil else aviso("Espere a outra terminar") end
			return
		end
		botao.Text = "Parar"
		construir(p, function() botao.Text = "Criar" end)
	end)
	criarOpcao(aba, "👁 Ver antes", "Mostra onde vai ficar.", function(v)
		p.previa = v
		if v then desenharPrevia(p) else apagarPrevia(p) end
	end, ROXO)
	criarOpcao(aba, "Criar na frente", "Desligado: cria em volta de você.", function(v)
		p.frente = v
		if p.previa then desenharPrevia(p) end
	end, Color3.fromRGB(60, 140, 220), p.frente)
	criarNumero(aba, "Distância", function() return p.frenteDist or 12 end,
		function(v) p.frenteDist = v end, 2, 0, false, function()
			if p.previa then desenharPrevia(p) end
		end)
	for _, c in ipairs(campos) do
		local nomeCampo, chave, passo, minimo, par = c[1], c[2], c[3], c[4], c[5]
		criarNumero(aba, nomeCampo, function() return p[chave] end, function(v) p[chave] = v end,
			passo, minimo, par, atualizar)
	end
end

criarTitulo(abaCubo, "CASA")
secaoObra(abaCubo, projetos.casa, "Construir casa", {
	{"Largura", "largura", 4, 8, true},
	{"Altura", "altura", 2, 8, true},
	{"Grossura", "grossura", 1, 1, false},
})

criarOpcao(abaCubo, "Piso", "Coloca chão dentro da casa.", function(v)
	projetos.casa.chao = v
	projetos.casa.atualizar()
end, nil, true)

criarOpcao(abaCubo, "Janelas", "Abre janelas nas paredes.", function(v)
	projetos.casa.janela = v
	projetos.casa.atualizar()
end, nil, true)

criarNumero(abaCubo, "Tam. janela", function() return projetos.casa.janelaLargura end,
	function(v) projetos.casa.janelaLargura = v; projetos.casa.janelaAltura = v end, 1, 2, false,
	function() projetos.casa.atualizar() end)
criarNumero(abaCubo, "Altura janela", function() return projetos.casa.janelaAlturaPe end,
	function(v) projetos.casa.janelaAlturaPe = v end, 1, 1, false,
	function() projetos.casa.atualizar() end)

do -- letra 3D (na aba Cubo)
	local e = projetos.letra
	criarTitulo(abaCubo, "LETRAS GIGANTES")
	local y = reservar(abaCubo, 119, "Letra")
	texto(abaCubo.cartao, "Escreva aqui", 26, y + 44, 200, 32, 26, BRANCO, Enum.Font.GothamBold)
	local campo = novo("TextBox", {
		Name = "CampoLetra",
		Position = UDim2.new(0, 232, 0, y + 30),
		Size = UDim2.new(0, 290, 0, 60),
		BackgroundColor3 = Color3.fromRGB(10, 12, 15),
		Text = e.texto,
		PlaceholderText = "Ex: P",
		TextColor3 = BRANCO,
		TextSize = 30,
		Font = Enum.Font.GothamBold,
		ClearTextOnFocus = false,
	}, abaCubo.cartao)
	canto(campo, 16)
	campo.FocusLost:Connect(function()
		e.texto = string.sub(campo.Text, 1, 40)
		campo.Text = e.texto
		e.atualizar()
	end)
	secaoObra(abaCubo, e, "Construir letras", {
		{"Tamanho", "tamanho", 1, 2, false},
		{"Grossura", "fundura", 1, 1, false},
	})
end

do -- jaula
	local e = projetos.gef
	secaoObra(abaGEF, e, "Construir jaula", {
		{"Largura", "largura", 4, 8, true},
		{"Altura", "altura", 2, 6, true},
		{"Espaço barras", "espaco", 1, 0, false},
		{"Grossura", "grossura", 1, 1, false},
	})
	criarOpcao(abaGEF, "Tirar teto", "Jaula aberta em cima.", function(v)
		e.teto = not v
		e.atualizar()
	end)
	criarOpcao(abaGEF, "Piso", "Coloca chão na jaula.", function(v)
		e.chao = v
		e.atualizar()
	end)
end

do -- predio
	local e = projetos.predio
	secaoObra(abaPredio, e, "Construir prédio", {
		{"Andares", "andares", 1, 1, false},
		{"Largura", "largura", 4, 16, true},
		{"Comprimento", "comprimento", 4, 20, true},
		{"Alt. do andar", "altura", 2, 8, true},
		{"Larg. escada", "rampa", 2, 2, true},
		{"Grossura", "grossura", 1, 1, false},
	})
	criarOpcao(abaPredio, "Janelas", "Abre janelas em todos os andares.", function(v)
		e.janela = v
		e.atualizar()
	end, nil, true)
	criarOpcao(abaPredio, "Piso", "Coloca chão no térreo.", function(v)
		e.chao = v
		e.atualizar()
	end, nil, true)
end

criarTitulo(abaTexturas, "PLATAFORMA")
secaoObra(abaTexturas, projetos.plataforma, "Construir plataforma", {
	{"Largura", "largura", 2, 4, true},
	{"Camadas", "camadas", 1, 1, false},
})

criarTitulo(abaTexturas, "ESCADA LISA")
secaoObra(abaTexturas, projetos.escada, "Construir escada", {
	{"Largura", "largura", 2, 2, true},
	{"Altura", "altura", 2, 2, true},
	{"Comprimento", "comprimento", 4, 4, true},
	{"Camadas", "camadas", 1, 1, false},
})

-- ---- ABA CORREDOR ----
secaoObra(abaCorredor, projetos.corredor, "Construir corredor", {
	{"Largura", "largura", 2, 4, true},
	{"Altura", "altura", 2, 4, true},
	{"Comprimento", "comprimento", 4, 4, true},
	{"Grossura", "grossura", 1, 1, false},
	{"Camadas piso", "chao", 1, 0, false},
})
criarOpcao(abaCorredor, "Teto", "Coloca teto no corredor.", function(v)
	projetos.corredor.teto = v
	projetos.corredor.atualizar()
end, nil, true)

-- ---- ABA BOLA ----
criarOpcao(abaBola, "Esfera lisa", "Desligado: faz em degraus.", function(v)
	projetos.bola.lisa = v
	if projetos.bola.atualizar then projetos.bola.atualizar() end
end, nil, true)
criarOpcao(abaBola, "Porta", "Desligado: esfera fechada.", function(v)
	projetos.bola.entrada = v
	if projetos.bola.atualizar then projetos.bola.atualizar() end
end, nil, true)
secaoObra(abaBola, projetos.bola, "Construir esfera", {
	{"Raio", "raio", 2, 4, true},
	{"Grossura", "grossura", 1, 1, false},
})
criarNumero(abaBola, "Larg. porta", function() return projetos.bola.entradaLargura end,
	function(v) projetos.bola.entradaLargura = math.max(2, v) end, 1, 2, false,
	function() projetos.bola.atualizar() end)
criarNumero(abaBola, "Altura porta", function() return projetos.bola.entradaAltura end,
	function(v) projetos.bola.entradaAltura = math.max(4, v) end, 1, 
