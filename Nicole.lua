local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local VirtualInputManager = game:GetService("VirtualInputManager")

local jogador = Players.LocalPlayer
local playerGui = jogador:WaitForChild("PlayerGui")

pcall(function()
	RunService:UnbindFromRenderStep("TesteReduxLoop")
end)

for _, nome in ipairs({ "TesteReduxGui", "AutoPlayer", "AutoPlayer_Final_V6" }) do
	local antigo = playerGui:FindFirstChild(nome)
	if antigo then
		antigo:Destroy()
	end
end

jogador:SetAttribute("FC", false)

local CONFIG = {
	IdDedoBase = 10,
	DuracaoToque = 0.045,
	AlturaToque = 0.6,
	DeslocamentoToque = Vector2.new(0, 0),
	Latencia = 1.0,
	JanelaAtraso = 0.5,
	HoldMax = 15,
	JanelaDuploToque = 0.5,
	NomeEvento = "AutoAcerto",
}

local CORES = {
	fundo = Color3.fromRGB(255, 150, 195),
	linha = Color3.fromRGB(125, 40, 85),
	caixa = Color3.fromRGB(90, 25, 60),
	texto = Color3.fromRGB(255, 255, 255),
	off = Color3.fromRGB(130, 80, 105),
	on = Color3.fromRGB(255, 110, 170),
	destaque = Color3.fromRGB(255, 105, 165),
	borda = Color3.fromRGB(255, 205, 228),
	verde = Color3.fromRGB(120, 235, 160),
}

local estado = {
	ligado = false,
	lado = "esq",
	ajusteMs = 0,
	precisaoMs = 0,
	perfeito = false,
	fc = false,
}

local function criar(classe, props, pai)
	local instancia = Instance.new(classe)
	for chave, valor in pairs(props) do
		instancia[chave] = valor
	end
	instancia.Parent = pai
	return instancia
end

local function cantos(instancia, raio)
	criar("UICorner", { CornerRadius = UDim.new(0, raio) }, instancia)
end

local gui = criar("ScreenGui", {
	Name = "TesteReduxGui",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 999,
}, playerGui)

local som = criar("Sound", {
	Name = "SomCliqueRedux",
	SoundId = "rbxassetid://17779566040",
	Volume = 1,
}, gui)

local function tocarSom()
	pcall(function()
		som.TimePosition = 0
		som:Play()
	end)
end

local abrir = criar("TextButton", {
	Size = UDim2.new(0, 46, 0, 46),
	Position = UDim2.new(0, 15, 0, 70),
	BackgroundColor3 = CORES.fundo,
	BackgroundTransparency = 0.25,
	Text = "R",
	TextColor3 = CORES.texto,
	Font = Enum.Font.GothamBlack,
	TextSize = 22,
	AutoButtonColor = false,
}, gui)
cantos(abrir, 23)
local bordaR = criar("UIStroke", { Color = CORES.borda, Thickness = 2, Transparency = 0.1 }, abrir)
criar("UIGradient", {
	Color = ColorSequence.new(Color3.fromRGB(255, 190, 220), Color3.fromRGB(235, 110, 175)),
	Rotation = 90,
}, abrir)
local escalaR = criar("UIScale", { Scale = 1 }, abrir)

local painel = criar("Frame", {
	Size = UDim2.new(0, 580, 0, 330),
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	BackgroundColor3 = CORES.fundo,
	BackgroundTransparency = 0.3,
	BorderSizePixel = 0,
	Visible = false,
}, gui)
cantos(painel, 18)
criar("UIStroke", { Color = CORES.borda, Thickness = 2.5, Transparency = 0.15 }, painel)
criar("UIGradient", {
	Color = ColorSequence.new(Color3.fromRGB(255, 185, 215), Color3.fromRGB(225, 120, 185)),
	Rotation = 125,
}, painel)
local escalaPainel = criar("UIScale", { Scale = 0 }, painel)

local fundo = criar("ImageLabel", {
	Name = "Fundo",
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	Image = "rbxassetid://120550618454961",
	ImageTransparency = 0.3,
	ScaleType = Enum.ScaleType.Crop,
	ZIndex = 0,
}, painel)
cantos(fundo, 18)

local barraTitulo = criar("Frame", {
	Size = UDim2.new(1, 0, 0, 44),
	BackgroundColor3 = CORES.caixa,
	BackgroundTransparency = 0.3,
	BorderSizePixel = 0,
}, painel)
cantos(barraTitulo, 18)
criar("Frame", {
	Size = UDim2.new(1, 0, 0, 14),
	Position = UDim2.new(0, 0, 1, -14),
	BackgroundColor3 = CORES.caixa,
	BackgroundTransparency = 0.3,
	BorderSizePixel = 0,
}, barraTitulo)

criar("TextLabel", {
	Size = UDim2.new(0, 200, 0, 24),
	Position = UDim2.new(0, 16, 0, 3),
	BackgroundTransparency = 1,
	Text = "♡ Teste redux",
	TextColor3 = CORES.texto,
	TextStrokeTransparency = 0.7,
	Font = Enum.Font.GothamBlack,
	TextSize = 19,
	TextXAlignment = Enum.TextXAlignment.Left,
}, barraTitulo)

criar("TextLabel", {
	Size = UDim2.new(0, 220, 0, 14),
	Position = UDim2.new(0, 17, 0, 25),
	BackgroundTransparency = 1,
	Text = "touch autoplay • versão rosa",
	TextColor3 = Color3.fromRGB(255, 215, 232),
	Font = Enum.Font.Gotham,
	TextSize = 11,
	TextXAlignment = Enum.TextXAlignment.Left,
}, barraTitulo)

