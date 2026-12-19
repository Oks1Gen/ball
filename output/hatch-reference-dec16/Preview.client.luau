local pl=game.Players.LocalPlayer
local gui=pl.PlayerGui.HatchFilm
local ui=pl.PlayerScripts.Client.CollectorUI
local art=require(ui.HatchPerformer)
local themes=require(ui.HatchThemes)
local original=art.previewBase or art.new
art.previewBase=original
local step,pulse=themes.step,themes.pulse
local pi,sin,cos=math.pi,math.sin,math.cos
local white=Color3.new(1,1,1)
local pos=UDim2.fromOffset
art.new=function(parent,source,theme,pet,side,chance,track,...)
local draw,idle=original(parent,source,theme,pet,side,chance,track,...)
local mode=gui:GetAttribute("Variant") or 1
local leg=track.rank>=5
local group=parent:FindFirstChild("Slot"..side)
local tint=Color3.fromHex(leg and "FFB12B" or "AB50FF")
local hot=Color3.fromHex(leg and "FFF69D" or "FFB3FF")
local dark=art.frame(group,"Twilight",6,Color3.fromHex(leg and "231023" or "1B0A41"))
dark.Size=UDim2.fromScale(1,1) dark.Position=UDim2.fromScale(.5,.5)
local sun=art.glow(group,10,hot)
local fx=Instance.new("Folder",group) fx.Name="Shot"
local circles,stars,lines={},{},{}
for i=1,3 do
local f=art.frame(fx,"Arc",10)
art.round(f)
local s=Instance.new("UIStroke",f) s.Color=i==2 and white or tint
circles[i]={f,s}
end
for j=1,48 do
local color=j%3==0 and white or (j%3==1 and hot or tint)
local a=art.frame(fx,"Point",11,color) local b=art.frame(fx,"Point",11,color)
art.round(a) art.round(b)
stars[j]={a,b}
end
for j=1,48 do
local f=art.frame(fx,"Light",10,j%2==0 and hot or tint)
art.round(f) lines[j]=f
end
local function spark(j,x,y,r,o,angle)
local a,b=stars[j][1],stars[j][2]
a.Position=pos(x,y) b.Position=a.Position
a.Size=pos(.18*r,r) b.Size=pos(r*.8,.18*r)
a.Rotation=angle b.Rotation=angle
a.BackgroundTransparency=1-o b.BackgroundTransparency=1-o
end
local function ring(i,x,y,d,squash,w,o,rot)
local f,s=unpack(circles[i])
f.Position=pos(x,y) f.Size=pos(d,d*squash) f.Rotation=rot or 0
s.Thickness=math.max(w,.1) s.Transparency=1-o
end
local function ray(i,x1,y1,x2,y2,w,o)
local f=lines[i] local dx,dy=x2-x1,y2-y1
f.Position=pos((x1+x2)/2,(y1+y2)/2)
f.Size=pos(math.sqrt(dx*dx+dy*dy)+w*.55,w) f.Rotation=math.deg(math.atan2(dy,dx)) f.BackgroundTransparency=1-o
end
local function flight(t)
local u=step(t,0,leg and 1.37 or 1.14)
local a=u*2*pi
local dx=sin(a)*(leg and 1.95 or 1.51)
local dy=leg and -.63*sin(2*a)*sin(.5*a)-.22*sin(.5*a) or -.68*sin(.5*a)+.46*sin(a)
return dx,dy,u
end
local function frame(t,x,y,unit,h,...)
draw(t,x,y,unit,h,...)
local a=t-track.burst
local q=step(a,0,.22)*(1-step(a,leg and 1.55 or 1.25,leg and 2.04 or 1.76))
dark.BackgroundTransparency=1-(mode==3 and .72 or mode==2 and .38 or .18)*q
sun.ImageTransparency=1
for _,c in circles do c[2].Transparency=1 end
for i,f in lines do f.BackgroundTransparency=1 stars[i][1].BackgroundTransparency=1 stars[i][2].BackgroundTransparency=1 end
if a<0 or a>= (leg and 2.1 or 2.05) then return end
local v=group:FindFirstChildWhichIsA("ViewportFrame")
if not v then return end
local u=unit
local dx,dy,yaw,roll,pitch,scale,opacity,brightness=0,0,0,0,.09,1,step(a,.035,.23),1
local y0=y-u*.105
local shine,glowY=.7,y0
if mode==1 then
local land=leg and .89 or .72
local jump=math.min(1,a/land)
local rebound=math.max(a-land,0)
local kick=math.exp(-rebound*4.8)*math.abs(sin(rebound*10.4))
dy=.43-(leg and 1.45 or 1.20)*4*jump*(1-jump)-.61*kick-.43*step(rebound,.22,.71)
yaw=(leg and -1 or 1)*(.68*sin(jump*pi)+.21*kick)
roll=(leg and -.18 or .3)*sin(jump*2*pi)-.11*kick
pitch=.09-.38*sin(jump*pi*2)
scale=(.32+.67*step(a,.04,.48))*(1+.18*pulse(a,land-.07,.18)-.12*kick)
local z=step(rebound,0,.71)
local power=step(a,land-.05,land+.055)*(1-z)
shine=power glowY=y0+u
for i=1,3 do
local k=step(rebound,.056*(i-1),.69+.09*i)
ring(i,x,y0+1.53*u,(1+5*k)*u,.21,u*.05*(1-k)+1,power*(i==2 and 1 or .82))
end
for i=1,48 do
local l=(i*.618)%1 local b=pi*2*i/48
local speed=1.65+1.9*l
local height=(leg and 3.7 or 3.05)*(.32+.68*((i*.31)%1))
local xx=x+u*cos(b)*(.28+speed*z)
local yy=y0+u*(1.46+sin(b)*.32*z-height*4*z*(1-z))
spark(i,xx,yy,u*(.11+.24*l),power^0.55,i*11+z*130)
if leg then ray(i,x+cos(b)*u*(.5+z),y0+u*(1.46-.4*z),xx,yy,u*.019,power*.39) end
end
elseif mode==2 then
local k
dx,dy,k=flight(a)
yaw=-1.05*cos(2*pi*k)*sin(pi*k)^.5
roll=.33*sin(3*pi*k)
scale=.28+.73*step(k,0,.92)+.14*sin(3*pi*k)
shine=.82*q glowY=y0+dy*u
for i=1,48 do
local f=(i-1)/48
local x1,y1=flight(a-f*.64) local x2,y2=flight(a-i/48*.64)
local power=q*(1-f)*step(a-f*.64,0,.12)
local w=u*(.038+.079*(1-f))
ray(i,x+u*x1,y0+u*y1,x+u*x2,y0+u*y2,w,power)
spark(i,x+u*(x1+.31*f*sin(i*8)),y0+u*(y1+.55*f*cos(i*2)),u*(.12+.18*((i*.48)%1)),power^.6,i*28+90*a)
end
local b=step(k,.74,1)
ring(1,x,y0,u*(.65+3*b),1,u*.04,.86*q*sin(pi*b))
ring(2,x,y0,u*(.54+2.9*b),1,u*.018,.78*q*sin(pi*b))
else
local reveal=leg and .91 or .66
local fill=step(a,reveal-.085,reveal+.12)
local charge=step(a,.06,reveal)
local flash=pulse(a,reveal-.12,.41)
scale=.33+.52*step(a,.02,.49)+.15*fill+.24*flash
dy=.29-.47*charge+.18*step(a,reveal,1.52)
brightness=.06+.94*fill
yaw=.42*(1-fill)*sin(a*4)
roll=-.07*(1-fill)
shine=(.84+.16*flash)*q
glowY=y0+dy*u
for i=1,3 do
local rad=(2.85+.36*i-.5*charge+.6*fill)*u
ring(i,x,glowY,rad,1,u*(i==1 and .041 or .014),q*(i==2 and .97 or .71))
end
for i=1,48 do
local b=i*2*pi/48+a*.4
local l=.5+.5*cos(i*7)
local r=u*(1.37+.34*fill+.18*l)
local spread=1.4+1.9*l+.95*flash
local power=q*(.45+.53*l)
ray(i,x+cos(b)*r,glowY+sin(b)*r,x+cos(b)*spread*u,glowY+sin(b)*spread*u,u*(.013+.033*l),power*.68)
local d=u*(1.65+.65*sin(i*22+a*2)+.55*fill)
spark(i,x+cos(-b)*d,glowY+sin(-b)*d,u*(.076+.215*l),power,i*56+a*41)
end
end
sun.Position=pos(x+dx*u,glowY) sun.Size=pos(5.5*u,5.5*u) sun.ImageTransparency=1-shine
local blend=1-step(a,leg and 1.56 or 1.28,leg and 2.1 or 1.90)
local cam=v.CurrentCamera
local d=cam.CFrame.Position.Magnitude
local eye=CFrame.lookAt(Vector3.new(0,d*pitch,-d),Vector3.zero)
local cf=CFrame.Angles(0,yaw,0)*eye*CFrame.Angles(0,0,roll)
cam.CFrame=if leg then cam.CFrame:Lerp(cf,blend) else cf
cam.FieldOfView+=(math.deg(2*math.atan(math.tan(math.rad(12))*v.Size.Y.Offset/(u*2.75*1.58*scale)))-cam.FieldOfView)*blend
v.Position=v.Position:Lerp(pos(x+dx*u,y0+dy*u),blend)
v.ImageTransparency=1-opacity
v.ImageColor3=Color3.new(brightness,brightness,brightness)
end
return frame,idle
end
return "ready"
