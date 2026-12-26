local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local camera = workspace.CurrentCamera

local ADMS = {}

if #ADMS > 0 and not table.find(ADMS, player.UserId) then
	return
end

local TITULO = "HUB 7W7"
local SUBTITULO = "by nicole"

local ID_BOTAO = 6506631682
local ID_ABRIR_FECHAR = 109528367343708
local ID_OPCAO = 13037418280
local IDS_MORTE = {
	98678801804644,
	125687103894723
}

local TEMPO_ABRIR = 1
local TEMPO_FECHAR = 0.2

local L, A = 515, 427

local function imagem(id)
	return "rbxthumb://type=Asset&id=" .. id .. "&w=420&h=420"
end

local function criarSom(id)
	local som = Instance.new("Sound")
	som.Name = "SomHub7W7"
	som.SoundId = "rbxassetid://" .. id
	som.Volume = 1
	som.Parent = SoundService

	return som
end

for _, obj in ipairs(SoundService:GetChildren()) do
	if obj.Name == "SomHub7W7" then
		obj:Destroy()
	end
end

local somAbrirFechar = criarSom(ID_ABRIR_FECHAR)
local somOpcao = criarSom(ID_OPCAO)
local sonsMorte = {}

for _, id in ipairs(IDS_MORTE) do
	table.insert(sonsMorte, criarSom(id))
end

for _, nome in ipairs({"HubInterface", "HubEsp"}) do
	local antiga = playerGui:FindFirstChild(nome)

	if antiga then
		antiga:Destroy()
	end
end

local function novo(classe, props, pai)
	local objeto = Instance.new(classe)

	for propriedade, valor in pairs(props) do
		objeto[propriedade] = valor
	end

	objeto.Parent = pai
	return objeto
end

local function canto(objeto, raio)
	novo("UICorner", {
		CornerRadius = UDim.new(0, raio)
	}, objeto)
end

local function borda(objeto, cor, espessura)
	return novo("UIStroke", {
		Color = cor,
		Thickness = espessura,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	}, objeto)
end

local function caixa(pai, x, y, largura, altura, cor, transparencia, raio)
	local frame = novo("Frame", {
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(largura, altura),
		BackgroundColor3 = cor,
		BackgroundTransparency = transparencia,
		BorderSizePixel = 0
	}, pai)

	if raio then
		canto(frame, raio)
	end

	return frame
end