local statusPilula = criar("Frame", {
	Size = UDim2.new(0, 80, 0, 24),
	Position = UDim2.new(1, -128, 0.5, -12),
	BackgroundColor3 = CORES.caixa,
	BackgroundTransparency = 0.2,
	BorderSizePixel = 0,
}, barraTitulo)
cantos(statusPilula, 12)

local statusPonto = criar("Frame", {
	Size = UDim2.new(0, 10, 0, 10),
	Position = UDim2.new(0, 10, 0.5, -5),
	BackgroundColor3 = CORES.off,
	BorderSizePixel = 0,
}, statusPilula)
cantos(statusPonto, 5)

local statusTexto = criar("TextLabel", {
	Size = UDim2.new(1, -28, 1, 0),
	Position = UDim2.new(0, 26, 0, 0),
	BackgroundTransparency = 1,
	Text = "OFF",
	TextColor3 = CORES.texto,
	Font = Enum.Font.GothamBold,
	TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Left,
}, statusPilula)

local btnX = criar("TextButton", {
	Size = UDim2.new(0, 28, 0, 28),
	Position = UDim2.new(1, -38, 0.5, -14),
	BackgroundColor3 = CORES.destaque,
	BackgroundTransparency = 0.15,
	Text = "✕",
	TextColor3 = CORES.texto,
	Font = Enum.Font.GothamBold,
	TextSize = 14,
	AutoButtonColor = false,
}, barraTitulo)
cantos(btnX, 14)

