--aimbot hacke de jogo nao recomendável para modificação ele hackea o jogo por completo aimbot pessoas
local eC=game:GetService("Players")
local aY=game:GetService("RunService")
local ca=game:GetService("CollectionService")
local bE=game:GetService("TweenService")
local cs=game:GetService("UserInputService")
local dU=game:GetService("Lighting")
local aB=eC.LocalPlayer
local hn=aB:WaitForChild("PlayerGui")
local env=(getgenv and getgenv())or _G
if env.ConstrutorLimpar then pcall(env.ConstrutorLimpar)end
if _G.HubTestLimpar then pcall(_G.HubTestLimpar)end
local aL=Vector3.new(0,1,0)
local aF,ad=2,0.5
local comprimento,bQ=15,5
local bZ,ak,bM=false,false,false
local dw=false
local dD=0
local ar={ligado=false,altura=10,pilha=0}
local cM=nil
local eQ=function()end
local bz=1.1
local aQ,bx=nil,nil
local centro,bi,frente,hS=nil,nil,nil,0
local aJ,eS,fB=nil,nil,nil
local fR=false
local fS=nil
local gui,eM=nil,nil
local fd=RaycastParams.new()
fd.FilterType=Enum.RaycastFilterType.Exclude
local function ai(texto)
if eM and eM.Text~=texto then eM.Text=texto end
end
local function as()
local bS=aB.Character
if not bS then return nil end
for _,t in ipairs(bS:GetChildren())do
if t:IsA("Tool")and t:FindFirstChild("BuildPlank")then return t end
end
return nil
end
local function eX()
local t=as()
local m=t and t:FindFirstChild("MaxSize")
return(m and m.Value or 20)-1.05
end
local function tamanho()
return comprimento
end
local function eP(aa,a,b,av,onda,camada,maximo,emFila)
local bd=(b-a).Magnitude
if bd<0.05 then return end
if bd<bz then
local af,az=(a+b)/2,(b-a).Unit*(bz/2)
a,b=af-az,af+az
end
local n=math.max(1,math.ceil((b-a).Magnitude/maximo-0.001))
for j=0,n-1 do
local o=onda
if emFila then o=onda+j end
table.insert(aa,{a=a:Lerp(b,j/n),b=a:Lerp(b,(j+1)/n),
n=av,onda=o,camada=camada})
end
end
local function gM(altura)
local af=bi*(tamanho()/2)
local c=Vector3.new(centro.X,altura or aJ,centro.Z)
return c-af,c+af
end
local function raio(pos,aq,aj,aN)
aN=aN or fd
for _=1,6 do
local hit=workspace:Raycast(Vector3.new(pos.X,aq,pos.Z),Vector3.new(0,-200,0),aN)
if not hit then return nil end
local p=hit.Instance
local planks=workspace:FindFirstChild("Planks")
if p:IsA("Terrain")or(planks and p:IsDescendantOf(planks))
or(p.CanCollide and p.Transparency<0.95)then
return hit.Position.Y,p
end
table.insert(aj,p)
aN.FilterDescendantsInstances=aj
end
return nil
end
function ar.perto(aa,pt)
local cj,fm=nil,math.huge
for _,o in ipairs(aa)do
if o.feita and o.peca and o.peca.Parent then
local ab=o.b-o.a
local t=math.max(0,math.min(1,(pt-o.a):Dot(ab)/math.max(ab:Dot(ab),0.01)))
local d=(o.a+ab*t-pt).Magnitude
if d<fm then cj,fm=o.peca,d end
end
end
return cj
end
function ar.chao(pos)
local aj={}
for _,p in ipairs(eC:GetPlayers())do
if p.Character then table.insert(aj,p.Character)end
end
for _,nome in ipairs({"GEFs","Pickups","Planks"})do
local cZ=workspace:FindFirstChild(nome)
if cZ then table.insert(aj,cZ)end
end
fd.FilterDescendantsInstances=aj
for _=1,6 do
local _,bT=raio(pos,pos.Y,aj)
if not bT then break end
if bT.Anchored~=false then return bT end
table.insert(aj,bT)
fd.FilterDescendantsInstances=aj
end
return workspace:FindFirstChild("Baseplate")or workspace:FindFirstChildOfClass("Terrain")
end
local function gL()
if ar.ligado then
aJ=hS-3+ar.altura+ar.pilha
eS=ar.chao(Vector3.new(centro.X,hS,centro.Z))
fB=eS
return
end
local aj={}
for _,p in ipairs(eC:GetPlayers())do
if p.Character then table.insert(aj,p.Character)end
end
for _,nome in ipairs({"GEFs","Pickups"})do
local cZ=workspace:FindFirstChild(nome)
if cZ then table.insert(aj,cZ)end
end
fd.FilterDescendantsInstances=aj
local tam=tamanho()
local aq=hS+6
if(bM or ak)and aJ then aq=math.max(aq,aJ+4)end
local hX=math.max(2,math.min(math.ceil(tam/2.5),24))
local dI,dX=nil,nil
for i=0,hX do
local ao=-tam/2+tam*i/hX
for j=-1,1 do
local y,p=raio(centro+bi*ao+frente*(j*0.9),aq,aj)
if y and(not dI or y>dI)then dI,dX=y,p end
end
end
if not dI then return end
aJ=dI
local _,pa=raio(centro-bi*(tam/2-0.1),aq,aj)
local _,pb=raio(centro+bi*(tam/2-0.1),aq,aj)
eS,fB=pa or dX,pb or dX
end
local function iS()
if not eS or not fB or(aJ<0 and not ar.ligado)then return false end
if ca:HasTag(eS,"NoPlanks")or ca:HasTag(fB,"NoPlanks")then
return false
end
local planks=workspace:FindFirstChild("Planks")
local aa={}
if planks then table.insert(aa,planks)end
local gS=workspace:FindFirstChild("Buildings")
if gS then table.insert(aa,gS)end
local aN=OverlapParams.new()
aN.FilterType=Enum.RaycastFilterType.Include
aN.FilterDescendantsInstances=aa
local bY,madeira=false,false
local al=Vector3.new(aF,ad,math.max(tamanho()-1,1))
for _,p in ipairs(workspace:GetPartBoundsInBox(aQ.CFrame,al,aN))do
if p.Name=="Door"or p.Name=="WindowFrame"or p.Parent.Name=="DoorFrame"then
bY=true
elseif p.Parent==planks then
madeira=true
end
end
return not(bY and madeira)
end
local function eW()
if aQ then aQ:Destroy()end
aQ=Instance.new("Part")
aQ.Name="BlocoGuia"
aQ.Anchored=true
aQ.CanCollide=false
aQ.CanTouch=false
aQ.CanQuery=false
aQ.CastShadow=false
aQ.Transparency=0.5
aQ.Parent=workspace
bx=Instance.new("BoxHandleAdornment")
bx.Adornee=aQ
bx.AlwaysOnTop=true
bx.ZIndex=5
bx.Transparency=0.7
bx.Parent=aQ
end
local function gf()
local ed=workspace.CurrentCamera
local bS=aB.Character
local bk=bS and bS:FindFirstChild("HumanoidRootPart")
if not bk then return end
local gd=ed.CFrame.LookVector
local fi=Vector3.new(gd.X,0,gd.Z)
if fi.Magnitude<0.01 then return end
frente=fi.Unit
local im=20
if gd.Y<-0.05 then
local t=(bk.Position.Y-3-ed.CFrame.Position.Y)/gd.Y
im=(ed.CFrame.Position+gd*t-bk.Position):Dot(frente)
end
centro=bk.Position+frente*math.clamp(im,6,40)
bi=frente:Cross(aL).Unit
hS=bk.Position.Y
end
local function gi()
if not aJ then return end
local a,b=gM()
local af=(a+b)/2+aL*(ad/2)
local tam=Vector3.new(aF,ad,tamanho())
aQ.Size=tam
bx.Size=tam
aQ.CFrame=CFrame.lookAt(af,af+(b-a))
local cor=bM and Color3.fromRGB(60,170,255)or Color3.fromRGB(60,230,90)
if not fR then cor=Color3.fromRGB(255,60,60)end
aQ.Color=cor
bx.Color3=cor
end
local function cl()
gL()
if aJ then
fR=iS()
gi()
end
end
local hf,fK,ck=0,0,""
fS=aY.Heartbeat:Connect(function(dt)
if not bZ then return end
if not aQ or aQ.Parent~=workspace then eW()ck=""end
local gV=bM or(ak and(dw or ar.ligado))
if not gV or not centro then gf()end
if not centro then return end
hf,fK=hf+dt,fK+dt
if hf>=0.1 then
hf=0
local ha=math.floor(centro.X*2).." "..math.floor(centro.Z*2).." "
..math.floor(bi.X*50).." "..math.floor(bi.Z*50).." "..comprimento
.." "..math.floor(hS).." "..tostring(bM)
.." "..tostring(ar.ligado).." "..ar.altura.." "..ar.pilha
if ha~=ck or fK>=0.5 then
ck,fK=ha,0
cl()
end
elseif not gV then
gi()
end
end)
local function fx()
local aa={}
for _,p in ipairs(eC:GetPlayers())do
if p.Character then table.insert(aa,p.Character)end
end
for _,nome in ipairs({"GEFs","Pickups"})do
local cZ=workspace:FindFirstChild(nome)
if cZ then table.insert(aa,cZ)end
end
return aa
end
local ce=RaycastParams.new()
ce.FilterType=Enum.RaycastFilterType.Exclude
local function bW(pos,aa,pronto)
aa=aa or fx()
if not pronto then ce.FilterDescendantsInstances=aa end
return raio(pos,pos.Y,aa,ce)
end
local function iw(eE,outra,av,reserva,aj)
local dir=(outra-eE).Unit
local planks=workspace:FindFirstChild("Planks")
if av.Y~=0 and planks then
local y,bT=bW(eE-dir*0.25+Vector3.new(0,2,0),aj,true)
if bT and y>=eE.Y-0.1 and bT:IsDescendantOf(planks)then return bT end
end
local q=eE+dir*0.25+Vector3.new(0,0.3,0)
if av.Y==0 then q=q+av*0.25 end
local _,bT=bW(q,aj,true)
return bT or reserva
end
local function dF(lote,reserva,bI,aoColocar,desistir,teto)
local planks=workspace:FindFirstChild("Planks")
if not planks then return 0 end
local bL,bF,dp=#lote,0,os.clock()
local dB,iM=0,0.4
local ih={}
local function bB(x,y,z)
return x..","..y..","..z
end
local function casa(v)
return math.floor(v)+0
end
for _,m in ipairs(lote)do
m.centro,m.feita,m.ordem=(m.a+m.b)/2+m.n*(ad/2),false,0
local k=bB(casa(m.centro.X),casa(m.centro.Y),casa(m.centro.Z))
ih[k]=ih[k]or{}
table.insert(ih[k],m)
end
local gO=planks.ChildAdded:Connect(function(p)
task.defer(function()
if not p:IsA("BasePart")then return end
local pos=p.Position
local cj,iJ=nil,0.4
for x=casa(pos.X-0.4),casa(pos.X+0.4)do
for y=casa(pos.Y-0.4),casa(pos.Y+0.4)do
for z=casa(pos.Z-0.4),casa(pos.Z+0.4)do
for _,m in ipairs(ih[bB(x,y,z)]or{})do
local d=(pos-m.centro).Magnitude
if not m.feita and d<iJ then cj,iJ=m,d end
end
end
end
end
if cj then
cj.feita,cj.peca=true,p
bF=bF+1
dp=os.clock()
if cj.ordem>0 then
dB=math.max(dB,cj.ordem)
iM=iM*0.9+(dp-cj.em)*0.1
end
if aoColocar then aoColocar()end
end
end)
end)
local ok,fc=pcall(function()
local hG,be,dt=teto or 500,20,1/60
local aI,ordem=1,0
local aO,bJ={},1
local dd,vez={},1
local fN={}
local eg=nil
local cT,dT,dh,gY=os.clock(),0,0,os.clock()
local function fZ(m)
m.vezes=(m.vezes or 0)+1
if m.vezes%6==0 then
table.insert(fN,m)
else
table.insert(dd,m)
end
end
local function iV(m,t,aj)
ordem=ordem+1
m.ordem,m.em=ordem,os.clock()
local pa,pb
if m.fixo or((m.vezes or 0)%3==2 and reserva)then
pa,pb=reserva,reserva
elseif m.vizinhos then
pa=ar.perto(m.vizinhos,m.a)or reserva
pb=ar.perto(m.vizinhos,m.b)or reserva
else
pa=iw(m.a,m.b,m.n,reserva,aj)
pb=iw(m.b,m.a,m.n,reserva,aj)
end
t.BuildPlank:FireServer(m.a,m.b,pa,pb,m.n)
table.insert(aO,{m=m,ordem=ordem})
dT=dT+1
end
while bF<bL and bI()do
local fw=os.clock()
local t=as()
if not t or fw-dp>(desistir or 30)then
break
end
while aO[bJ]do
local ev=aO[bJ]
if ev.m.feita or ev.m.ordem~=ev.ordem then
bJ=bJ+1
elseif dB>ev.ordem+15 then
fZ(ev.m)
dh=dh+1
bJ=bJ+1
else
break
end
end
local ic=bF>0 and math.max(0.7,iM*2.5)or 2
if fw-dp>ic and fw-gY>ic then
for i=bJ,#aO do
local ev=aO[i]
if not ev.m.feita and ev.m.ordem==ev.ordem then
fZ(ev.m)
end
end
bJ,gY=#aO+1,fw
end
if aI>bL and not dd[vez]and bJ>#aO and#fN>0 then
dd,vez,fN=fN,1,{}
task.wait(0.3)
end
if fw-cT>0.5 then
if dh>dT*0.3 then
hG=math.max(60,hG*0.6)
else
hG=math.min(teto or 1000,hG*1.2)
end
cT,dT,dh=fw,0,0
end
if t then
be=math.min(be+dt*hG,20)
local aj,cm=fx(),os.clock()
ce.FilterDescendantsInstances=aj
while be>=1 and#aO-bJ<500 and os.clock()-cm<0.005 do
local m
if dd[vez]then
m,vez=dd[vez],vez+1
elseif aI<=bL then
m=lote[aI]
if m.porCamada and not m.fixo and m.onda~=eg then
if bJ<=#aO then break end
eg=m.onda
end
aI=aI+1
else
break
end
if not m.feita then
iV(m,t,aj)
be=be-1
end
end
end
dt=aY.Heartbeat:Wait()
end
end)
gO:Disconnect()
if not ok then warn("[Construtor] "..tostring(fc))end
return bF
end
local function ew(et)
if not as()or not workspace:FindFirstChild("Planks")then return false end
cl()
if not aJ or not fR then return false end
local a,b=gM()
local aa={}
eP(aa,a,b,aL,0,0,eX())
for _,m in ipairs(aa)do m.fixo=ar.ligado end
local n=dF(aa,eS or fB,function()
return ak and et==dD and not dw and as()~=nil
end,nil,3)
if ar.ligado and n==#aa then ar.pilha=ar.pilha+ad end
return n==#aa
end
local function fp(et)
local planks=workspace:FindFirstChild("Planks")
if not planks or not centro then task.wait(0.3)return end
local bb,aH,be=0,0,1
local aI,fT=nil,os.clock()
local dq,gU,aE={},{},1
local gO=planks.ChildAdded:Connect(function(p)
task.defer(function()
if not p:IsA("BasePart")then return end
for i,af in ipairs(gU)do
if Vector2.new(p.Position.X-af.X,p.Position.Z-af.Z).Magnitude<1 then
dq[i]=p
bb=math.max(bb-1,0)
aH=aH+1
fT=os.clock()
if aH%5==0 or aH<5 then ai("Madeiras: "..aH)end
break
end
end
end)
end)
local function es()
return ak and et==dD and dw and bZ and as()~=nil
end
local ok,fc=pcall(function()
while es()do
local dt=aY.Heartbeat:Wait()
be=math.min(be+dt*bQ*3,math.max(3,bQ/10))
if bb>0 and os.clock()-fT>1.2 then
bb,aI,dq=0,nil,{}
ai("Sincronizando...")
end
while be>=1 and bb<8*aE and es()do
if not aI then
cl()
aI=aJ
end
if not aI or not fR then
aI=nil
task.wait(0.2)
break
end
local a,b=gM(aI)
local aa={}
eP(aa,a,b,aL,0,0,eX())
aE=#aa
if bb==0 then fT=os.clock()end
for i,m in ipairs(aa)do
gU[i]=(m.a+m.b)/2
local bT=not ar.ligado and dq[i]and dq[i].Parent and dq[i]
as().BuildPlank:FireServer(m.a,m.b,bT or eS,bT or fB,aL)
bb=bb+1
end
for i=#gU,#aa+1,-1 do gU[i],dq[i]=nil,nil end
aI=aI+ad
if ar.ligado then ar.pilha=ar.pilha+ad end
be=be-1
end
end
end)
gO:Disconnect()
if not ok then warn("[Construtor] "..tostring(fc))task.wait(0.5)end
end
local function df(bw)
if bw and cM then ai("Espere a construção terminar")return end
ak=bw
dD=dD+1
local et=dD
if not bw then eQ(false)ai("Parado")return end
eQ(true)
ar.pilha=0
task.spawn(function()
local aH=0
while ak and et==dD do
if not bZ then
ai("Ligue a guia primeiro")
task.wait(0.2)
elseif not as()then
ai("Segure o martelo")
task.wait(0.2)
elseif dw then
fp(et)
task.wait()
else
local cm=os.clock()
local ok,jg=pcall(ew,et)
if et~=dD then break end
if ok and jg then
aH=aH+1
ai("Madeiras: "..aH)
local dP=1/bQ-(os.clock()-cm)
if dP>0 then task.wait(dP)end
else
ai("Não aceitou, tentando...")
task.wait(0.4)
end
end
end
end)
end
local function fj(bw)
bZ=bw
if bw then
eW()
else
if aQ then aQ:Destroy()aQ=nil end
centro,aJ=nil,nil
end
end
local ac={
casa={nome="Casa",chao=true,largura=10,altura=10,grossura=4,frente=false,frenteDist=12},
plataforma={nome="Plataforma",largura=12,camadas=5,frente=false,frenteDist=12},
escada={nome="Escada",largura=8,altura=10,comprimento=20,camadas=1,frente=false,frenteDist=12},
corredor={nome="Corredor",largura=8,altura=10,comprimento=24,grossura=2,chao=1,teto=true,frente=false,frenteDist=12},
bola={nome="Esfera",entrada=true,lisa=true,raio=8,grossura=1,frente=false,frenteDist=12,entradaLargura=4,entradaAltura=6},
}
for _,p in pairs(ac)do p.previa,p.partes,p.pasta=false,{},nil end
ac.casa.viraPorta,ac.bola.viraPorta=true,true
ac.casa.janela=true
ac.casa.janelaLargura=4
ac.casa.janelaAltura=4
ac.casa.janelaAlturaPe=3
local function aE(bd)
return math.max(1,math.ceil(bd/eX()-0.001))
end
local function iF(p)
local bS=aB.Character
local bk=bS and bS:FindFirstChild("HumanoidRootPart")
if not bk then return nil end
local gd=workspace.CurrentCamera.CFrame.LookVector
local fi=Vector3.new(gd.X,0,gd.Z)
if fi.Magnitude<0.01 then return nil end
local dir=fi.Unit
local gN=bk.Position
if p and p.frente then
local az=0
if p==ac.casa or p==ac.plataforma then az=p.largura/2 end
if p==ac.corredor then az=p.comprimento/2 end
if p==ac.bola then az=p.raio end
if p==ac.gef then az=p.largura/2 end
if p.meia then az=p.meia end
if p==ac.letra then az=p.fundura end
if p==ac.predio then
local h,d=p.medidas()
az=math.max(h,d)
end
local im=math.max(p.frenteDist or 12,az>0 and az+2 or 0)
gN=bk.Position+dir*im
end
local ag,bO
if ar.ligado then
ag=bk.Position.Y-3+ar.altura
bO=ar.chao(bk.Position)
else
ag,bO=bW(gN)
if not ag then ag,bO=bW(bk.Position)end
if not ag then return nil end
end
if p and p.frente and p.viraPorta then dir=-dir end
return gN,dir,ag,bO
end
local function aC(af,f,x,y,z)
local r=f:Cross(aL).Unit
return Vector3.new(af.X+r.X*x+f.X*z,y,af.Z+r.Z*x+f.Z*z)
end
local function co(aa,a,b,av,onda,emFila)
eP(aa,a,b,av,onda,0,eX(),emFila)
end
local function cN(p)
return math.min(p.grossura,p.largura-2)
end
local function fE(p,ag)
local JW=math.min(p.janelaLargura or 4,p.largura-4)
local JH=math.min(p.janelaAltura or 4,p.altura-4)
if not p.janela or JW<1 or JH<1 then return nil end
local y0=ag+(p.janelaAlturaPe or 3)
local ax,dc
for i=0,p.altura/2-1 do
local y=ag+0.5+2*i
if y>=y0 and y<=y0+JH then
ax=ax or i
dc=i
end
end
if not ax then return nil end
return ax,dc,JW/2
end
function ac.casa.plano(af,f,ag)
local p=ac.casa
local r=f:Cross(aL).Unit
local G,h,an=cN(p),p.largura/2,p.altura/2
local e=h-G*ad
local aa={}
local function aR(x1,z1,x2,z2,y,av,onda)
co(aa,aC(af,f,x1,y,z1),aC(af,f,x2,y,z2),av,onda)
end
if p.chao then
for k=0,h-1 do
local x=-h+1+2*k
co(aa,aC(af,f,x,ag,-h),aC(af,f,x,ag,h),aL,-1000,true)
end
end
local ax,dc,meia=fE(p,ag)
local dO=ax and math.min(meia,e-bz)or 0
local dS=nil
if ax and dc-ax>=2 then dS=math.floor((ax+dc)/2)end
for i=0,an-1 do
local y=ag+0.5+2*i
local dH=ax and i>=ax and i<=dc and i~=dS
for c=0,G-1 do
local z=e+c*ad
if i<3 then
aR(-h,z,-2,z,y,f,i)
aR(2,z,h,z,y,f,i)
else
aR(-h,z,h,z,y,f,i)
end
if dH then
aR(-h,-z,-meia,-z,y,-f,i)
aR(meia,-z,h,-z,y,-f,i)
if meia>=2 then aR(-0.55,-z,0.55,-z,y,-f,i)end
else
aR(-h,-z,h,-z,y,-f,i)
end
for _,s in ipairs({-1,1})do
local x,av=z*s,r*s
if dH and dO>=0.5 then
aR(x,-e,x,-dO,y,av,i)
aR(x,dO,x,e,y,av,i)
if dO>=2 then aR(x,-0.55,x,0.55,y,av,i)end
else
aR(x,-e,x,e,y,av,i)
end
end
end
end
for c=0,G-1 do
local y=ag+p.altura+(c-1)*ad
for k=0,h-1 do
local x=-h+1+2*k
co(aa,aC(af,f,x,y,-h),aC(af,f,x,y,h),aL,an+c,true)
end
end
return aa
end
function ac.casa.total()
local p=ac.casa
local G,h,an=cN(p),p.largura/2,p.altura/2
local eD,bY=aE(p.largura),aE(h-2)
local bi=aE(p.largura-2*G*ad)
local fL=3*2*bY+(an-3)*eD+an*eD+an*2*bi
return G*fL+G*h*eD+(p.chao and h*eD or 0)
end
local function al(aa,af,f,x1,x2,y1,y2,z1,z2)
table.insert(aa,{
centro=aC(af,f,(x1+x2)/2,(y1+y2)/2,(z1+z2)/2),
tamanho=Vector3.new(x2-x1,y2-y1,z2-z1),
direcao=f,
})
end
function ac.casa.caixas(af,f,ag)
local p=ac.casa
local T,h=cN(p)*ad,p.largura/2
local e=h-T
local aJ,aq,bY=ag-0.5,ag+p.altura-0.5,ag+5.5
local aa={}
al(aa,af,f,-h,-2,aJ,bY,e,h)
al(aa,af,f,2,h,aJ,bY,e,h)
if aq>bY then al(aa,af,f,-h,h,bY,aq,e,h)end
al(aa,af,f,-h,h,aJ,aq,-h,-e)
al(aa,af,f,-h,-e,aJ,aq,-e,e)
al(aa,af,f,e,h,aJ,aq,-e,e)
al(aa,af,f,-h,h,aq,aq+T,-h,h)
if p.chao then al(aa,af,f,-h,h,ag,ag+ad,-h,h)end
local ax,dc,meia=fE(p,ag)
if ax then
local y0,y1=ag-0.5+2*ax,ag+1.5+2*dc
al(aa,af,f,-meia,meia,y0,y1,-h,-e)
local bi=math.min(meia,e-bz)
if bi>=0.5 then
al(aa,af,f,-h,-e,y0,y1,-bi,bi)
al(aa,af,f,e,h,y0,y1,-bi,bi)
end
end
return aa
end
function ac.plataforma.plano(af,f,ag)
local p=ac.plataforma
local h=p.largura/2
local aa={}
for c=0,p.camadas-1 do
local y=ag+c*ad
for k=0,h-1 do
local x=-h+1+2*k
co(aa,aC(af,f,x,y,-h),aC(af,f,x,y,h),aL,c,true)
end
end
return aa
end
function ac.plataforma.total()
local p=ac.plataforma
return p.camadas*(p.largura/2)*aE(p.largura)
end
function ac.plataforma.caixas(af,f,ag)
local p=ac.plataforma
local h=p.largura/2
local aa={}
al(aa,af,f,-h,h,ag,ag+p.camadas*ad,-h,h)
return aa
end
local fM=2
local function cX(p)
local bd=math.sqrt(p.comprimento^2+p.altura^2)
return bd,ad*bd/p.comprimento
end
function ac.escada.plano(af,f,ag)
local p=ac.escada
local h=p.largura/2
local _,cQ=cX(p)
local aa={}
for c=0,p.camadas-1 do
local y=ag+c*cQ
for k=0,h-1 do
local x=-h+1+2*k
co(aa,aC(af,f,x,y,fM),
aC(af,f,x,y+p.altura,fM+p.comprimento),aL,c,true)
end
end
return aa
end
function ac.escada.total()
local p=ac.escada
return p.camadas*(p.largura/2)*aE((cX(p)))
end
function ac.escada.caixas(af,f,ag)
local p=ac.escada
local bd,cQ=cX(p)
local a=aC(af,f,0,ag,fM)
local b=aC(af,f,0,ag+p.altura,fM+p.comprimento)
local jp=ad/2+(p.camadas-1)*cQ/2
return{{
centro=(a+b)/2+aL*jp,
tamanho=Vector3.new(p.largura,p.camadas*ad,bd),
direcao=(b-a).Unit,
}}
end
local function bn(p)
return math.max(1,math.min(p.grossura,math.floor((p.largura-2)/(2*ad))))
end
function ac.corredor.plano(af,f,ag)
local p=ac.corredor
local r=f:Cross(aL).Unit
local G=bn(p)
local h=p.largura/2
local an=math.max(1,math.ceil(p.altura/2))
local e=h-G*ad
local bd=p.comprimento
local z0,z1=-bd/2,bd/2
local aa={}
local function aR(x1,z1p,x2,z2p,y,av,onda)
co(aa,aC(af,f,x1,y,z1p),aC(af,f,x2,y,z2p),av,onda)
end
for i=0,an-1 do
local y=ag+0.5+2*i
for c=0,G-1 do
local x=e+c*ad
aR(-x,z0,-x,z1,y,-r,i)
aR(x,z0,x,z1,y,r,i)
end
end
if p.teto then
for c=0,G-1 do
local y=ag+p.altura+(c-1)*ad
for k=0,math.ceil(bd/aF)-1 do
local z=z0+1+2*k
co(aa,aC(af,f,-h,y,z),aC(af,f,h,y,z),aL,an+c,true)
end
end
end
if p.chao and p.chao>0 then
local di=math.max(1,math.ceil(p.largura/aF))
local cQ=p.largura/di
for c=0,p.chao-1 do
local y=ag+0.5+c*ad
for i=0,di-1 do
local jf=-h+cQ*(i+0.5)
co(aa,
aC(af,f,jf,y,z0),
aC(af,f,jf,y,z1),
aL,100000+c*1000+i,false)
end
end
end
return aa
end
function ac.corredor.total()
local p=ac.corredor
local G=bn(p)
local an=math.max(1,math.ceil(p.altura/2))
local di=math.max(1,math.ceil(p.largura/aF))
local fy=aE(p.comprimento)
local fL=2*G*an*fy
local teto=p.teto and(G*math.ceil(p.comprimento/aF)*aE(p.largura))or 0
local chao=(p.chao or 0)*di*fy
return fL+teto+chao
end
function ac.corredor.caixas(af,f,ag)
local p=ac.corredor
local G=bn(p)
local T=G*ad
local h=p.largura/2
local bd=p.comprimento
local z0,z1=-bd/2,bd/2
local aJ=ag-0.5
local aq=ag+p.altura-0.5
local aa={}
al(aa,af,f,-h,-h+T,aJ,aq,z0,z1)
al(aa,af,f,h-T,h,aJ,aq,z0,z1)
if p.teto then
al(aa,af,f,-h,h,aq,aq+T,z0,z1)
end
if p.chao and p.chao>0 then
al(aa,af,f,-h,h,aJ,aJ+p.chao*ad,z0,z1)
end
return aa
end
local eT=0.7
local function gg(R)
local de,n={},math.floor(R/ad*2)
for k=1,n do
local d=(k-0.5)*ad-R
de[k]=math.sqrt(math.max(R*R-d*d,0))
end
for k=2,n do de[k]=math.min(de[k],de[k-1]+eT)end
for k=n-1,1,-1 do de[k]=math.min(de[k],de[k+1]+eT)end
return de
end
function ac.bola.degraus(af,f,ag)
local p=ac.bola
local r=f:Cross(aL).Unit
local G=math.max(1,p.grossura)
local cA=(p.entradaLargura or 4)/2
local cW=p.entradaAltura or 6
local de=gg(p.raio)
local aa={}
local dC={}
local function madeira(a,b,onda)
local bX=#aa
co(aa,a,b,aL,onda,false)
for i=bX+1,#aa do aa[i].porCamada=true end
end
for k,raio in ipairs(de)do
local y=ag+(k-1)*ad
local he=(k-0.5)*ad<cW
for c=0,G-1 do
local rr=raio+c*aF
local n=math.max(6,math.ceil(2*math.pi*rr/2.5))
local function eE(j)
local ang=-math.pi/2+j/n*math.pi*2
return rr*math.cos(ang),rr*math.sin(ang)
end
local function hc(x,z)
return Vector3.new(af.X+r.X*x+f.X*z,y,af.Z+r.Z*x+f.Z*z)
end
local ik,jk=nil,nil
for j=0,n-1 do
local x1,z1=eE(j)
local x2,z2=eE(j+1)
local hP=p.entrada and z1+z2>0 and math.min(x1,x2)<cA and math.max(x1,x2)>-cA
if hP and(he or not dC[c])then
ik=ik or hc(x1,z1)
jk=hc(x2,z2)
else
madeira(hc(x1,z1),hc(x2,z2),k*10)
end
end
if not he and not dC[c]then
dC[c]=true
if ik then madeira(ik,jk,k*10+1)end
end
end
if k==1 or k==#de then
local x=r*raio
local c=Vector3.new(af.X,y,af.Z)
madeira(c-x,c+x,k*10+2)
end
end
return aa
end
function ac.bola.liso(af,f,ag)
local p=ac.bola
local r=f:Cross(aL).Unit
local G=math.max(1,p.grossura)
local cA=(p.entradaLargura or 4)/2
local cW=p.entradaAltura or 6
local aa={}
local eU={}
for c=0,G-1 do
local R=p.raio+c*ad
local centro=Vector3.new(af.X,ag+p.raio+0.5,af.Z)
local hw=math.ceil(math.pi*R/1.5)
eU={}
for k=0,hw do
local ang=math.pi*k/hw
local y=centro.Y-R*math.cos(ang)
local cz={}
local function madeira(a,b,av)
local bX=#aa
co(aa,a,b,av,c*10000+k,false)
for i=bX+1,#aa do
aa[i].porCamada=true
table.insert(cz,aa[i])
end
end
if k==0 or k==hw then
local yy=(k==0)and(centro.Y-R-0.5)or y
local fF=Vector3.new(centro.X,yy,centro.Z)
madeira(fF-r,fF+r,aL)
else
local rr=R*math.sin(ang)
local n=math.max(8,math.ceil(2*math.pi*rr/1.8))
for j=0,n-1 do
local a1=-math.pi/2+j/n*math.pi*2
local a2=-math.pi/2+(j+1)/n*math.pi*2
local x1,z1=rr*math.cos(a1),rr*math.sin(a1)
local x2,z2=rr*math.cos(a2),rr*math.sin(a2)
local a=Vector3.new(centro.X+r.X*x1+f.X*z1,y,centro.Z+r.Z*x1+f.Z*z1)
local b=Vector3.new(centro.X+r.X*x2+f.X*z2,y,centro.Z+r.Z*x2+f.Z*z2)
local bY=p.entrada and z1+z2>0 and math.min(x1,x2)<cA and math.max(x1,x2)>-cA
and y>ag+0.8 and y<ag+cW+0.7
if not bY then
madeira(a,b,((a+b)/2-centro).Unit)
end
end
end
local cD={}
for _,m in ipairs(eU)do table.insert(cD,m)end
for _,m in ipairs(cz)do table.insert(cD,m)end
for _,m in ipairs(cz)do
if k>0 then m.vizinhos=cD end
end
eU=cz
end
end
return aa
end
function ac.bola.plano(af,f,ag)
if ac.bola.lisa then return ac.bola.liso(af,f,ag)end
return ac.bola.degraus(af,f,ag)
end
function ac.bola.total()
local p=ac.bola
return math.floor(8*p.raio*p.raio*math.max(1,p.grossura))
end
function ac.bola.caixas(af,f,ag)
local p=ac.bola
local R=p.raio
return{{
centro=Vector3.new(af.X,ag+R,af.Z),
tamanho=Vector3.new(R*2,R*2,R*2),
direcao=f,
}}
end
do
local p={nome="Jaula",largura=24,altura=16,espaco=2,grossura=2,
teto=true,chao=false,frente=false,frenteDist=20}
p.previa,p.partes,p.pasta=false,{},nil
ac.gef=p
local function fo(h)
local n=math.max(2,math.floor((p.largura-2)/(p.espaco+2))+1)
local t={}
for i=0,n-1 do t[i+1]=-h+1+(p.largura-2)*i/(n-1)end
return t
end
local function aS(aa,a,b,av,onda,emFila)
local bX=#aa
co(aa,a,b,av,onda,emFila)
for i=bX+1,#aa do aa[i].porCamada=true end
end
local function iK(f,fn)
local r=f:Cross(aL).Unit
local h=p.largura/2
local t=fo(h)
for c=0,p.grossura-1 do
local e=h-p.grossura*ad+c*ad
for i,v in ipairs(t)do
fn(v,e,f)
fn(v,-e,-f)
if i>1 and i<#t then
fn(e,v,r)
fn(-e,v,-r)
end
end
end
end
function p.plano(af,f,ag)
local h,aq=p.largura/2,ag+p.altura
local aa={}
local function pt(x,y,z)return aC(af,f,x,y,z)end
if p.chao then
for k=0,h-1 do
local x=-h+1+2*k
aS(aa,pt(x,ag,-h),pt(x,ag,h),aL,-1000,true)
end
end
iK(f,function(x,z,fora)
aS(aa,pt(x,ag,z),pt(x,aq,z),fora,0,true)
end)
aS(aa,pt(-h,aq,h-1),pt(h,aq,h-1),aL,1000,true)
aS(aa,pt(-h,aq,-h+1),pt(h,aq,-h+1),aL,1000,true)
aS(aa,pt(h-1,aq,-h+2),pt(h-1,aq,h-2),aL,1500,true)
aS(aa,pt(-h+1,aq,-h+2),pt(-h+1,aq,h-2),aL,1500,true)
if p.teto then
for k=0,h-1 do
local z=-h+1+2*k
aS(aa,pt(-h,aq+ad,z),pt(h,aq+ad,z),aL,2000,true)
end
end
for _,m in ipairs(aa)do
if m.onda>=1000 then m.vizinhos=aa end
end
return aa
end
function p.total()
local n=#fo(p.largura/2)
local t=(4*n-4)*p.grossura*aE(p.altura)+4*aE(p.largura)
local iE=(p.largura/2)*aE(p.largura)
return t+(p.teto and iE or 0)+(p.chao and iE or 0)
end
function p.caixas(af,f,ag)
local h,aq,T=p.largura/2,ag+p.altura,p.grossura*ad
local aa={}
local t=fo(h)
local function dS(x1,x2,z1,z2)al(aa,af,f,x1,x2,ag,aq,z1,z2)end
for i,v in ipairs(t)do
dS(v-1,v+1,h-T,h)
dS(v-1,v+1,-h,-h+T)
if i>1 and i<#t then
dS(h-T,h,v-1,v+1)
dS(-h,-h+T,v-1,v+1)
end
end
if p.teto then al(aa,af,f,-h,h,aq,aq+1,-h,h)end
if p.chao then al(aa,af,f,-h,h,ag,ag+ad,-h,h)end
return aa
end
end
do
local p={nome="Letra",texto="P",tamanho=2,fundura=1,frente=true,frenteDist=16}
p.previa,p.partes,p.pasta=false,{},nil
ac.letra=p
local jl={
A="01110 10001 10001 11111 10001 10001 10001",B="11110 10001 10001 11110 10001 10001 11110",
C="01111 10000 10000 10000 10000 10000 01111",D="11110 10001 10001 10001 10001 10001 11110",
E="11111 10000 10000 11110 10000 10000 11111",F="11111 10000 10000 11110 10000 10000 10000",
G="01111 10000 10000 10111 10001 10001 01111",H="10001 10001 10001 11111 10001 10001 10001",
I="11111 00100 00100 00100 00100 00100 11111",J="00111 00010 00010 00010 00010 10010 01100",
K="10001 10010 10100 11000 10100 10010 10001",L="10000 10000 10000 10000 10000 10000 11111",
M="10001 11011 10101 10101 10001 10001 10001",N="10001 11001 11001 10101 10011 10011 10001",
O="01110 10001 10001 10001 10001 10001 01110",P="11110 10001 10001 11110 10000 10000 10000",
Q="01110 10001 10001 10001 10101 10010 01101",R="11110 10001 10001 11110 10100 10010 10001",
S="01111 10000 10000 01110 00001 00001 11110",T="11111 00100 00100 00100 00100 00100 00100",
U="10001 10001 10001 10001 10001 10001 01110",V="10001 10001 10001 10001 10001 01010 00100",
W="10001 10001 10001 10101 10101 11011 10001",X="10001 10001 01010 00100 01010 10001 10001",
Y="10001 10001 01010 00100 00100 00100 00100",Z="11111 00001 00010 00100 01000 10000 11111",
["0"]="01110 10001 10011 10101 11001 10001 01110",["1"]="00100 01100 00100 00100 00100 00100 01110",
["2"]="01110 10001 00001 00010 00100 01000 11111",["3"]="11110 00001 00001 01110 00001 00001 11110",
["4"]="00010 00110 01010 10010 11111 00010 00010",["5"]="11111 10000 11110 00001 00001 10001 01110",
["6"]="00110 01000 10000 11110 10001 10001 01110",["7"]="11111 00001 00010 00100 01000 01000 01000",
["8"]="01110 10001 10001 01110 10001 10001 01110",["9"]="01110 10001 10001 01111 00001 00010 01100",
["!"]="00100 00100 00100 00100 00100 00000 00100",["?"]="01110 10001 00001 00010 00100 00000 00100",
["-"]="00000 00000 00000 11111 00000 00000 00000",["+"]="00000 00100 00100 11111 00100 00100 00000",
["."]="00000 00000 00000 00000 00000 00000 00100",
}
local il={["á"]="a",["à"]="a",["â"]="a",["ã"]="a",["é"]="e",["ê"]="e",
["í"]="i",["ó"]="o",["ô"]="o",["õ"]="o",["ú"]="u",["ç"]="c",
["Á"]="A",["À"]="A",["Â"]="A",["Ã"]="A",["É"]="E",["Ê"]="E",
["Í"]="I",["Ó"]="O",["Ô"]="O",["Õ"]="O",["Ú"]="U",["Ç"]="C"}
local function fv()
local t=p.texto
for com,sem in pairs(il)do t=string.gsub(t,com,sem)end
t=string.upper(t)
local g,largura={},0
for py=0,6 do g[py]={}end
for i=1,#t do
local ch=string.sub(t,i,i)
local hj=jl[ch]
if hj then
if largura>0 then largura=largura+1 end
local dQ=0
for pontos in string.gmatch(hj,"%d+")do
for c=1,5 do
if string.sub(pontos,c,c)=="1"then g[6-dQ][largura+c-1]=true end
end
dQ=dQ+1
end
largura=largura+5
elseif ch==" "and largura>0 then
largura=largura+3
end
end
return g,largura
end
local function aw(dQ,largura,fn)
local aU=nil
for c=0,largura do
local iz=c<largura and dQ[c]
if iz and not aU then
aU=c
elseif not iz and aU then
fn(aU,c-1)
aU=nil
end
end
end
local function ordem(g,largura)
local cP,eq={},{}
for py=0,6 do cP[py],eq[py]={},{}end
local jd={{0,1},{0,-1},{1,0},{-1,0}}
local iN={{1,1},{-1,1},{1,-1},{-1,-1}}
local dR,n={},0
for c=0,largura-1 do
if g[0][c]then
cP[0][c]=0
dR[#dR+1]={c,0}
end
end
local function cD(lados)
local dv={}
for _,q in ipairs(dR)do
for _,d in ipairs(lados)do
local c,py=q[1]+d[1],q[2]+d[2]
if g[py]and g[py][c]then
if not cP[py][c]then
cP[py][c]=n+1
eq[py][c]=d[2]<0
dv[#dv+1]={c,py}
elseif cP[py][c]==n+1 and d[2]>=0 then
eq[py][c]=false
end
end
end
end
return dv
end
while true do
local dv=cD(jd)
if#dv==0 then dv=cD(iN)end
for py=0,6 do
for c=0,largura-1 do
if#dv==0 and g[py][c]and not cP[py][c]then
cP[py][c]=n+1
dv[1]={c,py}
end
end
end
if#dv==0 then return cP,eq end
for _,q in ipairs(dv)do dR[#dR+1]=q end
n=n+1
end
end
function p.plano(af,f,ag)
local g,largura=fv()
local cP,eq=ordem(g,largura)
local S=p.tamanho
local x0=-largura*S/2
local camadas=math.floor(S/ad)
local aa={}
for py=0,6 do
local c=0
while c<largura do
if g[py][c]then
local fim=c
while fim+1<largura and g[py][fim+1]and cP[py][fim+1]==cP[py][c]
and eq[py][fim+1]==eq[py][c]do
fim=fim+1
end
for l=0,camadas-1 do
local y=ag+py*S+l*ad
local cQ=eq[py][c]and(camadas-1-l)or l
for d=0,p.fundura-1 do
local z=(d-(p.fundura-1)/2)*aF
local bX=#aa
co(aa,aC(af,f,x0+c*S,y,z),aC(af,f,x0+(fim+1)*S,y,z),
aL,cP[py][c]*camadas+cQ,false)
for i=bX+1,#aa do aa[i].porCamada=true end
end
end
c=fim+1
else
c=c+1
end
end
end
table.sort(aa,function(a,b)return a.onda<b.onda end)
for _,m in ipairs(aa)do m.vizinhos=aa end
return aa
end
function p.total()
return#p.texto*14*math.floor(p.tamanho/ad)*p.fundura
end
function p.caixas(af,f,ag)
local g,largura=fv()
local S,iC=p.tamanho,p.fundura*aF/2
local x0=-largura*S/2
local aa={}
for py=0,6 do
aw(g[py],largura,function(c1,c2)
al(aa,af,f,x0+c1*S,x0+(c2+1)*S,ag+py*S,ag+(py+1)*S,-iC,iC)
end)
end
return aa
end
end
do
local p={nome="Prédio",andares=3,largura=20,comprimento=24,altura=10,grossura=2,
rampa=4,janela=true,chao=true,frente=true,frenteDist=16,viraPorta=true}
p.previa,p.partes,p.pasta=false,{},nil
ac.predio=p
local io=4
function p.medidas()
local T=math.min(p.grossura,4)*ad
local E=p.rampa
local W=math.max(p.largura,4*math.ceil((2*(E+T)+6)/4))
local D=math.max(p.comprimento,p.altura+10+2*math.ceil(T))
return W/2,D/2,T,E,D/2-T-io
end
local function aw(a,b,buracos,fn)
local ini=a
for _,v in ipairs(buracos)do
if v[1]-ini>=bz then fn(ini,v[1])end
ini=math.max(ini,v[2])
end
if b-ini>=bz then fn(ini,b)end
end
local function fQ(meia)
if meia*2>=20 then
local c=meia/2
return{{-c-2,-c+2},{c-2,c+2}}
end
return{{-2,2}}
end
local function fb(r)
local bi=(r%2==0)and-1 or 1
return bi,-bi
end
local function dx(r,ag)
local y0=(r==0)and ag or(ag+r*p.altura-0.5)
return y0,ag+(r+1)*p.altura-0.5
end
function p.plano(af,f,ag)
local h,d,T,E,zr=p.medidas()
local r=f:Cross(aL).Unit
local H,N=p.altura,p.andares
local G=math.min(p.grossura,4)
local ex,ez=h-T,d-T
local an=H/2
local j1=math.max(1,math.min(2,an-3))
local aa={}
local function bT(a,b,av,onda,emFila)
local bX=#aa
co(aa,a,b,av,onda,emFila)
for i=bX+1,#aa do aa[i].porCamada=true end
return bX
end
local function pt(x,y,z)return aC(af,f,x,y,z)end
if p.chao then
for k=0,h-1 do
local x=-h+1+2*k
bT(pt(x,ag,-d),pt(x,ag,d),aL,-1000,true)
end
end
for andar=0,N-1 do
for i=0,an-1 do
local y=ag+andar*H+0.5+2*i
local onda=andar*1000+i
local fG=p.janela and i>=j1 and i<=j1+1
local cH,hH,ix={},{},{}
if fG then
cH,hH,ix=fQ(h),fQ(h),fQ(ez)
end
if andar==0 then
cH={}
if i<3 then cH={{-2,2}}end
if fG then
local c,hh=(h+2)/2,math.min(4,h-5)/2
local bY=(i<3)and{-2,2}or nil
cH={{-c-hh,-c+hh}}
if bY then table.insert(cH,bY)end
table.insert(cH,{c-hh,c+hh})
end
end
for c=0,G-1 do
local z=ez+c*ad
local x=ex+c*ad
aw(-h,h,cH,function(a,b)bT(pt(a,y,z),pt(b,y,z),f,onda)end)
aw(-h,h,hH,function(a,b)bT(pt(a,y,-z),pt(b,y,-z),-f,onda)end)
for _,s in ipairs({-1,1})do
aw(-ez,ez,ix,function(a,b)
bT(pt(x*s,y,a),pt(x*s,y,b),r*s,onda)
end)
end
end
end
local fJ=ag+(andar+1)*H-0.5
local bi=fb(andar)
for k=0,h-1 do
local x=-h+1+2*k
local hY=andar<N-1 and(x*bi+1)>(ex-E)+0.01 and(x*bi-1)<ex-0.01
local onda=andar*1000+500
local bX=#aa
if hY then
bT(pt(x,fJ,-d),pt(x,fJ,-zr),aL,onda,true)
bT(pt(x,fJ,d),pt(x,fJ,zr),aL,onda,true)
else
bT(pt(x,fJ,-d),pt(x,fJ,d),aL,onda,true)
end
for i=bX+1,#aa do aa[i].vizinhos=aa end
end
if andar<N-1 then
local _,dM=fb(andar)
local y0,y1=dx(andar,ag)
for k=0,E/2-1 do
local x=bi*(ex-1-2*k)
local bX=#aa
bT(pt(x,y0,-zr*dM),pt(x,y1,zr*dM),aL,andar*1000+600,true)
for i=bX+1,#aa do aa[i].vizinhos=aa end
end
end
end
table.sort(aa,function(a,b)return a.onda<b.onda end)
return aa
end
function p.total()
local h,d=p.medidas()
local aR=4*(p.altura/2)*math.min(p.grossura,4)*aE(2*math.max(h,d))
return p.andares*(aR+h*aE(2*d)+p.rampa/2)
end
function p.caixas(af,f,ag)
local h,d,T,E,zr=p.medidas()
local H,N=p.altura,p.andares
local ex,ez=h-T,d-T
local aa={}
for andar=0,N-1 do
local aJ,aq=ag+andar*H-0.5,ag+(andar+1)*H-0.5
if andar==0 then
al(aa,af,f,-h,-2,aJ,aq,ez,d)
al(aa,af,f,2,h,aJ,aq,ez,d)
al(aa,af,f,-2,2,ag+5.5,aq,ez,d)
if p.chao then al(aa,af,f,-h,h,ag,ag+ad,-d,d)end
else
al(aa,af,f,-h,h,aJ,aq,ez,d)
end
al(aa,af,f,-h,h,aJ,aq,-d,-ez)
al(aa,af,f,-h,-ex,aJ,aq,-ez,ez)
al(aa,af,f,ex,h,aJ,aq,-ez,ez)
local bi,dM=fb(andar)
if andar<N-1 then
local bm=bi*(ex-E)
al(aa,af,f,math.min(bm,-bi*h),math.max(bm,-bi*h),
aq,aq+ad,-d,d)
local a1,a2=math.min(bm,bi*h),math.max(bm,bi*h)
al(aa,af,f,a1,a2,aq,aq+ad,-d,-zr)
al(aa,af,f,a1,a2,aq,aq+ad,zr,d)
local y0,y1=dx(andar,ag)
local x=bi*(ex-E/2)
local a=aC(af,f,x,y0,-zr*dM)
local b=aC(af,f,x,y1,zr*dM)
table.insert(aa,{
centro=(a+b)/2+aL*(ad/2),
tamanho=Vector3.new(E,ad,(b-a).Magnitude),
direcao=(b-a).Unit,
})
else
al(aa,af,f,-h,h,aq,aq+ad,-d,d)
end
end
return aa
end
end
local function ej(bB,nomeBoneco,ID,alturaInicial,palavra,serve)
local p={nome=nomeBoneco,altura=alturaInicial,giro=0,frente=true,frenteDist=20,
viraPorta=true,meia=10,pronto="",previa=false,partes={},semContorno=true,ritmo=400}
ac[bB]=p
local original=nil
local function eI()
local gR={workspace}
pcall(function()table.insert(gR,game:GetService("ReplicatedStorage"))end)
for _,raiz in ipairs(gR)do
for _,d in ipairs(raiz:GetDescendants())do
if d:IsA("Model")or d:IsA("MeshPart")then
local nome=string.gsub(string.lower(d.Name),"[%s_%-]","")
if serve(nome)then return d end
end
end
end
return nil
end
local function gj()
if original then return original end
local ok,aa=pcall(function()return game:GetObjects("rbxassetid://"..ID)end)
if not(ok and aa and aa[1])then
ok,aa=pcall(function()
return{game:GetService("InsertService"):LoadAsset(tonumber(ID))}
end)
end
if not(ok and aa and aa[1])then
local gC=eI()
if not gC then return nil end
gC.Archivable=true
aa={gC:Clone()}
end
original=Instance.new("Model")
for _,ev in ipairs(aa)do ev.Parent=original end
for _,d in ipairs(original:GetDescendants())do
if d:IsA("LuaSourceContainer")then
d:Destroy()
elseif d:IsA("BasePart")then
if d.Transparency>=0.95 then
d:Destroy()
else
d.Anchored,d.CanCollide,d.CanTouch,d.CanQuery=true,false,false,true
end
end
end
return original
end
local function hK(ini,dir,bd,aN)
local aa,gn={},0
for _=1,16 do
if gn>=bd then break end
local hit=workspace:Raycast(ini+dir*gn,dir*(bd-gn),aN)
if not hit then break end
local t=(hit.Position-ini):Dot(dir)
table.insert(aa,t)
gn=math.max(t,gn)+bd*0.002
end
return aa
end
local function gy(ini,dir,bd,aN,aw)
local ey={}
for _,t in ipairs(hK(ini,dir,bd,aN))do
table.insert(ey,{t,1})
end
for _,t in ipairs(hK(ini+dir*bd,-dir,bd,aN))do
table.insert(ey,{bd-t,-1})
end
table.sort(ey,function(a,b)return a[1]<b[1]end)
local eZ,cm,fim=0,nil,nil
for _,e in ipairs(ey)do
if e[2]==1 then
if eZ==0 then
if cm and fim then table.insert(aw,{cm,fim})end
cm,fim=e[1],nil
end
eZ=eZ+1
elseif cm then
eZ=math.max(eZ-1,0)
fim=e[1]
end
end
if cm and fim then table.insert(aw,{cm,fim})end
end
local dV=0.95
local function gK(aw,hg)
table.sort(aw,function(a,b)return a[1]<b[1]end)
local aa={}
for _,t in ipairs(aw)do
local u=aa[#aa]
if u and t[1]<=u[2]+hg then
u[2]=math.max(u[2],t[2])
else
table.insert(aa,{t[1],t[2]})
end
end
return aa
end
local function eK(a,b)
local aa,i,j={},1,1
while a[i]and b[j]do
local ini,fim=math.max(a[i][1],b[j][1]),math.min(a[i][2],b[j][2])
if fim>ini then table.insert(aa,{ini,fim})end
if a[i][2]<b[j][2]then i=i+1 else j=j+1 end
end
return aa
end
local function hs(a,b)
local aa={}
for _,t in ipairs(a)do
local ini=t[1]
for _,c in ipairs(b)do
if c[2]>ini and c[1]<t[2]then
if c[1]>ini then table.insert(aa,{ini,c[1]})end
ini=c[2]
end
end
if t[2]>ini then table.insert(aa,{ini,t[2]})end
end
return aa
end
local function ft(camadas,i,n)
local cz,hC,iD=camadas[i],camadas[i-2],camadas[i+2]
local gc={}
for k=1,n do
local bm={}
for _,t in ipairs(cz[k])do
if t[2]-t[1]>2*aF then
table.insert(bm,{t[1]+aF,t[2]-aF})
end
end
if bm[1]then
if cz[k-2]and cz[k+2]and hC and iD then
bm=eK(eK(bm,cz[k-2]),cz[k+2])
bm=eK(eK(bm,hC[k]),iD[k])
else
bm={}
end
end
gc[k]=hs(cz[k],bm)
end
return gc
end
local function iT(an,gc,n,z0,hd,i)
local dj,it={},{}
for k=1,n do dj[k]={}end
local function ew(z,ini,fim)
it[z]=it[z]or{}
table.insert(it[z],{ini,fim})
end
local function aS(k,t)
table.insert(dj[k],{t[1],t[2]})
dj[k]=gK(dj[k],0)
end
for k=1,n do
local zk=z0+(k-1)*dV
for _,outro in ipairs({k+1,k-1})do
if an[outro]then
local jh=hs(gc[k],dj[k])
for _,t in ipairs(eK(jh,an[outro]))do
if t[2]-t[1]>0.6 then
ew((zk+z0+(outro-1)*dV)/2,t[1],t[2])
aS(k,t)
aS(outro,t)
end
end
end
end
for _,t in ipairs(hs(gc[k],dj[k]))do
if t[2]-t[1]>0.6 then
ew(zk,t[1],t[2])
aS(k,t)
end
end
end
for z,aw in pairs(it)do
for _,t in ipairs(gK(aw,0.2))do
table.insert(hd,{x0=t[1],x1=t[2],i=i,z=z})
end
end
end
local function iH()
local bB=p.altura..":"..p.giro
if p.pronto==bB then return true end
local hN=gj()
if not hN then return false,"Não consegui abrir o modelo. Coloque ele no mapa com o nome "..palavra end
local dk=hN:Clone()
dk.Name="AmostraHub"
for _,d in ipairs(dk:GetDescendants())do
if d:IsA("BasePart")then d.Transparency=1 end
end
dk.Parent=workspace
local ok,fc=pcall(function()
task.wait(0.2)
local cf,tam=dk:GetBoundingBox()
local jb,eA=cf.UpVector,cf.LookVector
local eB=eA:Cross(jb)
local largura,iR=tam.X,tam.Z
for _=1,p.giro do
eA,eB=eB,-eA
largura,iR=iR,largura
end
local esc=p.altura/math.max(tam.Y,0.01)
local bL=math.floor(p.altura/ad)
local n=math.max(2,math.ceil(iR*esc/dV))
local z0=-(n-1)*dV/2
local bd=largura*1.1
local aN=RaycastParams.new()
aN.FilterType=Enum.RaycastFilterType.Include
aN.FilterDescendantsInstances={dk}
local camadas,cT={},os.clock()
local function gp(texto)
if os.clock()-cT<0.006 then return end
if bB~=p.altura..":"..p.giro then error("mudou",0)end
ai(texto)
task.wait()
cT=os.clock()
end
for i=0,bL-1 do
local y=-tam.Y/2+(i+0.5)*ad/esc
camadas[i]={}
for k=1,n do
local z=z0+(k-1)*dV
local ini=cf.Position+jb*y+eA*(z/esc)-eB*(bd/2)
local aw={}
gy(ini,eB,bd,aN,aw)
for _,t in ipairs(aw)do
t[1],t[2]=(t[1]-bd/2)*esc,(t[2]-bd/2)*esc
end
camadas[i][k]=gK(aw,0.15)
gp("Lendo o modelo "..math.floor(i*100/bL).."%")
end
end
local gE={}
for i=0,bL-1 do
iT(camadas[i],ft(camadas,i,n),n,z0,gE,i)
gp("Montando as peças "..math.floor(i*100/bL).."%")
end
if#gE==0 then error("modelo sem formato para ler")end
p.formas,p.pronto=gE,bB
p.meia=math.max(largura*esc,n*dV)/2+1
end)
dk:Destroy()
if not ok then
if fc=="mudou"then return false,fc end
return false,"Erro ao ler o modelo: "..tostring(fc)
end
return true
end
function p.preparar()
while p.carregando do task.wait(0.2)end
p.carregando=true
ai("Lendo o modelo...")
local ok,fk,ea
repeat ok,fk,ea=pcall(iH)until fk or ea~="mudou"
p.carregando=false
if not ok then fk,ea=false,tostring(fk)end
if not fk then
ai(ea or"Não deu certo")
return false
end
ai("Modelo pronto: usa "..#p.formas.." madeiras")
return true
end
local function hg(o,m)
local dz=math.max(math.abs(o.z-m.z)-aF/2,0)
local dy=o.i>m.i and ad or 0
return dz*dz+dy*dy
end
local function iZ(o,m)
local f=hg(o,m)
if f>0.95 then return false end
local d0=math.max(o.x0-m.x0,m.x0-o.x1,0)
local d1=math.max(o.x0-m.x1,m.x1-o.x1,0)
local d=math.min(d0,d1)
return f+d*d<=0.95
end
local function hl(aa)
local fv,dN,aU,dI={},{},1,0
local hF,cT={},os.clock()
local function hb()
if os.clock()-cT>0.008 then
task.wait()
cT=os.clock()
end
end
local function fU(m,fn)
local k=math.floor(m.z/aF)
for i=m.i-1,m.i+1 do
local camada=fv[i]
if camada then
for kk=k-1,k+1 do
for _,o in ipairs(camada[kk]or{})do
if o~=m and not o.fora then fn(o)end
end
end
end
end
end
local function gT(m)
local camada=fv[m.i]or{}
fv[m.i]=camada
local k=math.floor(m.z/aF)
camada[k]=camada[k]or{}
table.insert(camada[k],m)
m.vizinhos,m.segura={},{}
end
local function bw(m,o)
if iZ(o,m)then
table.insert(m.vizinhos,o)
table.insert(o.segura,m)
end
end
local function aS(m,onda)
m.onda=onda
dI=math.max(dI,onda)
table.insert(dN,m)
end
local function fa()
while aU<=#dN do
local m=dN[aU]
aU=aU+1
hb()
for _,o in ipairs(m.segura)do
if not o.onda and not o.fora then aS(o,m.onda+1)end
end
end
end
local function eP(m)
if m.x1-m.x0<2*bz then return false end
local gt
fU(m,function(o)
if not gt and o.onda and hg(o,m)<=0.95 then
local ini,fim=math.max(m.x0,o.x0),math.min(m.x1,o.x1)
if fim>ini then
local x=math.max(m.x0+bz,math.min(m.x1-bz,(ini+fim)/2))
if x>=o.x0-0.3 and x<=o.x1+0.3 then gt=x end
end
end
end)
if not gt then return false end
m.fora=true
for _,lados in ipairs({{m.x0,gt},{gt,m.x1}})do
local az={n=m.n,porCamada=true,i=m.i,z=m.z,x0=lados[1],x1=lados[2]}
gT(az)
table.insert(aa,az)
local aJ
fU(az,function(o)
bw(az,o)
bw(o,az)
end)
for _,o in ipairs(az.vizinhos)do
if o.onda and(not aJ or o.onda<aJ)then aJ=o.onda end
end
if aJ then
aS(az,aJ+1)
else
table.insert(hF,az)
end
end
return true
end
for _,m in ipairs(aa)do gT(m)hb()end
for _,m in ipairs(aa)do
fU(m,function(o)bw(m,o)end)
hb()
end
table.sort(aa,function(a,b)return a.i<b.i end)
for _,m in ipairs(aa)do
if m.i==0 then aS(m,0)end
end
fa()
local dP={}
for _,m in ipairs(aa)do
if not m.onda then table.insert(dP,m)end
end
while#dP>0 do
local iI,hQ=false,{}
for _,m in ipairs(dP)do
if not m.onda and not m.fora then
if eP(m)then
iI=true
fa()
else
table.insert(hQ,m)
end
end
hb()
end
for _,m in ipairs(hF)do table.insert(hQ,m)end
hF,dP={},hQ
if not iI and dP[1]then
aS(dP[1],dI+1)
fa()
end
end
local bF={}
for _,m in ipairs(aa)do
if not m.fora then
m.segura=nil
table.insert(bF,m)
end
end
table.sort(bF,function(a,b)return a.onda<b.onda end)
return bF
end
function p.plano(af,f,ag)
local fk,ea=iH()
if not fk then error(ea)end
local aa={}
for _,m in ipairs(p.formas)do
local x0,x1=m.x0,m.x1
if x1-x0<bz then
local c=(x0+x1)/2
x0,x1=c-bz/2,c+bz/2
end
local partes=math.max(1,math.ceil((x1-x0)/eX()-0.001))
for j=0,partes-1 do
local a,b=x0+(x1-x0)*j/partes,x0+(x1-x0)*(j+1)/partes
table.insert(aa,{n=aL,porCamada=true,i=m.i,z=m.z,x0=a,x1=b})
end
end
aa=hl(aa)
for _,m in ipairs(aa)do
local y=ag+m.i*ad
m.a,m.b=aC(af,f,m.x0,y,m.z),aC(af,f,m.x1,y,m.z)
end
return aa
end
function p.total()
return p.formas and#p.formas or 0
end
function p.caixas(af,f,ag)
local aa={}
if p.pronto~=p.altura..":"..p.giro then
al(aa,af,f,-p.altura/5,p.altura/5,ag,ag+p.altura,-p.altura/8,p.altura/8)
return aa
end
local iA=math.max(1,math.ceil(#p.formas/180))
for _,m in ipairs(p.formas)do
if m.i%iA==0 then
local y=ag+m.i*ad
al(aa,af,f,m.x0,m.x1,y,y+ad*iA,m.z-1,m.z+1)
end
end
return aa
end
end
ej("modelo","Tung Tung Sahu","71455595439890",30,"tung tung sahu",function(nome)
return string.find(nome,"tungtung",1,true)~=nil
end)
ej("porco","Porco","5061521470",20,"porco",function(nome)
return nome=="porco"or nome=="pig"
end)
local function bD(p)
if p.pasta then p.pasta:Destroy()end
p.pasta,p.partes,p.marca=nil,{},nil
end
local function ap(p)
if not p.previa or(cM and cM.projeto==p)then return end
local af,f,ag=iF(p)
if not af then return end
local fY={math.floor(af.X*4),math.floor(af.Z*4),math.floor(ag*4),
math.floor(f.X*100),math.floor(f.Z*100)}
for _,k in ipairs({"largura","altura","comprimento","camadas","grossura","raio","chao","teto",
"janela","janelaLargura","janelaAlturaPe","entradaLargura","entradaAltura",
"lisa",
"entrada","espaco","texto","tamanho","fundura","andares","rampa","giro","pronto"})do
table.insert(fY,tostring(p[k]))
end
fY=table.concat(fY," ")
if p.marca==fY and p.pasta and p.pasta.Parent==workspace then return end
if not p.pasta or p.pasta.Parent~=workspace then
bD(p)
p.pasta=Instance.new("Folder")
p.pasta.Name="Previa"..p.nome
p.pasta.Parent=workspace
end
local hB=p.caixas(af,f,ag)
for i,c in ipairs(hB)do
local am=p.partes[i]
if not am then
am=Instance.new("Part")
am.Anchored=true
am.CanCollide=false
am.CanTouch=false
am.CanQuery=false
am.CastShadow=false
am.Material=Enum.Material.SmoothPlastic
am.Color=Color3.fromRGB(40,255,120)
am.Transparency=0.65
if not p.semContorno then
local bH=Instance.new("SelectionBox")
bH.Color3=Color3.fromRGB(170,60,255)
bH.LineThickness=0.08
bH.Adornee=am
bH.Parent=am
end
am.Parent=p.pasta
p.partes[i]=am
end
if p==ac.bola then
am.Shape=Enum.PartType.Ball
else
am.Shape=Enum.PartType.Block
end
am.Size=c.tamanho
am.CFrame=CFrame.lookAt(c.centro,c.centro+c.direcao)
end
for i=#p.partes,#hB+1,-1 do
p.partes[i]:Destroy()
p.partes[i]=nil
end
p.marca=fY
end
local bu=0
local fs=aY.Heartbeat:Connect(function(dt)
bu=bu+dt
if bu<0.1 then return end
bu=0
for _,p in pairs(ac)do
if p.previa then ap(p)end
end
end)
local function eR(fi)
local gX,gB={},{}
for _,m in ipairs(fi)do
if not gX[m.onda]then
gX[m.onda]={}
table.insert(gB,m.onda)
end
table.insert(gX[m.onda],m)
end
table.sort(gB)
local dN={}
for _,o in ipairs(gB)do
for _,m in ipairs(gX[o])do table.insert(dN,m)end
end
return dN
end
local function fA(p,aoTerminar)
local af,f,ag,bO=iF(p)
if not as()then ai("Segure o martelo")return aoTerminar()end
if ak then ai("Desligue Colocar sozinho")return aoTerminar()end
if not af then ai("Fique no chão e olhe para frente")return aoTerminar()end
ap(p)
local hu=ar.ligado
local ii={projeto=p}
cM=ii
eQ(true)
task.spawn(function()
local aH,bL,ge=0,0,0
local function bI()
return cM==ii
end
local function hW()
aH=aH+1
if os.clock()-ge>=0.1 then
ge=os.clock()
ai(p.nome..": "..aH.."/"..bL)
end
end
local ok,fc=pcall(function()
ai("Preparando...")
task.wait()
local dN=eR(p.plano(af,f,ag))
bL=#dN
for _,m in ipairs(dN)do m.fixo=hu end
local lisa=p==ac.bola and p.lisa
dF(dN,bO,bI,hW,(hu or lisa)and 8 or nil,p.ritmo)
if lisa and aH<bL*0.2 and bI()then
ai("Jogo recusou a lisa, fazendo em degraus")
dN=eR(p.degraus(af,f,ag))
for _,m in ipairs(dN)do m.fixo=hu end
aH,bL=0,#dN
dF(dN,bO,bI,hW,hu and 8 or nil)
end
end)
if not ok then warn("[Construtor] "..tostring(fc))end
task.wait()
if ii.guardou or not as()then
ai(p.nome..": parou, martelo guardado")
elseif not bI()then
ai(p.nome..": parou")
elseif not ok then
ai("Erro na construção")
elseif hu and aH==0 then
ai("O jogo não aceitou madeira no ar")
elseif aH<bL then
ai("O jogo recusou "..(bL-aH).." madeiras")
else
ai(p.nome..": pronto")
end
if cM==ii then cM=nil end
eQ(false)
aoTerminar()
end)
end
local function ee()
local bS=aB.Character
return bS and bS:FindFirstChildOfClass("Tool")
end
local hR={"cooldown","cool","delay","debounce","interval"}
local dZ,db={},{}
local function gm(nome)
nome=string.lower(nome)
for _,k in ipairs(hR)do
if string.find(nome,k,1,true)then return true end
end
return false
end
local function ei(inst,bB,cz,aD,escrever)
db[inst]=db[inst]or{}
if not db[inst][bB]then
db[inst][bB]=true
table.insert(dZ,function()escrever(cz)end)
end
escrever(aD)
end
local function ht(inst)
for nome,v in pairs(inst:GetAttributes())do
if gm(nome)and((type(v)=="number"and v>0)or v==true)then
local aD=0
if v==true then aD=false end
ei(inst,"@"..nome,v,aD,function(x)inst:SetAttribute(nome,x)end)
end
end
if inst:IsA("ValueBase")and gm(inst.Name)then
local v=inst.Value
if(type(v)=="number"and v>0)or v==true then
local aD=0
if v==true then aD=false end
ei(inst,"Value",v,aD,function(x)inst.Value=x end)
end
end
end
local function bp()
for _,desfazer in ipairs(dZ)do pcall(desfazer)end
dZ,db={},{}
end
local dY={
ammo=true,currentammo=true,clip=true,mag=true,magazine=true,bullets=true,
rounds=true,reserve=true,wood=true,woodcount=true,planks=true,plankcount=true,
madeira=true,municao=true
}
local iG=9999999999
local bf={}
local dE=false
local function cU()
for _,m in ipairs(bf)do
pcall(function()
local v=m.ler()
if type(v)=="number"and v~=iG then m.escrever(iG)end
end)
end
end
local function bq()
for _,m in ipairs(bf)do pcall(m.escrever,m.original)end
bf={}
end
local function hE(nome,ler,escrever)
local v=ler()
if type(v)=="number"and#bf<100 then
table.insert(bf,{nome=nome,ler=ler,escrever=escrever,original=v})
end
end
local function gA()
if dE then return end
dE=true
ai("Escaneando...")
task.spawn(function()
local ok,fc=pcall(function()
bq()
local iP={aB,aB.Character,ee()}
for _,raiz in pairs(iP)do
local aa=raiz:GetDescendants()
table.insert(aa,raiz)
for _,d in ipairs(aa)do
for nome in pairs(d:GetAttributes())do
if dY[string.lower(nome)]then
hE(nome,function()return d:GetAttribute(nome)end,
function(x)d:SetAttribute(nome,x)end)
end
end
if(d:IsA("IntValue")or d:IsA("NumberValue"))and dY[string.lower(d.Name)]then
hE(d.Name,function()return d.Value end,function(x)d.Value=x end)
end
end
end
if getgc then
local cT=os.clock()
for _,t in ipairs(getgc(true))do
if type(t)=="table"then
for k,v in next,t do
if type(k)=="string"and type(v)=="number"and dY[string.lower(k)]then
hE(k,function()return rawget(t,k)end,function(x)
if setreadonly then pcall(setreadonly,t,false)end
rawset(t,k,x)
end)
end
end
end
if os.clock()-cT>0.004 then
task.wait()
cT=os.clock()
end
end
end
cU()
end)
dE=false
if not ok then
warn("[Construtor] "..tostring(fc))
ai("Erro ao escanear")
elseif#bf==0 then
ai("Não achei a contagem de madeira")
else
ai("Achei "..#bf.." valores")
end
end)
end
local function gk()
local bl=ee()
if not bl then return"Segure o martelo primeiro"end
local an={"ITEM: "..bl.Name}
local function add(inst)
if#an>=80 then return end
local dQ=inst.ClassName.." "..inst.Name
if inst:IsA("ValueBase")then dQ=dQ.." = "..tostring(inst.Value)end
table.insert(an,dQ)
for nome,v in pairs(inst:GetAttributes())do
table.insert(an,"  atributo "..nome.." = "..tostring(v))
end
end
add(bl)
for _,d in ipairs(bl:GetDescendants())do add(d)end
table.insert(an,"BuildPlank: "..tostring(bl:FindFirstChild("BuildPlank")~=nil))
for nome,v in pairs(aB:GetAttributes())do
table.insert(an,"jogador "..nome.." = "..tostring(v))
end
for nome,v in pairs(aB.Character:GetAttributes())do
table.insert(an,"personagem "..nome.." = "..tostring(v))
end
for _,m in ipairs(bf)do
table.insert(an,"municao "..m.nome.." (era "..tostring(m.original)..")")
end
return table.concat(an,"\n")
end
local hM,bR=true,false
local dm=0
local hq=aY.Heartbeat:Connect(function(dt)
if(cM or ak)and not as()then
if cM then
cM.guardou=true
cM=nil
end
if ak then
df(false)
if ar.soltarColoca then ar.soltarColoca()end
end
ai("Parado: você guardou o martelo")
end
if not dw then return end
dm=dm+dt
if dm<0.15 then return end
dm=0
local bl
if bR then bl=as()else bl=ee()end
if bl then
bl.Enabled=true
pcall(ht,bl)
for _,d in ipairs(bl:GetDescendants())do pcall(ht,d)end
pcall(ht,aB.Character)
end
cU()
end)
local cq=nil
eQ=function(bw)
if bw then
if hM and not dw then
dw,bR=true,true
if cq then cq(true)end
end
elseif bR and not cM and not ak then
dw,bR=false,false
if cq then cq(false)end
bp()
for _,m in ipairs(bf)do pcall(m.escrever,m.original)end
end
end
local dl={}
local bC=nil
local function en(p)
if p:IsA("BasePart")and p.CastShadow~=false then
p.CastShadow=false
dl[p]=true
end
end
local function cg(bw)
if bC then bC:Disconnect()bC=nil end
local planks=workspace:FindFirstChild("Planks")
if bw then
if planks then
for _,p in ipairs(planks:GetChildren())do en(p)end
bC=planks.ChildAdded:Connect(en)
end
else
for p in pairs(dl)do p.CastShadow=true end
dl=setmetatable({},{__mode="k"})
end
end
setmetatable(dl,{__mode="k"})
local el={}
do
local fO={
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
local cp={
Food="Comida",Medkit="Kit médico",Bat="Taco",Crowbar="Pé de cabra",Bullets="Balas",
Hammer="Martelo",GPS="GPS",Shells="Cartuchos",Shotgun="Escopeta",Lantern="Lanterna",
Handgun="Pistola",Money="Dinheiro",Soda="Refrigerante",
}
local hA=true
local aT=20
local br=8
local bh=0.05
local dg=60
local eu=0.1
local cb=false
local er=false
local bv=false
local bU=false
local cw=nil
local du=0
local ct=0
local aG={}
local function aK()
local cC=aB.Character
if not cC then return nil end
local bl=cC:FindFirstChildOfClass("Tool")
if bl and(bl.Name=="Bat"or bl.Name=="Crowbar")then
return bl
end
return nil
end
local function cu()
local cC=aB.Character
if not cC then return end
local eY=cC:FindFirstChildOfClass("Humanoid")
if not eY then return end
local hz=eY:FindFirstChildOfClass("Animator")or eY
for _,track in ipairs(hz:GetPlayingAnimationTracks())do
local fl=track.Name:lower()
if fl=="rightkick"or string.find(fl,"kick")or string.find(fl,"swing")then
track:AdjustSpeed(br)
end
end
end
local function eh(bl)
if not bl then return end
for _,part in ipairs(bl:GetDescendants())do
if part:IsA("BasePart")and not aG[part]then
aG[part]=part.Size
local iO=part.Size
part.Size=Vector3.new(
iO.X+dg,
iO.Y+dg,
iO.Z+dg
)
part.CanCollide=false
part.Transparency=0.7
part.Material=Enum.Material.ForceField
part.Color=Color3.fromRGB(255,0,100)
end
end
end
local function ds(bl)
if bl then
for _,part in ipairs(bl:GetDescendants())do
if part:IsA("BasePart")and aG[part]then
part.Size=aG[part]
part.CanCollide=true
part.Transparency=0
part.Material=Enum.Material.Plastic
end
end
else
for part,origSize in pairs(aG)do
if part and part.Parent then
pcall(function()
part.Size=origSize
part.CanCollide=true
part.Transparency=0
part.Material=Enum.Material.Plastic
end)
end
end
end
aG={}
end
local function eO()
while bU do
local bl=aK()
if bl then
if bl:FindFirstChild("Activated")then
pcall(function()bl.Activated:FireServer()end)
end
pcall(function()bl:Activate()end)
end
task.wait(bh)
end
end
local eH=aY.Heartbeat:Connect(function()
if cb or bv then
local now=os.clock()
if now-du>=eu then
du=now
cw=aK()
if cb and cw then
cu()
end
end
if bv and cw and now-ct>=0.2 then
ct=now
eh(cw)
end
end
end)
local function aP(inst)
if inst:IsA("Model")then
return inst:GetPivot().Position
elseif inst:IsA("BasePart")then
return inst.Position
end
return nil
end
local function cd(raiz)
local bS=aB.Character
local bk=bS and bS:FindFirstChild("HumanoidRootPart")
for _,d in ipairs(raiz:GetDescendants())do
if d:IsA("ProximityPrompt")and fireproximityprompt then
pcall(function()
local jq=d.HoldDuration
d.HoldDuration=0
fireproximityprompt(d)
d.HoldDuration=jq
end)
elseif d:IsA("ClickDetector")and fireclickdetector then
pcall(fireclickdetector,d)
end
end
if bk and firetouchinterest then
local fe=raiz:IsA("BasePart")and raiz or raiz:FindFirstChildWhichIsA("BasePart",true)
if fe then
pcall(function()
firetouchinterest(bk,fe,0)
task.wait(0.05)
firetouchinterest(bk,fe,1)
end)
end
end
end
local function gD(obj,dL,bS)
if obj:IsDescendantOf(bS)or obj:IsDescendantOf(aB)then return false end
if string.lower(obj.Name)~=dL then return false end
if not(obj:IsA("BasePart")or obj:IsA("Model"))then return false end
if obj.Parent and obj.Parent:IsA("Model")and string.lower(obj.Parent.Name)==dL then
return false
end
return true
end
local function ec(nomeItem,posJogador)
local bS=aB.Character
if not bS then return{}end
local dL=string.lower(nomeItem)
local aM={}
local db={}
local function cn(obj)
if db[obj]then return end
if gD(obj,dL,bS)then
local pos=aP(obj)
if pos and(pos-posJogador).Magnitude>=aT then
db[obj]=true
table.insert(aM,obj)
end
end
end
local gb={"Pickups","Items","Drops","Loot","WorldItems","Spawns"}
for _,nomePasta in ipairs(gb)do
local cZ=workspace:FindFirstChild(nomePasta)
if cZ then
for _,obj in ipairs(cZ:GetDescendants())do
cn(obj)
end
end
end
if#aM==0 then
for _,obj in ipairs(workspace:GetDescendants())do
cn(obj)
end
end
return aM
end
local function ho(nomeItem)
local bS=aB.Character
local bk=bS and bS:FindFirstChild("HumanoidRootPart")
if not bk then
ai("Personagem nao encontrado")
return
end
local aM=ec(nomeItem,bk.Position)
if#aM==0 then
ai("Não achei "..cp[nomeItem].." longe ("..aT.."+ studs)")
return
end
table.sort(aM,function(a,b)
local pa,pb=aP(a),aP(b)
if not pa then return false end
if not pb then return true end
return(pa-bk.Position).Magnitude<(pb-bk.Position).Magnitude
end)
local fq=aM[1]
local fX=aP(fq)
if not fX then
ai("Não achei onde está: "..cp[nomeItem])
return
end
if hA then
local ib=bk.CFrame
bk.CFrame=CFrame.new(fX+Vector3.new(0,2,0))
task.wait(0.15)
cd(fq)
task.wait(0.2)
if bk and bk.Parent then
bk.CFrame=ib
end
ai("Pegou "..cp[nomeItem].." ("..math.floor((fX-ib.Position).Magnitude).." studs)")
else
local gQ=CFrame.new(bk.Position+bk.CFrame.LookVector*3+Vector3.new(0,1,0))
local ok=false
if fq:IsA("Model")then
ok=pcall(function()fq:PivotTo(gQ)end)
elseif fq:IsA("BasePart")then
ok=pcall(function()fq.CFrame=gQ end)
end
if ok then
cd(fq)
ai("Trouxe: "..cp[nomeItem])
else
ai("Não deu para trazer: "..cp[nomeItem])
end
end
end
function el.montar(cR,aX,ae,ah,ba)
ae(cR,"Ir buscar e voltar","Desligado: traz o item até você.",function(v)
hA=v
end,nil,true)
ah(cR,"Distância mín.",function()return aT end,
function(v)aT=v end,5,5,false)
for _,nomeItem in ipairs(fO)do
ba(cR,cp[nomeItem],"No jogo: "..nomeItem,"Pegar",function()
ho(nomeItem)
end,Color3.fromRGB(40,150,70))
end
ae(aX,"Golpe rápido","Acelera o golpe da sua arma.",function(v)
cb=v
ai(v and"Golpe rápido ligado"or"Golpe rápido desligado")
end)
ah(aX,"Rapidez",function()return br end,
function(v)br=v end,1,1,false)
ae(aX,"Atacar sozinho","Bate sem você precisar tocar.",function(v)
er=v
if v then
bU=true
task.spawn(eO)
ai("Atacar sozinho ligado")
else
bU=false
ai("Atacar sozinho desligado")
end
end)
ah(aX,"Espera (x0,1s)",function()return math.max(1,math.floor(bh*10+0.5))end,
function(v)bh=math.max(0.05,v/10)end,1,1,false)
ae(aX,"Alcance gigante","Acerta de longe (60 studs).",function(v)
bv=v
if v then
local t=aK()
if t then
cw=t
eh(t)
end
ai("Alcance gigante ligado")
else
ds(aK())
ai("Alcance gigante desligado")
end
end)
end
function el.desligar()
eH:Disconnect()
bU,er,cb,bv=false,false,false,false
ds(aK())
end
end
do
local go,hZ=50,5000
local ef=400
local es,gZ=false,false
local aa,eN={},{}
local bt={}
local eb={}
local aV={}
local cv=true
local da={}
local eF=0
local function hL(obj)
return obj:IsA("ParticleEmitter")or obj:IsA("Trail")or obj:IsA("Beam")
or obj:IsA("Smoke")or obj:IsA("Fire")or obj:IsA("Sparkles")
end
local function bK(obj)
if aV[obj]==nil then
aV[obj]=obj.Enabled
obj.Enabled=false
end
end
local function cK(am)
local hv=bt[am]
if hv~=nil then
am.LocalTransparencyModifier=0
am.CastShadow=hv
bt[am]=nil
end
end
local function fg(am,gI,cG)
local iB=false
if es and not(cG and am:IsDescendantOf(cG))then
local d=(am.Position-gI).Magnitude-am.Size.Magnitude/2
iB=d>ef
end
if iB then
if bt[am]==nil then
bt[am]=am.CastShadow
am.CastShadow=false
end
if am.LocalTransparencyModifier~=1 then
am.LocalTransparencyModifier=1
end
else
cK(am)
end
end
local function cn(obj)
if obj:IsA("BasePart")then
if not obj:IsA("Terrain")and not eN[obj]then
table.insert(aa,obj)
eN[obj]=#aa
end
elseif hL(obj)then
eb[obj]=true
if es then bK(obj)end
end
end
local function ij(obj)
eb[obj]=nil
if aV[obj]~=nil then
obj.Enabled=aV[obj]
aV[obj]=nil
end
local i=eN[obj]
if i then
cK(obj)
local hD=aa[#aa]
aa[i]=hD
eN[hD]=i
aa[#aa]=nil
eN[obj]=nil
end
end
local function iq()
if gZ then return end
gZ=true
table.insert(da,workspace.DescendantAdded:Connect(cn))
table.insert(da,workspace.DescendantRemoving:Connect(ij))
task.spawn(function()
local hJ=workspace:GetDescendants()
for i=1,#hJ do
if not gZ then return end
if hJ[i]:IsDescendantOf(workspace)then cn(hJ[i])end
if i%500==0 then task.wait()end
end
end)
table.insert(da,aY.Heartbeat:Connect(function()
if#aa==0 or(not es and next(bt)==nil)then return end
local ed=workspace.CurrentCamera
if not ed then return end
local gI=ed.CFrame.Position
local cG=aB.Character
local aU=os.clock()
for _=1,math.min(#aa,500)do
eF=eF+1
if eF>#aa then eF=1 end
fg(aa[eF],gI,cG)
if os.clock()-aU>0.0015 then break end
end
end))
end
local function bw(v)
if v==es then return end
es=v
if v then
iq()
cv=dU.GlobalShadows
dU.GlobalShadows=false
for _,obj in ipairs(dU:GetDescendants())do
if obj:IsA("PostEffect")then bK(obj)end
end
for obj in pairs(eb)do bK(obj)end
else
dU.GlobalShadows=cv
for obj,estado in pairs(aV)do obj.Enabled=estado end
aV={}
end
end
function el.montarAntiLag(aba,ae,ah)
ae(aba,"Ligar anti lag","Esconde o que está longe.",bw)
ah(aba,"Ver até (studs)",function()return ef end,
function(v)ef=math.max(go,math.min(hZ,v))end,50,go,false)
end
function el.desligarAntiLag()
bw(false)
gZ=false
for _,c in ipairs(da)do c:Disconnect()end
da={}
for am in pairs(bt)do cK(am)end
end
end
local iQ="HUB 7W7 | V2"
local hr="by nicole"
local function gG(id)
return"rbxthumb://type=Asset&id="..id.."&w=420&h=420"
end
local hp=gG("127957198258216")
local cJ=gG("18463649483")
local ia=gG("114082256467029")
local fh="rbxassetid://113498325718677"
local gH="rbxassetid://125894130015347"
local fr=0.5
local aA=Color3.new(1,1,1)
local fI=Color3.fromRGB(165,165,172)
local dA=Color3.fromRGB(205,205,212)
local fW=Color3.fromRGB(80,80,85)
local jc=Color3.fromRGB(52,199,89)
local iY=Color3.fromRGB(140,70,210)
local cI={}
local function aD(classe,props,pai)
local obj=Instance.new(classe)
if obj:IsA("GuiObject")then
obj.BorderSizePixel=0
end
for bB,valor in pairs(props)do
obj[bB]=valor
end
obj.Parent=pai
return obj
end
local function cO(obj,arredondado)
aD("UICorner",{CornerRadius=UDim.new(0,arredondado)},obj)
end
local function bs(pai,x,y,w,h,cor,transparencia,arredondado)
local f=aD("Frame",{
Position=UDim2.new(0,x,0,y),
Size=UDim2.new(0,w,0,h),
BackgroundColor3=cor or aA,
BackgroundTransparency=transparencia or 0,
},pai)
if arredondado then
cO(f,arredondado)
end
return f
end
local function texto(pai,conteudo,x,y,w,h,tamanhoLetra,cor,fonte)
return aD("TextLabel",{
Position=UDim2.new(0,x,0,y),
Size=UDim2.new(0,w,0,h),
BackgroundTransparency=1,
Text=conteudo,
TextSize=tamanhoLetra,
TextColor3=cor or aA,
Font=fonte or Enum.Font.GothamMedium,
TextXAlignment=Enum.TextXAlignment.Left,
},pai)
end
local function au(pai,x,y,w,h)
return aD("TextButton",{
Position=UDim2.new(0,x,0,y),
Size=UDim2.new(0,w,0,h),
BackgroundTransparency=1,
Text="",
ZIndex=5,
},pai)
end
local function eo(pai,cx,cy,comprimentoTraco,angulo,cor)
local f=bs(pai,cx,cy,comprimentoTraco,3,cor or fI,0,2)
f.AnchorPoint=Vector2.new(0.5,0.5)
f.Rotation=angulo
return f
end
local function iu(pai,x,y,medida,cor)
local f=bs(pai,x,y,medida,medida,aA,1,medida)
aD("UIStroke",{Color=cor or fI,Thickness=3},f)
return f
end
gui=aD("ScreenGui",{
Name="HubTest",
ResetOnSpawn=false,
IgnoreGuiInset=true,
DisplayOrder=999,
ZIndexBehavior=Enum.ZIndexBehavior.Sibling,
},(gethui and gethui())or hn)
local cV=aD("Sound",{SoundId=fh,Looped=true,Volume=0},gui)
local hx=aD("Sound",{SoundId=gH,Volume=1},gui)
cV.Loaded:Connect(function()
if cV.TimeLength<=0 then
warn("[HUB 7W7] Musica carregou com duracao 0 (ID invalido ou sem permissao): "..fh)
end
end)
local function at()
hx.TimePosition=0
hx:Play()
end
local function eL(alca,fq,aoToque)
local gq,aU,bP,hi=nil,nil,nil,false
alca.InputBegan:Connect(function(i)
if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
gq,aU,bP,hi=i,i.Position,fq.Position,false
end
end)
table.insert(cI,cs.InputChanged:Connect(function(i)
if not gq then return end
local hO=gq.UserInputType==Enum.UserInputType.MouseButton1
and i.UserInputType==Enum.UserInputType.MouseMovement
if i~=gq and not hO then return end
local d=i.Position-aU
if d.Magnitude>18 then hi=true end
if hi then
fq.Position=UDim2.new(bP.X.Scale,bP.X.Offset+d.X,
bP.Y.Scale,bP.Y.Offset+d.Y)
end
end))
table.insert(cI,cs.InputEnded:Connect(function(i)
if not gq then return end
local hO=gq.UserInputType==Enum.UserInputType.MouseButton1
and i.UserInputType==Enum.UserInputType.MouseButton1
if i~=gq and not hO then return end
gq=nil
if not hi and aoToque then aoToque()end
end))
end
local janela=bs(gui,0,0,1032,855,Color3.fromRGB(18,19,22),0.08,36)
janela.Visible=false
janela.Active=true
local cE=aD("UIScale",{},janela)
local eZ=aD("ImageLabel",{
Size=UDim2.new(1,0,1,0),
BackgroundTransparency=1,
Image=hp,
ImageTransparency=0.55,
ScaleType=Enum.ScaleType.Crop,
},janela)
cO(eZ,36)
local jn=aD("ImageLabel",{
Position=UDim2.new(0,32,0,25),
Size=UDim2.new(0,40,0,40),
BackgroundColor3=Color3.new(0,0,0),
Image=ia,
},janela)
cO(jn,8)
texto(janela,iQ,103,19,600,32,27)
texto(janela,hr,103,49,600,26,22,Color3.fromRGB(205,205,212),Enum.Font.Gotham)
local dS=au(janela,0,0,780,88)
eL(dS,janela)
eo(janela,826,46,20,0)
local ga=bs(janela,894,34,24,24,aA,1,6)
aD("UIStroke",{Color=fI,Thickness=3},ga)
eo(janela,986,46,28,45)
eo(janela,986,46,28,-45)
local hy=au(janela,798,18,56,56)
local gr=au(janela,878,18,56,56)
local iU=au(janela,958,18,56,56)
local busca=bs(janela,13,92,378,70,Color3.fromRGB(16,17,20),0.25,18)
iu(busca,27,21,22)
eo(busca,52,46,12,45)
local eV=aD("TextBox",{
Position=UDim2.new(0,72,0,0),
Size=UDim2.new(1,-84,1,0),
BackgroundTransparency=1,
Text="",
PlaceholderText="Search",
PlaceholderColor3=fI,
TextColor3=aA,
TextSize=26,
Font=Enum.Font.Gotham,
TextXAlignment=Enum.TextXAlignment.Left,
ClearTextOnFocus=false,
},busca)
iu(janela,37,200,22,Color3.fromRGB(165,165,172))
texto(janela,"HUB 7W7 Functions",81,196,260,30,22,Color3.fromRGB(190,190,198))
local iW=eo(janela,345,211,14,-40)
local jj=eo(janela,355,211,14,40)
local gP=au(janela,13,186,370,50)
local aZ=bs(janela,13,586,370,50,aA,1)
iu(aZ,24,14,22,Color3.fromRGB(165,165,172))
texto(aZ,"seila 😂",68,10,250,30,22,Color3.fromRGB(190,190,198))
local gu=eo(aZ,332,25,14,40)
local gJ=eo(aZ,342,25,14,-40)
local gx=au(aZ,0,0,370,50)
local dn=aD("ScrollingFrame",{
Position=UDim2.new(0,13,0,240),
Size=UDim2.new(0,361,0,338),
BackgroundColor3=Color3.fromRGB(16,17,20),
BackgroundTransparency=0.35,
ScrollBarThickness=8,
ScrollingDirection=Enum.ScrollingDirection.Y,
CanvasSize=UDim2.new(0,0,0,0),
},janela)
cO(dn,18)
aD("UIListLayout",{Padding=UDim.new(0,10),SortOrder=Enum.SortOrder.LayoutOrder},dn)
local bo=aD("ScrollingFrame",{
Position=UDim2.new(0,13,0,294),
Size=UDim2.new(0,361,0,338),
BackgroundColor3=Color3.fromRGB(16,17,20),
BackgroundTransparency=0.35,
ScrollBarThickness=8,
ScrollingDirection=Enum.ScrollingDirection.Y,
CanvasSize=UDim2.new(0,0,0,0),
Visible=false,
},janela)
cO(bo,18)
aD("UIListLayout",{Padding=UDim.new(0,10),SortOrder=Enum.SortOrder.LayoutOrder},bo)
bs(janela,386,186,4,436,aA,0.85,2)
eM=texto(janela,"Parado",26,650,350,90,24,Color3.fromRGB(120,230,150),Enum.Font.GothamBold)
eM.TextWrapped=true
local jm=aD("ImageLabel",{
Position=UDim2.new(0,24,0,756),
Size=UDim2.new(0,74,0,74),
BackgroundColor3=Color3.fromRGB(45,45,50),
Image="rbxthumb://type=AvatarHeadShot&id="..aB.UserId.."&w=150&h=150",
},janela)
cO(jm,40)
texto(janela,aB.DisplayName,124,762,260,30,26,aA,Enum.Font.GothamBold)
texto(janela,aB.Name,124,794,260,28,22,fI,Enum.Font.Gotham)
local hV=bs(janela,404,92,614,750,Color3.fromRGB(15,16,19),0.16,24)
aD("UIStroke",{Color=Color3.fromRGB(255,255,255),Thickness=1,Transparency=0.88},hV)
local bN=aD("ImageButton",{
AnchorPoint=Vector2.new(0,0.5),
Position=UDim2.new(0,10,0.32,0),
Size=UDim2.new(0,134,0,131),
BackgroundColor3=Color3.fromRGB(45,48,58),
Image=cJ,
ZIndex=10,
},gui)
cO(bN,24)
aD("UIStroke",{Color=Color3.fromRGB(65,165,255),Thickness=3},bN)
local gs=aD("UIScale",{},bN)
local dH=false
local cL=false
local function gW()
local gw=gui.AbsoluteSize
if gw.X<100 or gw.Y<100 then gw=Vector2.new(900,420)end
local fm=math.min(gw.X/2340,gw.Y/1080)
local dG=fm
if cL then
dG=math.min(gw.X/1032,gw.Y/855)*0.96
end
return fm,dG
end
local function fV()
local fm,dG=gW()
gs.Scale=math.max(fm,0.42)
cE.Scale=dG
if cL then
janela.AnchorPoint=Vector2.new(0.5,0.5)
janela.Position=UDim2.new(0.5,0,0.5,0)
else
janela.AnchorPoint=Vector2.new(0.5,0)
janela.Position=UDim2.new(0.5,0,113/1080,0)
end
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fV)
fV()
local by=nil
local function ep(volume,duracao)
if by then
by:Cancel()
end
by=bE:Create(cV,TweenInfo.new(duracao),{Volume=volume})
by:Play()
return by
end
local function iX()
dH=true
janela.Visible=true
local _,dG=gW()
cE.Scale=dG*0.9
bE:Create(cE,TweenInfo.new(0.2),{Scale=dG}):Play()
if cV.IsPaused then
cV:Resume()
elseif not cV.IsPlaying then
cV:Play()
end
ep(fr,1)
end
local function gz()
dH=false
janela.Visible=false
local je=ep(0,2)
je.Completed:Connect(function(estado)
if estado==Enum.PlaybackState.Completed and not dH then
cV:Pause()
end
end)
end
hy.Activated:Connect(function()at()gz()end)
iU.Activated:Connect(function()at()gz()end)
gr.Activated:Connect(function()
cL=not cL
fV()
end)
eL(bN,bN,function()
at()
if dH then gz()else iX()end
end)
local fD=nil
local function gl(gN,e)
local msg="[HUB 7W7] Erro em "..gN..": "..tostring(e)
warn(msg)
if not fD then
fD=aD("TextLabel",{
AnchorPoint=Vector2.new(0.5,1),
Position=UDim2.new(0.5,0,1,-10),
Size=UDim2.new(0.8,0,0,90),
BackgroundColor3=Color3.fromRGB(120,20,20),
Text=msg,
TextColor3=aA,
TextSize=14,
TextWrapped=true,
Font=Enum.Font.GothamBold,
ZIndex=20,
},gui)
end
end
local function bg(gN,f)
local ok,e=pcall(f)
if not ok then gl(gN,e)end
end
local hU={}
local function ff(escolhida)
for _,aba in ipairs(hU)do
local hI=aba==escolhida
aba.botao.BackgroundColor3=hI and Color3.fromRGB(55,58,66)or Color3.fromRGB(16,17,20)
aba.botao.BackgroundTransparency=hI and 0.25 or 0.45
aba.pagina.Visible=hI
end
end
local function gh(tituloAba)
local pagina=aD("ScrollingFrame",{
Size=UDim2.new(1,0,1,0),
BackgroundTransparency=1,
ScrollBarThickness=8,
ScrollingDirection=Enum.ScrollingDirection.Y,
CanvasSize=UDim2.new(0,0,0,0),
Visible=false,
},hV)
texto(pagina,tituloAba,35,40,540,30,26,aA,Enum.Font.GothamBold)
local cartao=bs(pagina,36,90,543,0,Color3.fromRGB(20,22,26),0.14,32)
aD("UIStroke",{Color=Color3.fromRGB(255,255,255),Thickness=1,Transparency=0.9},cartao)
return pagina,cartao
end
local function ay(nome,tituloAba,aa)
aa=aa or dn
local botao=aD("TextButton",{
Size=UDim2.new(1,0,0,64),
BackgroundColor3=Color3.fromRGB(16,17,20),
BackgroundTransparency=0.45,
Text="",
AutoButtonColor=false,
LayoutOrder=#hU+1,
},aa)
cO(botao,18)
iu(botao,21,20,24,Color3.fromRGB(185,185,192))
bs(botao,30,29,6,6,fI,0,3)
texto(botao,nome,63,0,280,64,26)
local pagina,cartao=gh(tituloAba)
local aba={busca=string.lower(nome),botao=botao,pagina=pagina,cartao=cartao,altura=0}
table.insert(hU,aba)
aba.lista=aa
local cF=0
for _,outra in ipairs(hU)do
if outra.lista==aa then cF=cF+1 end
end
aa.CanvasSize=UDim2.new(0,0,0,cF*74-10)
botao.Activated:Connect(function()
at()
ff(aba)
end)
return aba
end
local function cB(aba,alturaLinha,palavra)
local y=aba.altura
aba.altura=y+alturaLinha
aba.cartao.Size=UDim2.new(0,543,0,aba.altura)
aba.pagina.CanvasSize=UDim2.new(0,0,0,120+aba.altura)
if y>0 then
bs(aba.cartao,0,y,543,2,aA,0.88)
end
if palavra then aba.busca=aba.busca.." "..string.lower(palavra)end
return y
end
local function cc(aba,nome)
local y=cB(aba,70,nome)
local ji=texto(aba.cartao,nome,26,y+18,490,36,28,Color3.fromRGB(210,165,255),
Enum.Font.GothamBold)
ji.TextXAlignment=Enum.TextXAlignment.Center
end
local function ae(aba,nome,descricao,aoMudar,corLigado,inicial)
local y=cB(aba,119,nome)
texto(aba.cartao,nome,26,y+24,390,32,26,aA,Enum.Font.GothamBold)
texto(aba.cartao,descricao,26,y+64,390,28,22,dA,Enum.Font.Gotham)
local ie=bs(aba.cartao,430,y+19,92,42,fW,0,21)
local ir=bs(ie,3,3,56,36,aA,0,18)
local botao=au(aba.cartao,0,y,543,119)
local ligado=false
local function cK(v)
ligado=v
bE:Create(ir,TweenInfo.new(0.2),{
Position=UDim2.new(0,ligado and 33 or 3,0,3),
}):Play()
bE:Create(ie,TweenInfo.new(0.2),{
BackgroundColor3=ligado and(corLigado or jc)or fW,
}):Play()
end
if inicial then cK(true)end
botao.Activated:Connect(function()
cK(not ligado)
at()
if aoMudar then
aoMudar(ligado)
end
end)
return cK
end
local function ba(aba,nome,descricao,textoBotao,aoTocar,corBotao)
local y=cB(aba,119,nome)
texto(aba.cartao,nome,26,y+24,350,32,26,aA,Enum.Font.GothamBold)
local cY=texto(aba.cartao,descricao,26,y+64,360,40,21,
dA,Enum.Font.Gotham)
cY.TextWrapped=true
local botao=aD("TextButton",{
Position=UDim2.new(0,394,0,y+30),
Size=UDim2.new(0,128,0,60),
BackgroundColor3=corBotao or Color3.fromRGB(45,110,200),
Text=textoBotao,
TextColor3=aA,
TextSize=24,
Font=Enum.Font.GothamBold,
},aba.cartao)
cO(botao,16)
botao.Activated:Connect(function()
at()
aoTocar()
end)
return botao,cY
end
local function ah(aba,nome,ler,gravar,cQ,gv,par,aoMudar)
local y=cB(aba,96,nome)
texto(aba.cartao,nome,26,y+32,230,32,26,aA,Enum.Font.GothamBold)
local function eJ(x,sinal)
local b=aD("TextButton",{
Position=UDim2.new(0,x,0,y+18),
Size=UDim2.new(0,62,0,60),
BackgroundColor3=fW,
Text=sinal,
TextColor3=aA,
TextSize=34,
Font=Enum.Font.GothamBold,
},aba.cartao)
cO(b,16)
return b
end
local ja=eJ(260,"-")
local dr=aD("TextBox",{
Position=UDim2.new(0,332,0,y+18),
Size=UDim2.new(0,118,0,60),
BackgroundColor3=Color3.fromRGB(10,12,15),
Text=tostring(ler()),
TextColor3=aA,
TextSize=28,
Font=Enum.Font.GothamBold,
ClearTextOnFocus=true,
},aba.cartao)
cO(dr,16)
local jo=eJ(460,"+")
local function hT(v)
v=math.floor(v)
if par then v=v+v%2 end
gravar(math.floor(math.max(v,gv)))
dr.Text=tostring(ler())
if aoMudar then aoMudar()end
end
ja.Activated:Connect(function()at()hT(ler()-cQ)end)
jo.Activated:Connect(function()at()hT(ler()+cQ)end)
dr.FocusLost:Connect(function()
local eG=tonumber(string.match(dr.Text,"%d+"))
if eG and eG<100000 then
hT(eG)
else
dr.Text=tostring(ler())
end
end)
end
bg("menu",function()
local cr=ay("Madeira Automática","Colocar madeira sozinho")
local bj=ay("Casa e Letras","Construir casa e letras")
local dW=ay("Prédio","Construir prédio com andares")
local bV=ay("Plataforma e Escada","Construir plataforma e escada")
local ek=ay("Corredor","Construir corredor")
local dJ=ay("Esfera","Construir esfera (bola)")
local gF=ay("Jaula do GEF","Construir jaula para o GEF")
local cR=ay("Pegar Itens","Pegar itens que estão longe")
local aX=ay("Combate","Atacar com taco ou pé de cabra")
local aW=ay("Martelo Rápido","Deixar o martelo mais rápido")
local iv=ay("Construir no Ar","Construir sem precisar de apoio")
local iL=ay("Tirar Lag","Deixar o jogo mais leve")
local is=ay("tung tung sahu","tung tung sahu",bo)
local ig=ay("porco","porco",bo)
local function bc(aba,p,nome,campos)
local botao,hm
local function fz()
local cF=p.total()
if cF<20000 then
cF=#p.plano(Vector3.new(0,0,0),Vector3.new(0,0,-1),0)
end
local t="Usa "..math.floor(cF).." madeiras"
if p==ac.casa then
t=t..", porta na frente"
if p.janela then t=t..", com janela"end
end
if p==ac.escada then
t=t..", "..math.floor(math.deg(math.atan(p.altura/p.comprimento))).." graus"
end
if p==ac.corredor then
t=t..", aberto nas pontas"
end
if p==ac.bola then
t=t..(p.entrada and", com porta"or", fechada")
end
if p==ac.predio then
t=t..", "..p.andares.." andares, porta na frente"
end
return t
end
local function fC()
hm.Text=fz()
ap(p)
end
p.atualizar=fC
botao,hm=ba(aba,nome,fz(),"Criar",function()
if cM then
if cM.projeto==p then cM=nil else ai("Espere a outra terminar")end
return
end
botao.Text="Parar"
fA(p,function()botao.Text="Criar"end)
end)
ae(aba,"👁 Ver antes","Mostra onde vai ficar.",function(v)
p.previa=v
if v then ap(p)else bD(p)end
end,iY)
ae(aba,"Criar na frente","Desligado: cria em volta de você.",function(v)
p.frente=v
if p.previa then ap(p)end
end,Color3.fromRGB(60,140,220),p.frente)
ah(aba,"Distância",function()return p.frenteDist or 12 end,
function(v)p.frenteDist=v end,2,0,false,function()
if p.previa then ap(p)end
end)
for _,c in ipairs(campos)do
local hk,bB,cQ,gv,par=c[1],c[2],c[3],c[4],c[5]
ah(aba,hk,function()return p[bB]end,function(v)p[bB]=v end,
cQ,gv,par,fC)
end
end
bg("Bloco",function()
ae(cr,"Mostrar guia","Bloco verde onde vai a madeira.",fj)
ae(cr,"Travar guia","A guia para de seguir a câmera.",function(v)bM=v end)
local ci
ar.soltarColoca=function()ci(false)end
ci=ae(cr,"Colocar sozinho","Coloca madeira na guia sem parar.",function(v)
df(v)
if v and not ak then ci(false)end
end)
ah(cr,"Velocidade",function()return bQ end,
function(v)bQ=v end,1,1,false)
ah(cr,"Comprimento",function()return comprimento end,
function(v)comprimento=v end,3,3,false)
end)
bg("Cubo",function()
cc(bj,"CASA")
bc(bj,ac.casa,"Construir casa",{
{"Largura","largura",4,8,true},
{"Altura","altura",2,8,true},
{"Grossura","grossura",1,1,false},
})
ae(bj,"Piso","Coloca chão dentro da casa.",function(v)
ac.casa.chao=v
ac.casa.atualizar()
end,nil,true)
ae(bj,"Janelas","Abre janelas nas paredes.",function(v)
ac.casa.janela=v
ac.casa.atualizar()
end,nil,true)
ah(bj,"Tam. janela",function()return ac.casa.janelaLargura end,
function(v)ac.casa.janelaLargura=v;ac.casa.janelaAltura=v end,1,2,false,
function()ac.casa.atualizar()end)
ah(bj,"Altura janela",function()return ac.casa.janelaAlturaPe end,
function(v)ac.casa.janelaAlturaPe=v end,1,1,false,
function()ac.casa.atualizar()end)
do
local e=ac.letra
cc(bj,"LETRAS GIGANTES")
local y=cB(bj,119,"Letra")
texto(bj.cartao,"Escreva aqui",26,y+44,200,32,26,aA,Enum.Font.GothamBold)
local dr=aD("TextBox",{
Name="CampoLetra",
Position=UDim2.new(0,232,0,y+30),
Size=UDim2.new(0,290,0,60),
BackgroundColor3=Color3.fromRGB(10,12,15),
Text=e.texto,
PlaceholderText="Ex: P",
TextColor3=aA,
TextSize=30,
Font=Enum.Font.GothamBold,
ClearTextOnFocus=false,
},bj.cartao)
cO(dr,16)
dr.FocusLost:Connect(function()
e.texto=string.sub(dr.Text,1,40)
dr.Text=e.texto
e.atualizar()
end)
bc(bj,e,"Construir letras",{
{"Tamanho","tamanho",1,2,false},
{"Grossura","fundura",1,1,false},
})
end
end)
bg("Predio",function()
local e=ac.predio
bc(dW,e,"Construir prédio",{
{"Andares","andares",1,1,false},
{"Largura","largura",4,16,true},
{"Comprimento","comprimento",4,20,true},
{"Alt. do andar","altura",2,8,true},
{"Larg. escada","rampa",2,2,true},
{"Grossura","grossura",1,1,false},
})
ae(dW,"Janelas","Abre janelas em todos os andares.",function(v)
e.janela=v
e.atualizar()
end,nil,true)
ae(dW,"Piso","Coloca chão no térreo.",function(v)
e.chao=v
e.atualizar()
end,nil,true)
end)
bg("Texturas",function()
cc(bV,"PLATAFORMA")
bc(bV,ac.plataforma,"Construir plataforma",{
{"Largura","largura",2,4,true},
{"Camadas","camadas",1,1,false},
})
cc(bV,"ESCADA LISA")
bc(bV,ac.escada,"Construir escada",{
{"Largura","largura",2,2,true},
{"Altura","altura",2,2,true},
{"Comprimento","comprimento",4,4,true},
{"Camadas","camadas",1,1,false},
})
end)
bg("Corredor",function()
bc(ek,ac.corredor,"Construir corredor",{
{"Largura","largura",2,4,true},
{"Altura","altura",2,4,true},
{"Comprimento","comprimento",4,4,true},
{"Grossura","grossura",1,1,false},
{"Camadas piso","chao",1,0,false},
})
ae(ek,"Teto","Coloca teto no corredor.",function(v)
ac.corredor.teto=v
ac.corredor.atualizar()
end,nil,true)
end)
bg("Bola",function()
ae(dJ,"Esfera lisa","Desligado: faz em degraus.",function(v)
ac.bola.lisa=v
if ac.bola.atualizar then ac.bola.atualizar()end
end,nil,true)
ae(dJ,"Porta","Desligado: esfera fechada.",function(v)
ac.bola.entrada=v
if ac.bola.atualizar then ac.bola.atualizar()end
end,nil,true)
bc(dJ,ac.bola,"Construir esfera",{
{"Raio","raio",2,4,true},
{"Grossura","grossura",1,1,false},
})
ah(dJ,"Larg. porta",function()return ac.bola.entradaLargura end,
function(v)ac.bola.entradaLargura=math.max(2,v)end,1,2,false,
function()ac.bola.atualizar()end)
ah(dJ,"Altura porta",function()return ac.bola.entradaAltura end,
function(v)ac.bola.entradaAltura=math.max(4,v)end,1,4,false,
function()ac.bola.atualizar()end)
end)
bg("GEF",function()
local e=ac.gef
bc(gF,e,"Construir jaula",{
{"Largura","largura",4,8,true},
{"Altura","altura",2,6,true},
{"Espaço barras","espaco",1,0,false},
{"Grossura","grossura",1,1,false},
})
ae(gF,"Tirar teto","Jaula aberta em cima.",function(v)
e.teto=not v
e.atualizar()
end)
ae(gF,"Piso","Coloca chão na jaula.",function(v)
e.chao=v
e.atualizar()
end)
end)
bg("Combate",function()
el.montar(cR,aX,ae,ah,ba)
end)
bg("Martelo",function()
cq=ae(aW,"Sem espera","Coloca madeira mais rápido.",function(v)
dw,bR=v,false
if not v then
bp()
bq()
end
ai(v and"Modo rapido ligado"or"Modo normal")
end,Color3.fromRGB(220,170,40))
ae(aW,"Rápido ao construir","Liga o Sem espera sozinho.",function(v)
hM=v
end,nil,true)
ae(aW,"Madeira sem sombra","Deixa o jogo mais leve.",cg,nil,true)
cg(true)
ba(aW,"Reescanear madeira","Acha a contagem de madeira.","Buscar",gA)
local hd
ba(aW,"Dados do martelo","Copia para corrigir erros.","Copiar",function()
local iy=gk()
hd.Text=string.sub(iy,1,6000)
if setclipboard and pcall(setclipboard,iy)then ai("Dados copiados")end
end)
do
local y=cB(aW,320)
local ip=aD("ScrollingFrame",{
Position=UDim2.new(0,20,0,y+16),
Size=UDim2.new(0,503,0,290),
BackgroundColor3=Color3.fromRGB(10,12,15),
ScrollBarThickness=8,
CanvasSize=UDim2.new(0,0,0,0),
AutomaticCanvasSize=Enum.AutomaticSize.Y,
},aW.cartao)
hd=aD("TextBox",{
Position=UDim2.new(0,10,0,6),
Size=UDim2.new(1,-20,0,0),
AutomaticSize=Enum.AutomaticSize.Y,
BackgroundTransparency=1,
Text="Segure o martelo e toque em Copiar",
TextColor3=aA,
TextSize=20,
Font=Enum.Font.Code,
ClearTextOnFocus=false,
MultiLine=true,
TextWrapped=true,
TextXAlignment=Enum.TextXAlignment.Left,
TextYAlignment=Enum.TextYAlignment.Top,
},ip)
end
end)
bg("Ar",function()
ae(iv,"Ligar modo no ar","Constrói sem precisar de apoio.",function(v)
ar.ligado,ar.pilha=v,0
ai(v and"Modo no ar ligado"or"Modo no chão")
end,Color3.fromRGB(60,140,220))
ah(iv,"Altura",function()return ar.altura end,
function(v)ar.altura=v end,2,0,false)
end)
local function dK(aba,proj)
local botao,hm
botao,hm=ba(aba,"Construir","Cria na sua frente.","Criar",function()
if cM then
if cM.projeto==proj then cM=nil else ai("Espere a outra terminar")end
return
end
if proj.carregando then return ai("Ainda lendo o modelo")end
if not as()then return ai("Segure o martelo")end
task.spawn(function()
if not proj.preparar()then return end
hm.Text="Usa "..#proj.formas.." madeiras."
botao.Text="Parar"
fA(proj,function()botao.Text="Criar"end)
end)
end)
local function bA()
if not proj.previa then return end
task.spawn(function()
if proj.preparar()then
hm.Text="Usa "..#proj.formas.." madeiras."
ap(proj)
end
end)
end
ae(aba,"👁 Ver antes","Mostra onde vai ficar.",function(v)
proj.previa=v
if v then
ap(proj)
bA()
else
bD(proj)
end
end,iY)
ah(aba,"Altura",function()return proj.altura end,
function(v)proj.altura=math.min(v,150)end,5,10,false,bA)
ba(aba,"Virar","Se ficar de lado ou de costas.","Virar",function()
proj.giro=(proj.giro+1)%4
bA()
end)
end
bg("Tung",function()dK(is,ac.modelo)end)
bg("Porco",function()dK(ig,ac.porco)end)
bg("Tirar Lag",function()
el.montarAntiLag(iL,ae,ah)
end)
ff(cr)
end)
local cS=1
local function bG(n)
cS=n
dn.Visible=n==1
bo.Visible=n==2
aZ.Position=UDim2.new(0,13,0,n==1 and 586 or 240)
iW.Rotation=n==1 and-40 or 40
jj.Rotation=n==1 and 40 or-40
gu.Rotation=n==2 and-40 or 40
gJ.Rotation=n==2 and 40 or-40
end
gP.Activated:Connect(function()
at()
bG(cS==1 and 0 or 1)
end)
gx.Activated:Connect(function()
at()
bG(cS==2 and 0 or 2)
end)
bG(1)
local function fH(t)
for _,par in ipairs({{"[áàâãÁÀÂÃ]","a"},{"[éêÉÊ]","e"},{"[íÍ]","i"},{"[óôõÓÔÕ]","o"},
{"[úÚ]","u"},{"[çÇ]","c"}})do
for letra in string.gmatch(par[1],"[\194-\244][\128-\191]+")do t=string.gsub(t,letra,par[2])end
end
return string.lower(t)
end
eV:GetPropertyChangedSignal("Text"):Connect(function()
local fu=fH(eV.Text)
local fP=nil
for _,aba in ipairs(hU)do
aba.botao.Visible=string.find(fH(aba.busca),fu,1,true)~=nil
if aba.botao.Visible then fP=fP or aba end
end
if fu~=""and fP then bG(fP.lista==bo and 2 or 1)end
end)
env.ConstrutorLimpar=function()
cM=nil
el.desligar()
el.desligarAntiLag()
df(false)
fj(false)
dw=false
bp()
bq()
cg(false)
fs:Disconnect()
for _,p in pairs(ac)do
p.previa=false
bD(p)
end
for _,c in ipairs(cI)do c:Disconnect()end
hq:Disconnect()
if fS then fS:Disconnect()end
gui:Destroy()
end
_G.HubTestLimpar=env.ConstrutorLimpar