local function texto(pai, conteudo, x, y, largura, altura, tamanho, cor, fonte)
	return novo("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(largura, altura),
		Text = conteudo,
		TextSize = tamanho,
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
local abaAtivaCor = Color3.fromRGB(60, 60, 63)
local abaInativaCor = Color3.fromRGB(40, 40, 43)

local gui = novo("ScreenGui", {
	Name = "HubInterface",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 20,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, playerGui)

local janela = novo("CanvasGroup", {
	AnchorPoint = Vector2.new(0.5, 0),
	Size = UDim2.fromOffset(L, A),
	BackgroundColor3 = escuro,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	Active = true
}, gui)

canto(janela, 14)

local conteudo = novo("Frame", {
	Size = UDim2.fromOffset(L, A),
	BackgroundTransparency = 1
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

local function botaoTopo(x, rotulo, tamanho)
	return novo("TextButton", {
		Position = UDim2.fromOffset(x - 16, 7),
		Size = UDim2.fromOffset(32, 32),
		BackgroundTransparency = 1,
		Text = rotulo,
		TextSize = tamanho,
		TextColor3 = cinza,
		Font = Enum.Font.GothamMedium
	}, topo)
end

local minimizar = botaoTopo(412, "—", 14)
local maximizar = botaoTopo(452, "", 14)
local fechar = botaoTopo(492, "×", 24)

local quadradinho = caixa(maximizar, 10, 10, 12, 12, branco, 1, 3)
borda(quadradinho, cinza, 1.5)

-- Divisor lateral e área principal
caixa(conteudo, 193, 50, 2, 315, Color3.fromRGB(90, 90, 92), 0.3, 1)

local painelDireito = caixa(
	conteudo,
	202,
	46,
	307,
	375,
	Color3.fromRGB(45, 45, 48),
	0.5,
	10
)

local tituloPainel = texto(painelDireito, "Combate", 17, 12, 270, 20, 13, branco, Enum.Font.GothamBold)

-- Sistema de abas e páginas
local abas = {}
local paginas = {}
local abaAtual = nil

local function criarPagina(nome, yPos)
	local btn = novo("TextButton", {
		Position = UDim2.fromOffset(6, yPos),
		Size = UDim2.fromOffset(181, 33),
		BackgroundColor3 = abaInativaCor,
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = ""
	}, conteudo)

	canto(btn, 8)
	texto(btn, nome, 38, 0, 130, 33, 13, branco, Enum.Font.GothamMedium)

	local ic = caixa(btn, 12, 9, 15, 15, branco, 1, 4)
	borda(ic, branco, 1.2)
	caixa(ic, 5, 5, 5, 5, branco, 0, 3)

	local scroll = novo("ScrollingFrame", {
		Position = UDim2.fromOffset(14, 38),
		Size = UDim2.fromOffset(279, 325),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 4,
		CanvasSize = UDim2.fromOffset(0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Visible = false
	}, painelDireito)

	local lista = novo("UIListLayout", {
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder
	}, scroll)

	novo("UIPadding", {
		PaddingTop = UDim.new(0, 2),
		PaddingBottom = UDim.new(0, 8),
		PaddingRight = UDim.new(0, 4)
	}, scroll)

	table.insert(abas, { nome = nome, botao = btn, pagina = scroll })
	paginas[nome] = scroll

	btn.Activated:Connect(function()
		SoundService:PlayLocalSound(somOpcao)
		abaAtual = nome
		tituloPainel.Text = nome

		for _, item in ipairs(abas) do
			local ativa = (item.nome == nome)
			item.pagina.Visible = ativa
			item.botao.BackgroundColor3 = ativa and abaAtivaCor or abaInativaCor
		end
	end)

	return scroll
end

local pagCombate = criarPagina("Combate", 50)
local pagNPCs = criarPagina("NPCs", 89)
local pagJogadorMundo = criarPagina("Jogador & Mundo", 128)

-- Selecionar primeira aba por padrão
abaAtual = "Combate"
pagCombate.Visible = true
abas[1].botao.BackgroundColor3 = abaAtivaCor

-- Construtores de cartões (Toggle e Ação)
local function criarCartaoToggle(pagina, tituloOpcao, descricao, callback)
	local cartao = caixa(
		pagina,
		0,
		0,
		273,
		62,
		Color3.fromRGB(62, 62, 65),
		0.3,
		14
	)

	texto(cartao, tituloOpcao, 13, 12, 190, 18, 13, branco, Enum.Font.GothamBold)
	texto(cartao, descricao, 13, 33, 245, 15, 11, cinza, Enum.Font.GothamMedium)

	local chave = novo("TextButton", {
		Position = UDim2.fromOffset(215, 11),
		Size = UDim2.fromOffset(46, 22),
		BackgroundColor3 = botaoCinza,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = ""
	}, cartao)

	canto(chave, 11)

	local bolinha = caixa(chave, 2, 2, 18, 18, branco, 0, 9)
	local ligado = false

	chave.Activated:Connect(function()
		ligado = not ligado
		SoundService:PlayLocalSound(somOpcao)

		TweenService:Create(chave, TweenInfo.new(0.15), {
			BackgroundColor3 = ligado and botaoVerde or botaoCinza
		}):Play()

		TweenService:Create(bolinha, TweenInfo.new(0.15), {
			Position = UDim2.fromOffset(ligado and 26 or 2, 2)
		}):Play()

		callback(ligado)
	end)
end

local function criarCartaoAcao(pagina, tituloOpcao, descricao, textoBotao, corBotao, callback)
	local cartao = caixa(
		pagina,
		0,
		0,
		273,
		62,
		Color3.fromRGB(62, 62, 65),
		0.3,
		14
	)

	texto(cartao, tituloOpcao, 13, 12, 175, 18, 13, branco, Enum.Font.GothamBold)
	texto(cartao, descricao, 13, 33, 175, 15, 11, cinza, Enum.Font.GothamMedium)

	local acaoBtn = novo("TextButton", {
		Position = UDim2.fromOffset(193, 16),
		Size = UDim2.fromOffset(68, 30),
		BackgroundColor3 = corBotao or Color3.fromRGB(0, 120, 215),
		BorderSizePixel = 0,
		Text = textoBotao or "Executar",
		TextSize = 11,
		TextColor3 = branco,
		Font = Enum.Font.GothamBold
	}, cartao)

	canto(acaoBtn, 8)

	acaoBtn.Activated:Connect(function()
		SoundService:PlayLocalSound(somOpcao)
		callback()
	end)
end

-----------------------------------------------------------
-- ABA 1: COMBATE
-----------------------------------------------------------
local killAuraConexao = nil
local alcanceRaio = 150
local ultimoAtaque = 0

criarCartaoToggle(
	pagCombate,
	"Kill Aura",
	"Ataca NPCs próximos com a Tool equipada.",
	function(active)
		if active then
			killAuraConexao = RunService.RenderStepped:Connect(function()
				local character = player.Character
				if character and character:FindFirstChild("HumanoidRootPart") then
					local hrp = character.HumanoidRootPart
					local tool = character:FindFirstChildOfClass("Tool")

					if tool then
						tool.Enabled = true

						if tick() - ultimoAtaque >= 0.08 then
							ultimoAtaque = tick()

							for _, model in pairs(workspace:GetChildren()) do
								if model:IsA("Model") and not Players:GetPlayerFromCharacter(model) then
									local humanoid = model:FindFirstChildOfClass("Humanoid")
									if humanoid and humanoid.Health > 0 then
										local targetPart = model:FindFirstChild("HumanoidRootPart")
											or model:FindFirstChild("Head")
											or model:FindFirstChild("Torso")
											or model.PrimaryPart

										if targetPart then
											local distancia = (hrp.Position - targetPart.Position).Magnitude
											if distancia <= alcanceRaio then
												tool:Activate()

												for _, toolPart in pairs(tool:GetDescendants()) do
													if toolPart:IsA("BasePart") and firetouchinterest then
														firetouchinterest(toolPart, targetPart, 0)
														task.spawn(function()
															task.wait(0.02)
															if toolPart and targetPart then
																firetouchinterest(toolPart, targetPart, 1)
															end
														end)
													end
												end

												for _, child in pairs(tool:GetDescendants()) do
													if child:IsA("RemoteEvent") then
														child:FireServer(targetPart, humanoid)
														child:FireServer(humanoid)
													end
												end
											end
										end
									end
								end
							end
						end
					end
				end
			end)
		else
			if killAuraConexao then
				killAuraConexao:Disconnect()
				killAuraConexao = nil
			end
		end
	end
)

local reachInvisivelConexao = nil
local alcanceHitbox = 100

criarCartaoToggle(
	pagCombate,
	"Hitbox Invisível (Reach)",
	"Expande o alcance da arma equipada.",
	function(active)
		if active then
			reachInvisivelConexao = RunService.RenderStepped:Connect(function()
				local character = player.Character
				if not character then return end

				local tool = character:FindFirstChildOfClass("Tool")
				if tool then
					local handle = tool:FindFirstChild("Handle") or tool:FindFirstChildWhichIsA("BasePart")
					if handle then
						local invisibleHitbox = handle:FindFirstChild("InvisibleReachPart")
						if not invisibleHitbox then
							invisibleHitbox = Instance.new("Part")
							invisibleHitbox.Name = "InvisibleReachPart"
							invisibleHitbox.Size = Vector3.new(alcanceHitbox, alcanceHitbox, alcanceHitbox)
							invisibleHitbox.Transparency = 1
							invisibleHitbox.CanCollide = false
							invisibleHitbox.Massless = true
							invisibleHitbox.Parent = handle

							local weld = Instance.new("WeldConstraint")
							weld.Part0 = handle
							weld.Part1 = invisibleHitbox
							weld.Parent = invisibleHitbox
						else
							invisibleHitbox.Size = Vector3.new(alcanceHitbox, alcanceHitbox, alcanceHitbox)
						end
					end
				end
			end)
		else
			if reachInvisivelConexao then
				reachInvisivelConexao:Disconnect()
				reachInvisivelConexao = nil
			end
			local character = player.Character
			if character then
				local tool = character:FindFirstChildOfClass("Tool")
				if tool then
					local handle = tool:FindFirstChild("Handle") or tool:FindFirstChildWhichIsA("BasePart")
					if handle and handle:FindFirstChild("InvisibleReachPart") then
						handle.InvisibleReachPart:Destroy()
					end
				end
			end
		end
	end
)

-----------------------------------------------------------
-- ABA 2: NPCS
-----------------------------------------------------------
local congelarAtivo = false

criarCartaoToggle(
	pagNPCs,
	"Paralisar NPC",
	"Ancora ou libera NPCs e o Rake no mapa.",
	function(active)
		congelarAtivo = active
		if congelarAtivo then
			task.spawn(function()
				while congelarAtivo do
					for _, model in pairs(workspace:GetChildren()) do
						if model:IsA("Model") and not Players:GetPlayerFromCharacter(model) then
							if model.Name == "Rake" or model.Name == "The Rake" or model:FindFirstChildOfClass("Humanoid") then
								for _, part in pairs(model:GetChildren()) do
									if part:IsA("BasePart") then
										part.Anchored = true
									end
								end
							end
						end
					end
					task.wait(0.1)
				end
			end)
		else
			for _, model in pairs(workspace:GetChildren()) do
				if model:IsA("Model") and not Players:GetPlayerFromCharacter(model) then
					if model.Name == "Rake" or model.Name == "The Rake" or model:FindFirstChildOfClass("Humanoid") then
						for _, part in pairs(model:GetChildren()) do
							if part:IsA("BasePart") then
								part.Anchored = false
							end
						end
					end
				end
			end
		end
	end
)

local espConexao = nil

criarCartaoToggle(
	pagNPCs,
	"Ver Nome do NPC (ESP)",
	"Mostra nome e HP acima dos NPCs.",
	function(active)
		if active then
			espConexao = RunService.RenderStepped:Connect(function()
				for _, model in pairs(workspace:GetChildren()) do
					if model:IsA("Model") and not Players:GetPlayerFromCharacter(model) then
						local humanoid = model:FindFirstChildOfClass("Humanoid")
						local targetPart = model:FindFirstChild("Head") or model.PrimaryPart

						if humanoid and targetPart then
							local espGui = targetPart:FindFirstChild("NPCNameESP")
							if not espGui then
								espGui = Instance.new("BillboardGui")
								espGui.Name = "NPCNameESP"
								espGui.Adornee = targetPart
								espGui.Size = UDim2.new(0, 150, 0, 40)
								espGui.StudsOffset = Vector3.new(0, 3, 0)
								espGui.AlwaysOnTop = true
								espGui.Parent = targetPart

								local textLabel = Instance.new("TextLabel")
								textLabel.Name = "NameLabel"
								textLabel.Size = UDim2.new(1, 0, 1, 0)
								textLabel.BackgroundTransparency = 1
								textLabel.TextColor3 = Color3.fromRGB(255, 50, 50)
								textLabel.TextScaled = true
								textLabel.Font = Enum.Font.SourceSansBold
								textLabel.TextStrokeTransparency = 0
								textLabel.Parent = espGui
							end

							local label = espGui:FindFirstChild("NameLabel")
							if label then
								label.Text = model.Name .. " | HP: " .. math.floor(humanoid.Health)
							end
						end
					end
				end
			end)
		else
			if espConexao then
				espConexao:Disconnect()
				espConexao = nil
			end
			for _, model in pairs(workspace:GetChildren()) do
				if model:IsA("Model") then
					local targetPart = model:FindFirstChild("Head") or model.PrimaryPart
					if targetPart and targetPart:FindFirstChild("NPCNameESP") then
						targetPart.NPCNameESP:Destroy()
					end
				end
			end
		end
	end
)

criarCartaoAcao(
	pagNPCs,
	"Teleportar atrás do Rake",
	"Vai para 5 studs atrás do alvo Rake.",
	"TP Rake",
	Color3.fromRGB(180, 50, 50),
	function()
		local character = player.Character
		if not (character and character:FindFirstChild("HumanoidRootPart")) then return end

		local targetRake = nil
		for _, model in pairs(workspace:GetChildren()) do
			if model:IsA("Model") and not Players:GetPlayerFromCharacter(model) then
				local nameLower = model.Name:lower()
				if nameLower:find("rake") then
					targetRake = model
					break
				end
			end
		end

		if targetRake then
			local targetHRP = targetRake:FindFirstChild("HumanoidRootPart")
				or targetRake:FindFirstChild("Torso")
				or targetRake:FindFirstChild("Head")
				or targetRake.PrimaryPart

			if targetHRP then
				character.HumanoidRootPart.CFrame = targetHRP.CFrame * CFrame.new(0, 0, 5)
			end
		end
	end
)

-----------------------------------------------------------
-- ABA 3: JOGADOR & MUNDO
-----------------------------------------------------------
local staminaConexao = nil

criarCartaoToggle(
	pagJogadorMundo,
	"Stamina Infinita",
	"Mantém stamina, energia ou sprint em 100.",
	function(active)
		if active then
			staminaConexao = RunService.Heartbeat:Connect(function()
				local character = player.Character
				if character then
					for _, child in pairs(character:GetDescendants()) do
						if child:IsA("NumberValue") or child:IsA("IntValue") then
							local n = child.Name:lower()
							if n:find("stamina") or n:find("energy") or n:find("sprint") then
								child.Value = 100
							end
						end
					end

					for attr, _ in pairs(character:GetAttributes()) do
						if attr:lower():find("stamina") or attr:lower():find("energy") then
							character:SetAttribute(attr, 100)
						end
					end
				end

				local pGui = player:FindFirstChild("PlayerGui")
				if pGui then
					for _, child in pairs(pGui:GetDescendants()) do
						if child:IsA("NumberValue") or child:IsA("IntValue") then
							local n = child.Name:lower()
							if n:find("stamina") or n:find("energy") or n:find("sprint") then
								child.Value = 100
							end
						end
					end
				end
			end)
		else
			if staminaConexao then
				staminaConexao:Disconnect()
				staminaConexao = nil
			end
		end
	end
)

local noFogConexao = nil

criarCartaoToggle(
	pagJogadorMundo,
	"Remover Nevoeiro",
	"Limpa névoa, sombras globais e efeitos.",
	function(active)
		if active then
			noFogConexao = RunService.RenderStepped:Connect(function()
				Lighting.FogEnd = 9e9
				Lighting.FogStart = 0
				Lighting.GlobalShadows = false
				Lighting.ClockTime = 14

				for _, child in pairs(Lighting:GetChildren()) do
					if child:IsA("Atmosphere") or child:IsA("Sky") or child:IsA("PostEffect") then
						child.Enabled = false
					end
				end
			end)
		else
			if noFogConexao then
				noFogConexao:Disconnect()
				noFogConexao = nil
			end
			Lighting.FogEnd = 1000
			Lighting.GlobalShadows = true
			for _, child in pairs(Lighting:GetChildren()) do
				if child:IsA("Atmosphere") or child:IsA("Sky") or child:IsA("PostEffect") then
					child.Enabled = true
				end
			end
		end
	end
)

criarCartaoAcao(
	pagJogadorMundo,
	"Duplicar Item Equipado",
	"Clona a Tool na mão para a Backpack.",
	"Duplicar",
	Color3.fromRGB(0, 140, 200),
	function()
		local character = player.Character
		local backpack = player:FindFirstChildOfClass("Backpack")

		if character and backpack then
			local currentTool = character:FindFirstChildOfClass("Tool")
			if currentTool then
				local clonedTool = currentTool:Clone()
				clonedTool.Parent = backpack

				task.spawn(function()
					for _, desc in pairs(clonedTool:GetDescendants()) do
						if desc:IsA("LocalScript") then
							desc.Disabled = true
							task.wait(0.05)
							desc.Disabled = false
						end
					end
				end)
			end
		end
	end
)

-- Rodapé com avatar e nome do jogador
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

-- Botão flutuante para abrir/fechar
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
local aberto = true
local escalaBase = 1

local tweenEscala
local tweenAlpha

local function ajustar()
	local tela = camera.ViewportSize
	local base = math.min(tela.Y * 0.79 / A, tela.X * 0.6 / L)

	if grande then
		base = math.min(tela.Y * 0.95 / A, tela.X * 0.9 / L)
	end

	escalaBase = base
	escala.Scale = base
	janela.Position = UDim2.new(0.5, 0, 0.5, -A * base / 2)
end

ajustar()

camera:GetPropertyChangedSignal("ViewportSize"):Connect(ajustar)

local function tocarAbrirFechar()
	if not somAbrirFechar.IsPlaying then
		somAbrirFechar:Play()
	end
end

local function mudarJanela(abrirAgora)
	aberto = abrirAgora
	tocarAbrirFechar()

	if tweenEscala then
		tweenEscala:Cancel()
	end

	if tweenAlpha then
		tweenAlpha:Cancel()
	end

	if aberto then
		if not janela.Visible then
			janela.GroupTransparency = 1
			escala.Scale = escalaBase * 0.8
			janela.Visible = true
		end

		local info = TweenInfo.new(
			TEMPO_ABRIR,
			Enum.EasingStyle.Quad,
			Enum.EasingDirection.Out
		)

		tweenEscala = TweenService:Create(escala, info, {
			Scale = escalaBase
		})

		tweenAlpha = TweenService:Create(janela, info, {
			GroupTransparency = 0
		})
	else
		local info = TweenInfo.new(
			TEMPO_FECHAR,
			Enum.EasingStyle.Quad,
			Enum.EasingDirection.In
		)

		tweenEscala = TweenService:Create(escala, info, {
			Scale = escalaBase * 0.8
		})

		tweenAlpha = TweenService:Create(janela, info, {
			GroupTransparency = 1
		})

		tweenAlpha.Completed:Connect(function(estado)
			if estado == Enum.PlaybackState.Completed and not aberto then
				janela.Visible = false
			end
		end)
	end

	tweenEscala:Play()
	tweenAlpha:Play()
end

fechar.Activated:Connect(function()
	mudarJanela(false)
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

local function ehToque(input)
	return input.UserInputType == Enum.UserInputType.Touch
		or input.UserInputType == Enum.UserInputType.MouseButton1
end

local function arrastavel(pegador, alvo, aoClicar)
	local toque
	local inicio
	local posInicial
	local moveu

	pegador.InputBegan:Connect(function(input)
		if ehToque(input) then
			toque = input
			inicio = input.Position
			posInicial = alvo.Position
			moveu = false
		end
	end)

	UIS.InputChanged:Connect(function(input)
		if not toque then
			return
		end

		if input == toque or input.UserInputType == Enum.UserInputType.MouseMovement then
			local d = input.Position - inicio

			if d.Magnitude > 8 then
				moveu = true
			end

			if moveu then
				alvo.Position = UDim2.new(
					posInicial.X.Scale,
					posInicial.X.Offset + d.X,
					posInicial.Y.Scale,
					posInicial.Y.Offset + d.Y
				)
			end
		end
	end)

	UIS.InputEnded:Connect(function(input)
		if not toque then
			return
		end

		if input == toque or input.UserInputType == Enum.UserInputType.MouseButton1 then
			toque = nil

			if not moveu and aoClicar then
				aoClicar()
			end
		end
	end)
end

arrastavel(topo, janela)
arrastavel(abrir, abrir, function()
	mudarJanela(not aberto)
end)

local function prepararPersonagem(personagem)
	local humanoid = personagem:WaitForChild("Humanoid", 10)

	if not humanoid then
		return
	end

	humanoid.Died:Connect(function()
		SoundService:PlayLocalSound(
			sonsMorte[math.random(1, #sonsMorte)]
		)
	end)
end

if player.Character then
	task.spawn(prepararPersonagem, player.Character)
end

player.CharacterAdded:Connect(prepararPersonagem)
