local p=game.Players.LocalPlayer local g=p.PlayerGui local s=game.ReplicatedStorage local r=require(s.Packages.React) local rr=require(s.Packages.ReactRoblox) local cfg=require(s.Shared.GameConfig) local stage=require(p.PlayerScripts.Client.CollectorUI.HatchStage)
s.Shared:WaitForChild('HatchVisuals',10) local gui=Instance.new("ScreenGui",g) gui.Name="HatchFilm" gui.IgnoreGuiInset=true gui.DisplayOrder=500 local sz=workspace.CurrentCamera.ViewportSize local root=rr.createRoot(gui)
local function show(id,k,t)
local pet=table.clone(cfg.eggPets(id,1)[k]) pet.sourceWorld=1 pet.eggId=id pet.uid=tostring(k)
root:render(r.createElement(stage,{key=id..tostring(t),Width=sz.X,Height=sz.Y,Hatched={pet},EggId=id,Data={world=1},PreviewTime=t,Close=function()end}))
end
local e=Instance.new("BindableEvent",p.PlayerGui) e.Name="HatchFilmRoll"
e.Event:Connect(function(variant) gui:SetAttribute('Variant',variant) gui:SetAttribute('DoneUncommon',nil) gui:SetAttribute('DoneCommon',nil)
for _,pair in {{"Common",4},{"Uncommon",5}} do
local start=os.clock()
show(pair[1],pair[2],nil)
task.wait(1)
repeat task.wait(.03) local tap=gui:FindFirstChild("HatchTapArea",true) until (tap and not tap.Visible) or os.clock()-start>14
gui:SetAttribute("Done"..pair[1],os.clock()-start)
task.wait(.85)
end end)
show("Uncommon",5,5.1) task.wait(1.6) show("Common",4,0) task.wait(1.2) return {tostring(sz),#gui:GetDescendants()}