local colunaAbas = criar("Frame", {
	Size = UDim2.new(0, 150, 1, -44),
	Position = UDim2.new(0, 0, 0, 44),
	BackgroundColor3 = CORES.caixa,
	BackgroundTransparency = 0.5,
	BorderSizePixel = 0,
}, painel)
criar("UIPadding", {
	PaddingTop = UDim.new(0, 12),
	PaddingBottom = UDim.new(0, 12),
	PaddingLeft = UDim.new(0, 10),
	PaddingRight = UDim.new(0, 10),
}, colunaAbas)
criar("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, colunaAbas)

local areaConteudo = criar("Frame", {
	Size = UDim2.new(1, -150, 1, -44),
	Position = UDim2.new(0, 150, 0, 44),
	BackgroundTransparency = 1,
}, painel)

local abasBtn, paginas = {}, {}
for i, nome in ipairs({ "🎵  Auto", "⚙️  Ajustes", "👻  Engana invisível" }) do
	local botaoAba = criar("TextButton", {
		Size = UDim2.new(1, 0, 0, 46),
		BackgroundColor3 = CORES.linha,
		BackgroundTransparency = 0.45,
		Text = nome,
		TextColor3 = CORES.texto,
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		TextWrapped = true,
		AutoButtonColor = false,
		LayoutOrder = i,
	}, colunaAbas)
	cantos(botaoAba, 12)
	criar("UIStroke", { Color = CORES.borda, Thickness = 1, Transparency = 0.7 }, botaoAba)
	abasBtn[i] = botaoAba

	local pagina = criar("Frame", {
		Size = UDim2.new(1, -24, 1, -24),
		Position = UDim2.new(0, 12, 0, 12),
		BackgroundTransparency = 1,
		Visible = false,
	}, areaConteudo)
	criar("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, pagina)
	paginas[i] = pagina
end

local pagAuto, pagAjustes, pagInvisivel = paginas[1], paginas[2], paginas[3]

local function linha(pagina, ordem, altura)
	local frame = criar("Frame", {
		Size = UDim2.new(1, 0, 0, altura),
		BackgroundColor3 = CORES.caixa,
		BackgroundTransparency = 0.4,
		BorderSizePixel = 0,
		LayoutOrder = ordem,
	}, pagina)
	cantos(frame, 12)
	criar("UIStroke", { Color = CORES.borda, Thickness = 1, Transparency = 0.7 }, frame)
	return frame
end

local function rotulo(pai, texto)
	return criar("TextLabel", {
		Size = UDim2.new(0.45, -10, 1, 0),
		Position = UDim2.new(0, 14, 0, 0),
		BackgroundTransparency = 1,
		Text = texto,
		TextColor3 = CORES.texto,
		Font = Enum.Font.GothamBold,
		TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, pai)
end

local function criarInterruptor(pai)
	local trilho = criar("TextButton", {
		Size = UDim2.new(0, 58, 0, 30),
		Position = UDim2.new(1, -72, 0.5, -15),
		BackgroundColor3 = CORES.off,
		Text = "",
		AutoButtonColor = false,
	}, pai)
	cantos(trilho, 15)

	local knob = criar("Frame", {
		Size = UDim2.new(0, 24, 0, 24),
		Position = UDim2.new(0, 3, 0.5, -12),
		BackgroundColor3 = Color3.fromRGB(240, 240, 245),
		BorderSizePixel = 0,
	}, trilho)
	cantos(knob, 12)

	local function mostrar(ligado)
		TweenService:Create(
			knob,
			TweenInfo.new(0.2, Enum.EasingStyle.Back),
			{ Position = ligado and UDim2.new(0, 31, 0.5, -12) or UDim2.new(0, 3, 0.5, -12) }
		):Play()
		TweenService:Create(
			trilho,
			TweenInfo.new(0.2),
			{ BackgroundColor3 = ligado and CORES.on or CORES.off }
		):Play()
	end

	return trilho, mostrar
end

local function contador(pai, inicial, minimo, maximo, passoVal, comSinal, aoMudar)
	local valor = inicial
	local menos = criar("TextButton", {
		Size = UDim2.new(0, 28, 0, 28),
		Position = UDim2.new(1, -122, 0.5, -14),
		BackgroundColor3 = CORES.linha,
		Text = "-",
		TextColor3 = CORES.texto,
		Font = Enum.Font.GothamBold,
		TextSize = 18,
	}, pai)
	cantos(menos, 14)

	local lbl = criar("TextLabel", {
		Size = UDim2.new(0, 48, 0, 28),
		Position = UDim2.new(1, -92, 0.5, -14),
		BackgroundTransparency = 1,
		Text = tostring(valor),
		TextColor3 = CORES.texto,
		Font = Enum.Font.GothamBold,
		TextSize = 15,
	}, pai)

	local mais = criar("TextButton", {
		Size = UDim2.new(0, 28, 0, 28),
		Position = UDim2.new(1, -42, 0.5, -14),
		BackgroundColor3 = CORES.linha,
		Text = "+",
		TextColor3 = CORES.texto,
		Font = Enum.Font.GothamBold,
		TextSize = 18,
	}, pai)
	cantos(mais, 14)

	local function aplicar(novoValor)
		valor = math.clamp(novoValor, minimo, maximo)
		lbl.Text = ((comSinal and valor > 0) and "+" or "") .. valor
		aoMudar(valor)
	end

	menos.MouseButton1Click:Connect(function()
		tocarSom()
		aplicar(valor - passoVal)
	end)
	mais.MouseButton1Click:Connect(function()
		tocarSom()
		aplicar(valor + passoVal)
	end)
end

local linhaAuto = linha(pagAuto, 1, 56)
rotulo(linhaAuto, "Auto Play")
local trilho, mostrarTrilho = criarInterruptor(linhaAuto)

local linhaLado = linha(pagAuto, 2, 56)
rotulo(linhaLado, "Play Side")
local segFundo = criar("Frame", {
	Size = UDim2.new(0, 190, 0, 36),
	Position = UDim2.new(1, -204, 0.5, -18),
	BackgroundColor3 = CORES.linha,
	BackgroundTransparency = 0.3,
	BorderSizePixel = 0,
}, linhaLado)
cantos(segFundo, 12)
criar("UIPadding", {
	PaddingTop = UDim.new(0, 3),
	PaddingBottom = UDim.new(0, 3),
	PaddingLeft = UDim.new(0, 3),
	PaddingRight = UDim.new(0, 3),
}, segFundo)

local btnEsq = criar("TextButton", {
	Size = UDim2.new(0.5, -2, 1, 0),
	BackgroundColor3 = CORES.destaque,
	Text = "Left (1)",
	TextColor3 = CORES.texto,
	Font = Enum.Font.GothamBold,
	TextSize = 14,
	AutoButtonColor = false,
}, segFundo)
cantos(btnEsq, 10)

local btnDir = criar("TextButton", {
	Size = UDim2.new(0.5, -2, 1, 0),
	Position = UDim2.new(0.5, 2, 0, 0),
	BackgroundColor3 = CORES.linha,
	BackgroundTransparency = 1,
	Text = "Right (2)",
	TextColor3 = CORES.texto,
	Font = Enum.Font.GothamBold,
	TextSize = 14,
	AutoButtonColor = false,
}, segFundo)
cantos(btnDir, 10)

local linhaDica = linha(pagAuto, 3, 64)
criar("TextLabel", {
	Size = UDim2.new(1, -24, 1, -12),
	Position = UDim2.new(0, 12, 0, 6),
	BackgroundTransparency = 1,
	Text = "Toque por coordenadas nas 4 faixas. Ao encerrar ou fechar a música, o estado e os toques ativos são limpos.",
	TextColor3 = Color3.fromRGB(255, 225, 238),
	Font = Enum.Font.Gotham,
	TextSize = 13,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
}, linhaDica)

rotulo(linha(pagAjustes, 1, 40), "Tempo (ms)")
contador(pagAjustes:GetChildren()[#pagAjustes:GetChildren()], 0, -100, 100, 5, true, function(v)
	estado.ajusteMs = v
end)

rotulo(linha(pagAjustes, 2, 40), "Precisão (ms)")
contador(pagAjustes:GetChildren()[#pagAjustes:GetChildren()], 0, 0, 300, 5, false, function(v)
	estado.precisaoMs = v
end)

local acertosLabel = criar("TextLabel", {
	Size = UDim2.new(1, -24, 1, 0),
	Position = UDim2.new(0, 14, 0, 0),
	BackgroundTransparency = 1,
	Text = "♡ Acertos: 0",
	TextColor3 = CORES.texto,
	Font = Enum.Font.GothamBold,
	TextSize = 14,
	TextXAlignment = Enum.TextXAlignment.Left,
}, linha(pagAjustes, 3, 30))

local btnReset = criar("TextButton", {
	Size = UDim2.new(1, 0, 0, 34),
	BackgroundColor3 = CORES.destaque,
	BackgroundTransparency = 0.2,
	Text = "↻  Resetar detecção",
	TextColor3 = CORES.texto,
	Font = Enum.Font.GothamBold,
	TextSize = 14,
	LayoutOrder = 4,
}, pagAjustes)
cantos(btnReset, 12)

local hud = criar("TextLabel", {
	Size = UDim2.new(1, -20, 1, -8),
	Position = UDim2.new(0, 10, 0, 4),
	BackgroundTransparency = 1,
	Text = "diagnóstico",
	TextColor3 = Color3.fromRGB(255, 225, 238),
	Font = Enum.Font.Gotham,
	TextSize = 11,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
}, linha(pagAjustes, 5, 46))

local linhaPerfeito = linha(pagInvisivel, 1, 40)
rotulo(linhaPerfeito, "✨ Perfeito")
local trilhoPerfeito, mostrarPerfeito = criarInterruptor(linhaPerfeito)

local perfDica = criar("TextLabel", {
	Size = UDim2.new(1, -24, 1, -8),
	Position = UDim2.new(0, 12, 0, 4),
	BackgroundTransparency = 1,
	Text = "",
	TextColor3 = Color3.fromRGB(255, 225, 238),
	Font = Enum.Font.Gotham,
	TextSize = 12,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
}, linha(pagInvisivel, 2, 40))

local linhaFC = linha(pagInvisivel, 3, 40)
rotulo(linhaFC, "🏆 FC")
local trilhoFC, mostrarFC = criarInterruptor(linhaFC)

local function atualizarStatus()
	if not estado.ligado then
		statusTexto.Text = "OFF"
	elseif estado.fc then
		statusTexto.Text = "ON FC"
	elseif estado.perfeito then
		statusTexto.Text = "ON ✨"
	else
		statusTexto.Text = "ON"
	end
end

local function atualizarPerfDica()
	if estado.ligado then
		if estado.fc then
			perfDica.Text = "Modo FC ativo: prioriza acerto contínuo sem toques extras."
		elseif estado.perfeito then
			perfDica.Text = "Perfeito ativo: janela ampliada e toque duplo em notas simples."
		else
			perfDica.Text = "Auto Play ativo. Ative Perfeito ou FC para ajustar a janela."
		end
		trilhoPerfeito.BackgroundTransparency = 0
	else
		perfDica.Text = "Perfeito requer Auto Play. FC ativa o Auto Play automaticamente."
		trilhoPerfeito.BackgroundTransparency = 0.5
	end
end
atualizarPerfDica()

criar("TextLabel", {
	Size = UDim2.new(1, -24, 1, -10),
	Position = UDim2.new(0, 12, 0, 5),
	BackgroundTransparency = 1,
	Text = "Engana invisível\nOculta o painel e o botão R. Toque duas vezes rápido na posição do botão R para restaurar.",
	TextColor3 = CORES.texto,
	Font = Enum.Font.Gotham,
	TextSize = 12,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
}, linha(pagInvisivel, 4, 66))

local btnInvisivel = criar("TextButton", {
	Size = UDim2.new(1, 0, 0, 36),
	BackgroundColor3 = CORES.destaque,
	BackgroundTransparency = 0.1,
	Text = "👻  Ficar invisível",
	TextColor3 = CORES.texto,
	Font = Enum.Font.GothamBold,
	TextSize = 15,
	LayoutOrder = 5,
}, pagInvisivel)
cantos(btnInvisivel, 12)

local function selecionarAba(indice)
	for i, botao in ipairs(abasBtn) do
		local selecionada = (i == indice)
		TweenService:Create(botao, TweenInfo.new(0.2), {
			BackgroundColor3 = selecionada and CORES.destaque or CORES.linha,
			BackgroundTransparency = selecionada and 0.05 or 0.45,
		}):Play()
		paginas[i].Visible = selecionada
	end
end

for i, botao in ipairs(abasBtn) do
	botao.MouseButton1Click:Connect(function()
		tocarSom()
		selecionarAba(i)
	end)
end
selecionarAba(1)

local acertos, acertosMudou, tempoTexto, tempoHud = 0, false, 0, 0
local ultimoErro, avisosErro, avisouToque, origemAtiva = "sem erro", 0, false, "?"

local estados = setmetatable({}, { __mode = "k" })
local segurando = {}
local dedoAbaixo = {}
local dedoPos = {}
local soltarEm = {}
local velFaixa = {}
local faixas = {}
local pontoCacheP = {}
local pontoCacheT = {}
local fila = {}

local zonas = {}
local zonasBuscadoEm = -100
local zonasFalhas = 0
local buscandoZonas = false

local eventoCache, eventoTempo = nil, 0

local function contarSegurando()
	local total = 0
	for i = 1, 4 do
		if segurando[i] then
			total += 1
		end
	end
	return total
end

local function contarEstados()
	local total = 0
	for _ in pairs(estados) do
		total += 1
	end
	return total
end

local function zonasValidas()
	for i = 1, 4 do
		local z = zonas[i]
		if not (z and z.Parent) then
			return false
		end
	end
	return true
end

local function buscarZonas()
	if buscandoZonas then
		return
	end
	buscandoZonas = true
	zonasBuscadoEm = os.clock()

	task.spawn(function()
		local achou = false
		local main = playerGui:FindFirstChild("Main")
		if main then
			local tela = gui.AbsoluteSize
			local grupos = {}
			local pilha, topo, visitados = { main }, 1, 0

			while topo > 0 do
				local atual = pilha[topo]
				pilha[topo] = nil
				topo -= 1

				for _, obj in ipairs(atual:GetChildren()) do
					visitados += 1
					if visitados % 150 == 0 then
						task.wait()
					end

					if obj:IsA("GuiObject") then
						if obj.Visible then
							local tam = obj.AbsoluteSize
							if tam.Y >= tela.Y * 0.55 and tam.X >= tela.X * 0.12 and tam.X <= tela.X * 0.34 then
								local cx = obj.AbsolutePosition.X + tam.X * 0.5
								local area = tam.X * tam.Y
								local existente = false

								for _, g in ipairs(grupos) do
									if math.abs(g.cx - cx) < 25 then
										if area > g.area then
											g.obj, g.area = obj, area
										end
										existente = true
										break
									end
								end

								if not existente then
									grupos[#grupos + 1] = { cx = cx, obj = obj, area = area }
								end
							end
							topo += 1
							pilha[topo] = obj
						end
					else
						topo += 1
						pilha[topo] = obj
					end
				end
			end

			if #grupos == 4 then
				table.sort(grupos, function(a, b)
					return a.cx < b.cx
				end)
				for i = 1, 4 do
					zonas[i] = grupos[i].obj
				end
				achou = true
			end
		end

		zonasFalhas = achou and 0 or (zonasFalhas + 1)
		buscandoZonas = false
	end)
end

local function margemDe(obj)
	local telaGui = obj and obj:FindFirstAncestorWhichIsA("ScreenGui")
	if telaGui and not telaGui.IgnoreGuiInset then
		return GuiService:GetGuiInset()
	end
	return Vector2.zero
end

local function calcularPonto(i, keySync, altura)
	local x, y, margem
	if zonasValidas() then
		local zona = zonas[i]
		local pos, tam = zona.AbsolutePosition, zona.AbsoluteSize
		x = pos.X + tam.X * 0.5
		y = pos.Y + tam.Y * altura
		margem = margemDe(zona)
	else
		local area = (keySync and keySync.Parent) or keySync
		if not (area and area:IsA("GuiObject")) then
			local tela = gui.AbsoluteSize
			x = tela.X * (0.2 + (i - 1) * 0.15)
			y = tela.Y * altura
			margem = Vector2.zero
		else
			local pos, tam = area.AbsolutePosition, area.AbsoluteSize
			x = pos.X + tam.X * (i - 0.5) / 4
			y = pos.Y + tam.Y * altura
			margem = margemDe(area)
		end
	end
	return Vector2.new(x, y) + margem + CONFIG.DeslocamentoToque
end

local function dentro(obj, ponto)
	if not obj or not obj.Visible then
		return false
	end
	local pos, tam = obj.AbsolutePosition, obj.AbsoluteSize
	return ponto.X >= pos.X - 6
		and ponto.X <= pos.X + tam.X + 6
		and ponto.Y >= pos.Y - 6
		and ponto.Y <= pos.Y + tam.Y + 6
end

local function sobreInterface(ponto)
	return dentro(painel, ponto) or dentro(abrir, ponto)
end

local function pontoDoToque(i, keySync, agora)
	local guardado = pontoCacheP[i]
	if guardado and (agora - pontoCacheT[i]) < 0.4 then
		return guardado
	end

	local alturaBase = math.clamp(CONFIG.AlturaToque + (estado.ajusteMs / 1000) * 0.2, 0.2, 0.9)
	local ponto = calcularPonto(i, keySync, alturaBase)
	if sobreInterface(ponto) then
		for _, h in ipairs({ 0.3, 0.85, 0.45, 0.6 }) do
			local alternativo = calcularPonto(i, keySync, h)
			if not sobreInterface(alternativo) then
				ponto = alternativo
				break
			end
		end
	end

	pontoCacheP[i], pontoCacheT[i] = ponto, agora
	return ponto
end

local function avisar(faixa, pos, apertou)
	local agora = os.clock()
	if agora - eventoTempo > 2 then
		eventoTempo = agora
		local evento = ReplicatedStorage:FindFirstChild(CONFIG.NomeEvento)
		eventoCache = (evento and evento:IsA("BindableEvent")) and evento or nil
	end
	if eventoCache then
		eventoCache:Fire(faixa, pos, apertou)
	end
end

local function definirDedo(i, abaixo)
	local pos = dedoPos[i]
	if not pos or not VirtualInputManager then
		return
	end
	local ok = pcall(VirtualInputManager.SendTouchEvent, VirtualInputManager, CONFIG.IdDedoBase + i, abaixo and 0 or 2, pos.X, pos.Y)
	if ok then
		dedoAbaixo[i] = abaixo
		avisar(i, pos, abaixo)
	elseif not avisouToque then
		avisouToque = true
		warn("[Teste redux] Falha ao disparar SendTouchEvent.")
	end
end

local function tocar(i, pos)
	if dedoAbaixo[i] then
		definirDedo(i, false)
	end
	dedoPos[i] = pos
	definirDedo(i, true)
	soltarEm[i] = os.clock() + CONFIG.DuracaoToque
end

local function iniciarSegurar(i, pos)
	if dedoAbaixo[i] then
		definirDedo(i, false)
	end
	dedoPos[i] = pos
	soltarEm[i] = nil
	definirDedo(i, true)
end

local function pararSegurar(i)
	segurando[i] = nil
	soltarEm[i] = nil
	if dedoAbaixo[i] then
		definirDedo(i, false)
	end
end

local function limparFaixas()
	for i = 1, 4 do
		local f = faixas[i]
		if f then
			for _, conn in ipairs(f.conexoes) do
				conn:Disconnect()
			end
			faixas[i] = nil
		end
	end
end

local function soltarTudo()
	table.clear(fila)
	for i = 1, 4 do
		segurando[i] = nil
		soltarEm[i] = nil
		pontoCacheP[i] = nil
		if dedoAbaixo[i] then
			definirDedo(i, false)
		end
	end
	table.clear(estados)
	limparFaixas()
end

local function limparMusica()
	soltarTudo()
	table.clear(zonas)
	table.clear(velFaixa)
	zonasBuscadoEm = -100
	zonasFalhas = 0
	origemAtiva = "?"
end

local function agendarToqueExtra(i, pos, atraso, dur)
	fila[#fila + 1] = {
		faixa = i,
		pos = pos,
		t = os.clock() + atraso,
		dur = dur or CONFIG.DuracaoToque,
	}
end

local function processarFila(agora)
	local k = 1
	while k <= #fila do
		local item = fila[k]
		if agora >= item.t then
			table.remove(fila, k)
			if not segurando[item.faixa] then
				tocar(item.faixa, item.pos)
			end
		else
			k += 1
		end
	end
end

local function ehRastro(obj)
	if not obj:IsA("GuiObject") or obj.Name == "Arrow" or not obj.Visible then
		return false
	end
	local tam = obj.AbsoluteSize
	return tam.X >= 4 and tam.Y >= 40 and tam.Y >= tam.X * 1.8
end

local function acharRastro(nota, ativas, cabecaY, metade)
	if ehRastro(nota) then
		return nota
	end
	for _, desc in ipairs(nota:GetDescendants()) do
		if ehRastro(desc) then
			return desc
		end
	end

	local notaX = nota.AbsolutePosition.X + nota.AbsoluteSize.X * 0.5
	for obj in pairs(ativas) do
		if obj ~= nota and ehRastro(obj) then
			local objX = obj.AbsolutePosition.X + obj.AbsoluteSize.X * 0.5
			local topo = obj.AbsolutePosition.Y
			local base = topo + obj.AbsoluteSize.Y
			if math.abs(objX - notaX) <= metade * 1.3
				and topo - metade * 1.5 <= cabecaY
				and base + metade * 1.5 >= cabecaY then
				return obj
			end
		end
	end
	return nil
end

local function atualizarSegurar(i, agora, receptorY)
	local h = segurando[i]
	if not h then
		return
	end

	local rastro = h.rastro
	local vivo = rastro and rastro.Parent ~= nil and rastro:IsA("GuiObject") and rastro.Visible
	local terminou = false

	if vivo then
		h.perdido = nil
		local topo = rastro.AbsolutePosition.Y
		local base = topo + rastro.AbsoluteSize.Y
		local margem = h.largura * 0.22
		if h.lado > 0 then
			if base < receptorY - margem then
				terminou = true
			end
		else
			if topo > receptorY + margem then
				terminou = true
			end
		end
	else
		h.perdido = h.perdido or agora
		if (agora - h.perdido) >= 0.15 then
			terminou = true
		end
	end

	local tempo = agora - h.inicio
	if terminou and tempo < h.duracaoMin then
		terminou = false
	end
	if tempo > h.duracaoMin * 1.9 + 0.35 or tempo > CONFIG.HoldMax then
		terminou = true
	end

	if terminou then
		pararSegurar(i)
	end
end

local function pegarKeySync()
	local main = playerGui:FindFirstChild("Main")
	local partida = main and main:FindFirstChild("MatchFrame")
	if not (partida and partida.Visible) then
		return nil
	end

	local arquivo = jogador:FindFirstChild("File")
	local atual = arquivo and arquivo:FindFirstChild("CurrentPlayer")
	local nome = "KeySync1"
	if atual and atual.Value then
		nome = (atual.Value.Name == "Player2") and "KeySync2" or "KeySync1"
	elseif estado.lado == "dir" and partida:FindFirstChild("KeySync2") then
		nome = "KeySync2"
	end

	local ks = partida:FindFirstChild(nome)
	if ks and ks.Visible then
		origemAtiva = nome
		return ks
	end
	return nil
end

local function pegarFaixa(keySync, i)
	local f = faixas[i]
	if f and f.sync == keySync and f.receptor.Parent and f.notas.Parent then
		return f
	end
	if f then
		for _, conn in ipairs(f.conexoes) do
			conn:Disconnect()
		end
		faixas[i] = nil
	end

	local pasta = keySync:FindFirstChild("Arrow" .. i)
	local receptor = pasta and pasta:FindFirstChild("Arrow")
	local notas = pasta and pasta:FindFirstChild("Notes")
	if not (receptor and notas and receptor:IsA("GuiObject")) then
		return nil
	end

	local ativas = {}
	local function adicionar(obj)
		if obj:IsA("GuiObject") and obj.Name ~= "Arrow" then
			ativas[obj] = true
		end
	end
	for _, filho in ipairs(notas:GetChildren()) do
		adicionar(filho)
	end

	f = {
		sync = keySync,
		receptor = receptor,
		notas = notas,
		ativas = ativas,
		conexoes = {
			notas.ChildAdded:Connect(adicionar),
			notas.ChildRemoved:Connect(function(obj)
				ativas[obj] = nil
				estados[obj] = nil
			end),
		},
	}
	faixas[i] = f
	return f
end

local function passo(dt)
	if not estado.ligado then
		return
	end

	local agora = os.clock()
	if #fila > 0 then
		processarFila(agora)
	end

	local keySync = pegarKeySync()
	if not keySync then
		if next(segurando) or next(estados) or next(faixas) or next(zonas) or next(velFaixa) or next(dedoAbaixo) then
			limparMusica()
		end
		return
	end

	for i = 1, 4 do
		local t = soltarEm[i]
		if t and agora >= t and not segurando[i] then
			soltarEm[i] = nil
			if dedoAbaixo[i] then
				definirDedo(i, false)
			end
		end
	end

	if not buscandoZonas and not zonasValidas()
		and (agora - zonasBuscadoEm) > math.min(3 * 2 ^ math.min(zonasFalhas, 3), 15) then
		buscarZonas()
	end

	if painel.Visible then
		tempoTexto += dt
		if acertosMudou and tempoTexto >= 0.25 then
			tempoTexto, acertosMudou = 0, false
			acertosLabel.Text = "♡ Acertos: " .. acertos
		end
		if pagAjustes.Visible then
			tempoHud += dt
			if tempoHud >= 0.4 then
				tempoHud = 0
				hud.Text = string.format(
					"sync:%s zonas:%s seg:%d est:%d%s\n%s",
					origemAtiva,
					zonasValidas() and "4/4" or "0/4",
					contarSegurando(),
					contarEstados(),
					estado.fc and " FC" or (estado.perfeito and " perfeito" or ""),
					ultimoErro
				)
			end
		end
	end

	local adiantar = estado.ajusteMs / 1000
	local dtFrame = math.clamp(dt, 0.008, 0.034)
	local limiteChegada = dtFrame * (CONFIG.Latencia + 0.65) + adiantar
	local janelaAtraso = estado.fc and math.max(CONFIG.JanelaAtraso, 0.65) or CONFIG.JanelaAtraso

	for i = 1, 4 do
		local faixa = pegarFaixa(keySync, i)
		if faixa then
			local receptor, ativas = faixa.receptor, faixa.ativas
			local receptorY = receptor.AbsolutePosition.Y + receptor.AbsoluteSize.Y * 0.5
			local receptorW = math.max(receptor.AbsoluteSize.X, 1)

			atualizarSegurar(i, agora, receptorY)

			for nota in pairs(ativas) do
				local st = estados[nota]
				if st and st.dormirAte and agora < st.dormirAte then
					continue
				end

				if not nota.Parent then
					ativas[nota] = nil
					estados[nota] = nil
				elseif not nota.Visible then
					estados[nota] = nil
				else
					if not st then
						st = { acertou = false }
						estados[nota] = st
					end

					if not st.acertou then
						local tam = nota.AbsoluteSize
						local metade = math.min(tam.X, tam.Y) * 0.5

						if metade >= 1 then
							local topo = nota.AbsolutePosition.Y
							local base = topo + tam.Y
							local dormiu = false
							local intervalo = st.pt and (agora - st.pt) or 0

							if st.topoAnt and math.abs(topo - st.topoAnt) > 0.35 then
								st.lado = (topo < st.topoAnt) and 1 or -1
							end
							if not st.lado then
								local centroRel = (topo + base) * 0.5 - receptorY
								if math.abs(centroRel) > receptorW * 0.4 then
									st.lado = (centroRel > 0) and 1 or -1
								end
							end
							local lado = st.lado or 1

							local cabecaY = (lado > 0) and (topo + metade) or (base - metade)
							local diff = cabecaY - receptorY

							if st.topoAnt and intervalo > 0.003 and intervalo < 0.25
								and math.abs(topo - st.topoAnt) > 0.01 then
								local cabecaAnt = (lado > 0) and (st.topoAnt + metade) or (st.baseAnt - metade)
								local velInst = (cabecaY - cabecaAnt) / intervalo
								st.vel = st.vel and (st.vel * 0.35 + velInst * 0.65) or velInst
								st.amostras = (st.amostras or 0) + 1
								if math.abs(st.vel) > 45 then
									local mod = math.abs(st.vel)
									velFaixa[i] = velFaixa[i] and (velFaixa[i] * 0.88 + mod * 0.12) or mod
								end
							end

							local vel = st.vel
							if (not vel or math.abs(vel) < 1) and velFaixa[i] then
								vel = -lado * velFaixa[i]
							end

							local chegada = (vel and math.abs(vel) > 1) and (-diff / vel) or nil
							local acertar = false

							if math.abs(diff) <= receptorW * 3.2 then
								if chegada and chegada <= limiteChegada and chegada > -janelaAtraso then
									acertar = true
								elseif math.abs(diff) <= 4 then
									acertar = true
								elseif (estado.perfeito or estado.fc) and st.pdiff
									and ((st.pdiff < 0 and diff >= 0) or (st.pdiff > 0 and diff <= 0)) then
									acertar = true
								elseif not st.visto and math.abs(diff) <= receptorW * 1.25 then
									acertar = true
								elseif math.abs(diff) <= receptorW * (estado.fc and 0.45 or 0.35) then
									acertar = true
								end
							elseif chegada and chegada < -1.2 then
								st.acertou = true
							end

							if not acertar and not st.acertou and chegada and chegada > 0.55
								and st.lado and (st.amostras or 0) >= 3 then
								local seguro = chegada
								if velFaixa[i] then
									local porFaixa = math.abs(diff) / velFaixa[i]
									if porFaixa < seguro then
										seguro = porFaixa
									end
								end
								if seguro > 0.55 then
									st.dormirAte = agora + math.min((seguro - 0.35) * 0.45, 0.22)
									dormiu = true
								end
							end

							st.pdiff = diff
							st.visto = true

							if acertar then
								st.acertou = true
								acertos += 1
								acertosMudou = true

								local atual = segurando[i]
								if not (atual and (nota == atual.rastro or (agora - atual.inicio) < 0.12)) then
									if atual then
										pararSegurar(i)
									end

									local ponto = pontoDoToque(i, keySync, agora)
									local rastro = acharRastro(nota, ativas, cabecaY, metade)
									if rastro then
										if rastro ~= nota then
											estados[rastro] = { acertou = true }
										end
										local comprimento = rastro.AbsoluteSize.Y
										local velocidade = vel and math.abs(vel) or 0
										local duracaoMin = (velocidade > 15)
											and math.clamp((comprimento / velocidade) * 0.94, 0.05, CONFIG.HoldMax)
											or 0.08
										segurando[i] = {
											rastro = rastro,
											lado = lado,
											inicio = agora,
											duracaoMin = duracaoMin,
											largura = receptorW,
											perdido = nil,
										}
										iniciarSegurar(i, ponto)
									else
										tocar(i, ponto)
										if estado.perfeito and not estado.fc then
											agendarToqueExtra(i, ponto, 0.06, 0.03)
										elseif estado.precisaoMs > 0 and not estado.fc then
											agendarToqueExtra(i, ponto, math.clamp(estado.precisaoMs / 1000, 0.02, 0.25), 0.025)
										end
									end
								end
							end

							if dormiu then
								st.topoAnt, st.pt = nil, nil
							else
								st.topoAnt, st.baseAnt, st.pt = topo, base, agora
							end
						end
					end
				end
			end
		end
	end
end

RunService:BindToRenderStep("TesteReduxLoop", Enum.RenderPriority.Last.Value, function(dt)
	local ok, err = pcall(passo, dt)
	if not ok then
		ultimoErro = "erro: " .. string.sub(tostring(err), 1, 70)
		if avisosErro < 3 then
			avisosErro += 1
			warn("[Teste redux] erro: " .. tostring(err))
		end
	end
end)

local function mostrarInterruptor(ligado)
	mostrarTrilho(ligado)
	TweenService:Create(statusPonto, TweenInfo.new(0.2), {
		BackgroundColor3 = ligado and CORES.verde or CORES.off,
	}):Play()
	atualizarStatus()
	atualizarPerfDica()
end

local function mostrarLado()
	local esq = (estado.lado == "esq")
	TweenService:Create(btnEsq, TweenInfo.new(0.2), {
		BackgroundColor3 = CORES.destaque,
		BackgroundTransparency = esq and 0 or 1,
	}):Play()
	TweenService:Create(btnDir, TweenInfo.new(0.2), {
		BackgroundColor3 = CORES.destaque,
		BackgroundTransparency = esq and 1 or 0,
	}):Play()
end
mostrarLado()

local function definirFC(ligado)
	estado.fc = ligado
	jogador:SetAttribute("FC", ligado)
	mostrarFC(ligado)
	atualizarStatus()
	atualizarPerfDica()
end

local function ligar()
	estado.ligado = true
	limparMusica()
	mostrarInterruptor(true)
	buscarZonas()
end

local function desligar()
	estado.ligado = false
	limparMusica()
	definirFC(false)
	mostrarInterruptor(false)
end

trilho.MouseButton1Click:Connect(function()
	tocarSom()
	if estado.ligado then
		desligar()
	else
		ligar()
	end
end)

trilhoPerfeito.MouseButton1Click:Connect(function()
	tocarSom()
	estado.perfeito = not estado.perfeito
	for _, st in pairs(estados) do
		if type(st) == "table" then
			st.topoAnt, st.baseAnt, st.pt, st.pdiff = nil, nil, nil, nil
		end
	end
	mostrarPerfeito(estado.perfeito)
	atualizarStatus()
	atualizarPerfDica()
end)

trilhoFC.MouseButton1Click:Connect(function()
	tocarSom()
	definirFC(not estado.fc)
	if estado.fc and not estado.ligado then
		ligar()
	end
end)

btnReset.MouseButton1Click:Connect(function()
	tocarSom()
	limparMusica()
	if estado.ligado then
		buscarZonas()
	end
end)

local function trocarLado(novoLado)
	tocarSom()
	estado.lado = novoLado
	mostrarLado()
	soltarTudo()
	table.clear(pontoCacheP)
end

btnEsq.MouseButton1Click:Connect(function()
	trocarLado("esq")
end)

btnDir.MouseButton1Click:Connect(function()
	trocarLado("dir")
end)

local menuAberto, invisivel, ultimoCliqueR = false, false, 0

local function alternarMenu(aberto)
	menuAberto = aberto
	if aberto then
		escalaPainel.Scale = 0
		painel.Visible = true
		TweenService:Create(
			escalaPainel,
			TweenInfo.new(0.7, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out),
			{ Scale = 1 }
		):Play()
	else
		local tweenFechar = TweenService:Create(
			escalaPainel,
			TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.In),
			{ Scale = 0 }
		)
		tweenFechar.Completed:Connect(function()
			if not menuAberto then
				painel.Visible = false
			end
		end)
		tweenFechar:Play()
	end
end

btnX.MouseButton1Click:Connect(function()
	tocarSom()
	alternarMenu(false)
end)

local function amassarR()
	TweenService:Create(escalaR, TweenInfo.new(0.1, Enum.EasingStyle.Quad), { Scale = 0.65 }):Play()
end

local function soltarR()
	TweenService:Create(escalaR, TweenInfo.new(0.6, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out), { Scale = 1 }):Play()
end

btnInvisivel.MouseButton1Click:Connect(function()
	tocarSom()
	invisivel, ultimoCliqueR = true, 0
	alternarMenu(false)
	abrir.BackgroundTransparency, abrir.TextTransparency, bordaR.Transparency = 1, 1, 1
end)

local function cliqueR()
	local agora = os.clock()
	if invisivel then
		if agora - ultimoCliqueR <= CONFIG.JanelaDuploToque then
			invisivel, ultimoCliqueR = false, 0
			abrir.BackgroundTransparency, abrir.TextTransparency, bordaR.Transparency = 0.25, 0, 0.1
			alternarMenu(true)
		else
			ultimoCliqueR = agora
		end
		return
	end
	alternarMenu(not menuAberto)
end

local arrastando, moveu, inputAtual = false, false, nil
local inicioToque, inicioX, inicioY = Vector2.zero, 0, 0

local function tipoPonteiro(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
end

abrir.InputBegan:Connect(function(input)
	if not tipoPonteiro(input) then
		return
	end
	arrastando, moveu, inputAtual = true, false, input
	inicioToque = Vector2.new(input.Position.X, input.Position.Y)
	inicioX, inicioY = abrir.Position.X.Offset, abrir.Position.Y.Offset
	amassarR()
end)

UserInputService.InputChanged:Connect(function(input)
	if not arrastando then
		return
	end
	if input == inputAtual or input.UserInputType == Enum.UserInputType.MouseMovement then
		local delta = Vector2.new(input.Position.X, input.Position.Y) - inicioToque
		if delta.Magnitude > 8 then
			moveu = true
		end
		if moveu then
			local tela = gui.AbsoluteSize
			abrir.Position = UDim2.new(
				0,
				math.clamp(inicioX + delta.X, 0, math.max(0, tela.X - 46)),
				0,
				math.clamp(inicioY + delta.Y, 0, math.max(0, tela.Y - 46))
			)
		end
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if not arrastando then
		return
	end
	if input == inputAtual or input.UserInputType == Enum.UserInputType.MouseButton1 then
		arrastando, inputAtual = false, nil
		soltarR()
		if not moveu then
			cliqueR()
		end
	end
end)
