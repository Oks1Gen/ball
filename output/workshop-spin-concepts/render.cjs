const {createCanvas,loadImage,GlobalFonts}=require('../../.tools/hatch-cinematics/work/node_modules/@napi-rs/canvas');
const fs=require('fs'),{spawn}=require('child_process'),{once}=require('events');
const ff='.tools/learning/strike/lib/imageio_ffmpeg/binaries/ffmpeg-win-x86_64-v9.0.2.exe';
GlobalFonts.registerFromPath('C:/Windows/Fonts/ariblk.ttf','Heavy');
const W=1280,H=720, pi=Math.PI,tau=pi*2, FPS=60, sec=7.4, hit=5.13,lock=4.78;
const canvas=createCanvas(W,H);let c=canvas.getContext('2d'),imgs={},bg,cache={};
const ink='#090f27', white='#ffffff', gold='#ffdb42', mint='#5cffad', ice='#62eeff', purple='#ce93ff';
const nm=['Wind','Frost','Flame','Storm','Cosmic','Golden','Diamond','Rainbow'];
const cols=[mint,ice,'#ff9945',purple,'#ff81be',gold,'#5aefff','#ff8dd7'];
const dark=['#068d78','#1976d4','#df3017','#7131dd','#ac207b','#e37500','#2366ee','#9955ef'];
const odds=['55%','28%','12%','4.5%','0.5%','59.34%','0.60%','0.06%'];
const titles=['','Snow Pup','Scarlet Mushroom','Bloom Fox'],form=[0,1,5,3],name=['','01-mutation-wheel','02-upgrade-dial','03-mutation-reel'];
const clamp=x=>Math.min(1,Math.max(0,x)),sm=x=>clamp(x)**2*(3-2*clamp(x)),ease=x=>1-(1-clamp(x))**3,frac=x=>x-Math.floor(x),rnd=x=>frac(Math.sin(x*92.321+343.7)*2378.202);
const pop=x=>1-Math.exp(-7*Math.max(0,x))*Math.cos(11*Math.max(0,x));
function at(x,y,r,s,fn){c.save();c.translate(x,y);c.rotate(r);c.scale(s,s);fn();c.restore()}
function alpha(a,fn){if(a<=0)return;c.save();c.globalAlpha*=clamp(a);fn();c.restore()}
function grad(y,h,...cs){let g=c.createLinearGradient(0,y,0,y+h);cs.forEach((v,i)=>g.addColorStop(i/(cs.length-1),v));return g}
function draw(f,l,w){if(f){c.fillStyle=f;c.fill()}if(l&&w){c.lineJoin='round';c.lineCap='round';c.strokeStyle=l;c.lineWidth=w;c.stroke()}}
function disc(x,y,r,f,l,w){c.beginPath();c.arc(x,y,r,0,tau);draw(f,l,w)}
function line(P,col,w){c.beginPath();P.forEach(([x,y],i)=>i?c.lineTo(x,y):c.moveTo(x,y));draw(null,col,w)}
function poly(P,f,l,w){c.beginPath();P.forEach(([x,y],i)=>i?c.lineTo(x,y):c.moveTo(x,y));c.closePath();draw(f,l,w)}
function rect(x,y,w,h,r,f,l,b){c.beginPath();c.roundRect(x,y,w,h,r);draw(f,l,b)}
function txt(s,x,y,size,color=white,out=5,align='center',border=ink){
c.font=size+'px Heavy';c.textAlign=align;c.textBaseline='middle';c.lineJoin='round';
if(out){c.lineWidth=out;c.strokeStyle=border;c.strokeText(s,x,y+1)}c.fillStyle=color;c.fillText(s,x,y)}
function glow(x,y,r,col,a=1){alpha(a,()=>{let g=c.createRadialGradient(x,y,0,x,y,r);g.addColorStop(0,col);g.addColorStop(1,col+'00');disc(x,y,r,g)})}
function arc(x,y,r,a,b,width,color){c.beginPath();c.arc(x,y,r,a-pi/2,b-pi/2);c.lineCap='butt';c.lineWidth=width;c.strokeStyle=color;c.stroke()}
function ray(x,y,r,col,rot=0){at(x,y,rot,r,()=>poly([[0,-1],[.2,-.25],[.8,0],[.2,.22],[0,1],[-.2,.22],[-.8,0],[-.2,-.25]],col))}
function star(x,y,r,col,l,w){let ps=[];for(let i=0;i<10;i++){let b=i*pi/5;ps.push([x+r*(i%2?.54:1)*Math.sin(b),y-r*(i%2?.54:1)*Math.cos(b)])}poly(ps,col,l,w)}
function icon(i,x,y,s,r=0){at(x,y,r,s/64,()=>{
const K=ink
if(i===0){for(let j of [0,1,2]){let y=(j-1)*15,a=18-j*5;for(let [cl,w] of [[K,11],[white,6]]){c.beginPath();c.moveTo(-26+j*4,y);c.lineTo(a,y);c.bezierCurveTo(a+16,y,a+12,y+(j===2?18:-17),a+2,y+(j===2?10:-10));draw(null,cl,w)}}}
if(i===1){for(let [cl,w] of [[K,10],[white,5]])for(let j=0;j<6;j++)at(0,0,j*pi/3,1,()=>{line([[0,0],[0,-27]],cl,w);line([[-8,-21],[0,-14],[8,-21]],cl,w)})}
if(i===2){c.beginPath();c.moveTo(-4,-30);c.bezierCurveTo(10,-22,13,-8,12,-4);c.lineTo(20,-12);c.bezierCurveTo(40,28,2,36,-14,25);c.bezierCurveTo(-40,10,-10,-6,-16,-15);c.lineTo(-7,-8);c.quadraticCurveTo(0,-18,-4,-30);draw('#ff6023',K,5);poly([[-1,-6],[11,12],[7,22],[-5,24],[-12,16]],'#fff979')}
if(i===3){poly([[1,-31],[24,-31],[8,-6],[25,-7],[-13,33],[-6,6],[-24,9]],grad(-31,64,'#ffffb1','#ffb900'),K,5)}
if(i===4){disc(0,0,20,'#9b37ec',K,5);c.beginPath();c.ellipse(0,1,30,8,-.52,0,tau);draw(null,K,9);draw(null,'#fff37e',5);ray(16,-19,12,white)}
if(i===5)star(0,0,29,grad(-30,60,'#fffec3','#ffad00'),K,5)
if(i===6){poly([[-30,-7],[-17,-22],[17,-22],[30,-7],[0,25]],ice,K,5);poly([[-14,-7],[0,23],[10,-7]],'#2489f4');poly([[-14,-7],[0,-22],[10,-7]],white);line([[-27,-7],[27,-7]],K,3)}
if(i===7){for(let j=0;j<5;j++)arc(0,12,26-j*4.8,-pi/2,pi/2,6,[K,'#fc5b90','#ffe240','#6bee94','#829aff'][j]);disc(-23,13,7,white,K,3);disc(23,13,7,white,K,3)}
})}
function pet(id,x,y,side,rot=0,win=false,sil=false){
let im=imgs[win&&id===2?4:id];let ratio=im.width/im.height;
at(x,y,rot,1,()=>{let w=side*Math.min(1,ratio),h=side/Math.max(1,ratio);c.drawImage(im,-w/2,-h/2,w,h)})}
function pill(x,y,w,h,text,color,size){rect(x-w/2,y-h/2+4,w,h,Math.min(18,h/2),ink);rect(x-w/2,y-h/2,w,h,Math.min(18,h/2),grad(y-h/2,h,'#354974','#1a2449'),ink,5);txt(text,x,y,size,color,4)}
function board(x,y,w,h){rect(x,y+9,w,h,30,ink,ink,7);rect(x,y,w,h,30,grad(y,h,'#395682','#1b2c51','#111c3a'),ink,7);rect(x+5,y+5,w-10,h-10,25,null,'#7396bb',2)}
function burst(x,y,r,t,col,n=16){at(x,y,t*.24,1,()=>{for(let j=0;j<n;j++)at(0,0,j*tau/n,1,()=>{poly([[0,0],[-r*.088,-r],[r*.09,-r]],grad(-r,r,col+'00',col+'47',col+'00'))})})}
function playfield(id,t){c.drawImage(bg,0,0);let color=cols[form[id]];glow(640,350,620,color,.15);for(let n=0;n<45;n++){let x=rnd(n)*1280,y=750-frac(t*.064+rnd(n+123))*780;alpha(.25+.24*Math.sin(n+t*3),()=>ray(x,y,3+rnd(n+456)*8,white,n+t*.4))}}
function spin(id,t){const end=4.78;
if(id===1){if(t<.46)return -3.09-.045*sm(t/.46);let u=clamp((t-.46)/(end-.46));return -3.135*(1-u)**2.12}
if(id===2){if(t<.4)return -2.63-.052*sm(t/.4)
if(t<4.02)return .041-2.723*(1-clamp((t-.4)/3.62))**1.93
if(t<4.61)return .041-.048*sm((t-4.02)/.59)
return -.007+.007*sm((t-4.61)/.17)}
if(t<.45)return -26.4-.35*sm(t/.45)
if(t<3.87)return -.82-25.93*(1-clamp((t-.45)/3.42))**1.86
if(t<4.08)return -.82+.022*sm((t-3.87)/.21)
if(t<4.62)return -.798+.835*sm((t-4.08)/.54)
return .037*(1-sm((t-4.62)/.16))}
function pointer(x,y,r=0,s=1){at(x,y,r,s,()=>{poly([[-32,-11],[32,-11],[25,12],[0,52],[-25,12]],grad(-10,60,'#fffbc8',gold,'#ff900b'),ink,6);poly([[-20,-2],[20,-2],[0,31]],white);disc(0,3,7,ink);disc(0,2,3,'#fac837')})}
function row(x,y,w,id,active,sz=1){at(x,y,0,sz,()=>{rect(0,-26,w,52,15,active?grad(-26,52,cols[id],dark[id]):'#142140',active?white:ink,active?3:2);disc(29,0,22,grad(-22,44,cols[id],dark[id]),ink,3);icon(id,29,0,35);txt(nm[id],64,0,23,active?white:cols[id],3,'left');txt(odds[id],w-15,0,22,white,3,'right')})}

const segments=[[1,7],[0,11],[2,6],[0,11],[1,7],[0,11],[3,4.5],[1,7],[0,11],[2,6],[0,11],[1,7],[4,.5]]
function wheel(t,spin){
let q=frac(.054-spin),ang=-q*tau,sel=1,now=0;
for(let [i,w] of segments){if(q*100>=now&&q*100<now+w)sel=i;now+=w}
let x=393,y=369,locked=t>=lock
glow(x,y,390,cols[sel],.28);burst(x,y,475,t,ice,20)
at(x,y,0,1,()=>{
disc(0,11,282,ink,ink,6);disc(0,0,282,grad(-280,560,'#fffa9e','#ffc130','#f08300'),ink,7)
disc(0,0,263,grad(-263,526,'#854513','#3e2640'),ink,4)
let a=ang
for(let [i,w] of segments){
let b=a+w*.01*tau
c.beginPath();c.moveTo(0,0);c.arc(0,0,248,a-pi/2,b-pi/2);c.closePath()
let g=c.createRadialGradient(0,0,90,0,0,249);g.addColorStop(0,dark[i]);g.addColorStop(.83,cols[i]);g.addColorStop(1,dark[i]);draw(g,ink,3)
arc(0,0,235,a+.008,b-.008,4,'#ffffff77')
let mid=(a+b)/2
if(w>1){let ix=183*Math.sin(mid),iy=-183*Math.cos(mid);icon(i,ix,iy,Math.min(67,9.5*w),mid)}
a=b}
let v=ang-.005*pi;
disc(220*Math.sin(v),-220*Math.cos(v),17,'#ff87d8',ink,3);icon(4,220*Math.sin(v),-220*Math.cos(v),26,v)
for(let j=0;j<40;j++){let v=j*tau/40+ang;disc(271*Math.sin(v),-271*Math.cos(v),5.8,j%2?'#fffbd3':'#fff34f','#9d530b',1.8)}
for(let j=0;j<8;j++){let v=j*tau/8+ang;ray(271*Math.sin(v),-271*Math.cos(v),9+4*Math.sin(t*7+j),white)}
disc(0,0,118,grad(-118,236,'#fffada','#ffba13','#f27803'),ink,6)
disc(0,0,105,'#132142',ink,4);glow(0,0,98,cols[sel],.77)
pet(1,0,-6+4*Math.sin(t*3),193,.06*Math.sin(t*4))
pill(0,87,166,43,"Snow Pup",white,23)
let phase=frac(-q*40),kick=Math.sin(pi*clamp(phase*3))*sm((4.8-t)*2)
pointer(0,-288,-.21*kick,1.08)
})
board(749,113,399,498)
txt("MUTATIONS",949,120,49,grad(95,55,white,'#8de7ff'),8)
txt("Mutation odds",948,177,21,'#c7e6ff',3)
for(let i=0;i<5;i++)row(779,228+60*i,339,i,i===sel)
line([[789,514],[1109,514]],'#536991',2)
txt(locked?nm[sel]+' locked!':"Spinning"+'.'.repeat(1+Math.floor(t*4)%3),947,554,28,locked?cols[sel]:white,5)
}
function dial(t,spin){
const a=(spin-.019)*tau,ang=frac(a/tau),good=ang>=.4;
let x=838,y=361
burst(x,y,446,t,gold)
board(97,117,391,487)
txt('PET FORMS',290,125,49,grad(93,56,white,'#ffda48'),8)
for(let j=0;j<5;j++){
let x=158+j*68,y=208
rect(x-29,y-29,58,58,15,j<3?'#3cc383':'#132042',ink,4)
if(j<3)pet(2,x,y+Math.sin(j+t*4)*2,49)
else txt('+',x,y-1,31,'#798bb3',2)}
txt('3 of 5 pets',290,269,22,'#dbe8ff',4)
for(let i=0;i<3;i++)row(126,331+61*i,333,i+5,false)
rect(126,489,333,52,15,'#471c3b',ink,3);txt('Fail',151,515,23,'#ff838a',3,'left');txt('40%',439,515,22,white,3,'right')
txt("Scarlet Mushroom",291,572,20,'#d6dbfa',3)
at(x,y,0,1,()=>{
glow(0,0,370,good?mint:'#ff5563',.24)
disc(0,10,277,ink,ink,7)
disc(0,0,277,grad(-277,554,'#acddff','#435483','#1b2251'),ink,6)
disc(0,0,263,'#172744',ink,4)
for(let j=0;j<100;j++){let b=j*tau/100;arc(0,0,j%5?251:247,b-.004,b+.004,j%5?9:17,j%5?'#84a4c4':white)}
arc(0,0,211,0,tau*.4,53,'#fa3b59');arc(0,0,211,tau*.4,tau,53,'#15e491')
arc(0,0,228,.01,tau*.4-.01,5,'#ff95a8');arc(0,0,228,tau*.4+.01,tau-.01,5,'#b3ffb2')
for(let j=0;j<50;j++){let b=j*tau/50;arc(0,0,211,b-.006,b+.006,53,'#141c4060')}
for(let j of [0,.4])arc(0,0,211,tau*j-.011,tau*j+.011,55,ink)
for(let j of [.2,.7]){let xx=211*Math.sin(tau*j),yy=-211*Math.cos(tau*j);disc(xx,yy,22,ink)
if(j<.5){line([[xx-8,yy-8],[xx+8,yy+8]],white,6);line([[xx+8,yy-8],[xx-8,yy+8]],white,6)}
else line([[xx-11,yy],[xx-3,yy+8],[xx+12,yy-9]],white,6)}
disc(0,0,175,grad(-175,350,'#1d3760','#101936'),ink,6)
glow(0,-60,162,'#ffac29',.36)
pet(2,0,-55+4*Math.sin(t*3.4),172,.04*Math.cos(t*3))
txt("60%",0,66,65,mint,8);txt("SUCCESS",0,121,22,white,4)
const speed=sm((4.1-t)*1.6)*sm((t-.35)*3)
for(let i=0;i<25;i++)arc(0,0,213,a-(i+1)*.036,a-i*.036,(1-i/25)*36,'rgba(255,244,138,'+(speed*.88*(1-i/25))+')')
at(0,0,a,1,()=>{glow(0,-235,64,'#ffff74',.74);pointer(0,-270,0,1.25)})
})
}
let list=[0,1,0,2,0,0,1,0,3,0,1,2,0,0,1,0,1,0,2,0,0,1,0,1,0,2,0,1,0,3,1,0,2,0,0]
function reel(t,spin){
let u=29+spin,k=Math.round(u),delta=u-k,active=list[k],locked=t>=lock
burst(640,350,770,t,'#b089ff',24)
txt('MUTATION RUSH',640,87,55,grad(50,72,white,'#ff9bfb'),9)
pill(640,151,230,42,'Bloom Fox',white,23)
pet(3,491,143,80,.11*Math.sin(t*4))
board(54,211,1172,294)
rect(68,225,1144,266,25,'#0e102c',ink,4)
for(let j=0;j<40;j++){let x=86+28.5*j;let col=(j+Math.floor(t*12))%4?'#496698':white;disc(x,220,3.8,col);disc(1280-x,496,3.8,col)}
c.save();c.beginPath();c.roundRect(68,225,1144,266,25);c.clip()
for(let j=k-4;j<=k+4;j++){
let d=j-u, id=list[j]??0,x=640+d*193;let scale=1-.13*clamp(Math.abs(d))-.10*clamp(Math.abs(d)/3)
at(x,357+10*clamp(Math.abs(d)),d*.018,scale,()=>{
rect(-93,-111,186,228,23,ink,ink,6)
rect(-93,-111,186,221,23,grad(-111,222,cols[id],dark[id]),ink,5)
rect(-85,-103,170,205,16,null,'#ffffff8a',3)
c.save();c.beginPath();c.roundRect(-84,-102,168,203,16);c.clip();burst(0,-18,179,t*.4,white,12)
poly([[-88,-95],[-28,-112],[-85,1]],'#ffffff39')
c.restore()
disc(0,-22,61,'#13224c95','#101939',4);disc(0,-22,54,grad(-76,108,cols[id],dark[id]),'#ffffff9c',2)
icon(id,0,-22,87)
txt(nm[id].toUpperCase(),0,69,24,white,5)
if(Math.abs(d)>.5)rect(-93,-111,186,228,23,'#0a0a3052')
})}
for(let j=0;j<2;j++){let g=c.createLinearGradient(j?1212:68,0,j?994:286,0);g.addColorStop(0,'#0e102ce7');g.addColorStop(1,'#0e102c00');rect(j?994:68,225,218,266,0,g)}
c.restore()
rect(534,232,212,250,27,null,ink,11);rect(534,232,212,250,27,null,locked?white:gold,6)
let b=Math.exp(-10*frac(u+.5))*8
pointer(640,206-b,0,1.08);pointer(640,508+b,pi,1.08)
for(let j=0;j<5;j++){let x=192+j*224;rect(x-103,577,206,62,18,'#111937e6',ink,3);icon(j,x-74,608,39);txt(nm[j],x-45,608,18,cols[j],2,'left');txt(odds[j],x+87,608,18,white,2,'right')}
}

function reveal(id,t){
let age=t-hit,u=clamp(age/.48),z=pop(age/.59),idx=form[id],color=cols[idx]
alpha(sm((age+.19)/.2),()=>{
rect(0,0,W,H,0,'#080d27a3')
glow(640,334,515,color,.67);burst(640,339,623,t*1.35,color,20)
for(let i=0;i<38;i++){
let a=rnd(i)*tau,r=(150+350*rnd(145+i))*ease(age/.65);
let x=640+Math.cos(a)*r,y=334+Math.sin(a)*r*.77+65*age**2;
alpha(1-sm((age-.54)/.74),()=>at(x,y,a+t*5,1,()=>rect(-5,-11,10,22,3,i%2?color:white)))}
for(let j=0;j<20;j++){let a=tau*rnd(j*8)+t*.16,r=177+rnd(376+j)*249
ray(640+r*Math.cos(a),326+r*.77*Math.sin(a),6+12*(1+Math.sin(t*5+j*7))/2,j%2?color:white,t*.5)}
if(id===3)for(let j=0;j<4;j++)at(640,314,j*tau/4+.6,1,()=>{
let pts=[[0,0]];for(let i=0;i<8;i++)pts.push([i*52,(-.5+rnd(33*j+i+Math.floor(t*9)))*75])
alpha(.55+.35*Math.sin(j+t*14),()=>{line(pts,'#9852ff',13);line(pts,'#ffecff',4)})})
for(let j=0;j<6;j++){let a=j*tau/6+t*.36,r=234+12*Math.sin(t*3+j);let x=640+Math.sin(a)*r,y=334+Math.cos(a)*r*.61
if(id===2)star(x,y,18,grad(y-15,30,white,gold),'#9d4500',3);else icon(idx,x,y,38,a)}
if(age>0&&age<.52)alpha(1-u,()=>disc(640,333,100+ease(u)*314,null,white,10*(1-u)))
at(640,322+Math.sin(age*3)*9-34*Math.sin(pi*u),0,Math.max(.001,z),()=>{
glow(0,0,234,white,.66)
pet(id,0,0,id===2?327:353,Math.sin(age*3)*.07,true)
})
at(640,81,0,Math.max(.001,pop((age-.05)/.49)),()=>pill(0,0,id===2?304:341,55,id===2?'FORM UPGRADED!':'NEW MUTATION!',white,26))
at(640,550,0,Math.max(.001,pop((age-.11)/.52)),()=>{
txt(nm[idx].toUpperCase()+'!',0,0,82,grad(-42,79,white,color,dark[idx]),11)
pill(0,88,326,54,titles[id],white,27)
})
})
alpha(Math.exp(-Math.abs(age)*15)*.91,()=>rect(0,0,W,H,0,white))
}
function frame(id,t){
let p=spin(id,t)
playfield(id,t)
if(t<hit+.08)alpha(1-sm((t-hit+.13)/.18),()=>at(640,360,0,1-.10*(1-sm(t/.35))+.02*Math.sin(t*.85)+.038*sm((t-lock+.1)/.4),()=>{c.translate(-640,-360);[null,wheel,dial,reel][id](t,p)}))
if(t>hit-.19)reveal(id,t)
}
function sound(id){
let hz=48000,buf=new Float32Array(hz*sec)
function tone(t,f,d,v,end=f,noise=0,attack=.005){for(let i=0;i<hz*d;i++){let p=i/hz,x=p/d;buf[Math.round(t*hz)+i]+=v*Math.min(1,p/attack)*Math.exp(-4.4*x)*(Math.sin(tau*(p*f+.5*(end-f)*p*x))+noise*(rnd(i+t)-.5))}}
tone(.02,202,.29,.26,410);tone(.18,385,.21,.17,625);tone(.424,163,.5,.3,52,.21)
let last=-10
for(let i=1;i<lock*600;i++){
let t=i/600,v=spin(id,t),vp=spin(id,t-1/600),a=[0,40,50,1][id],b=[0,-.054,-.019,.5][id]
if(Math.floor((vp+b)*a)!==Math.floor((v+b)*a)&&t-last>.029){
let base=[0,966,1550,700][id],speed=clamp((t-.36)/4.3)
tone(t,base*(1+speed*.28),.042,.125+speed*.13,base*.71,1,.0005)
tone(t,base*.38,.075,.11,base*.25,.15,.001);last=t
}}
tone(lock,302,.2,.4,70,.14);tone(lock,1206,.19,.15,1124)
tone(hit-.21,193,.22,.07,880,.4,.19)
tone(hit,164,.59,.56,36,.12)
let notes=[[0],[659,831,988,1318,1661],[523,659,784,1047,1318],[587,740,880,1175,1480]][id]
notes.forEach((f,j)=>{let time=hit+j*.069;tone(time,f,1.37,.17,f*.999);tone(time,f*2,1.03,.044);tone(time+.21,f,1.1,.051)})
for(let j=0;j<10;j++)tone(hit+.4+j*.117,notes[j%5]*2,.42,.032)
let audio=Buffer.alloc(buf.length*2);buf.forEach((s,i)=>audio.writeInt16LE(Math.round(29600*Math.tanh(s)),i*2));return audio
}
async function run(){
let path=__dirname+'/',base='Assets/UI/Pets/'
let paths=['output/pet-workshop-path-play/football-city.jpg',base+'frost-egg-v1/SnowPup.png',base+'individual-v3/ScarletMushroom.png',base+'forest-egg-v1/BloomFox.png',base+'immersive-v2/GoldenScarletMushroom.png']
for(let i=0;i<paths.length;i++){let im=await loadImage(paths[i]);imgs[i]=im;if(i>0&&im.width>530){let z=createCanvas(500,Math.round(500*im.height/im.width));z.getContext('2d').drawImage(im,0,0,z.width,z.height);imgs[i]=z}}
bg=createCanvas(W,H);let ctx=bg.getContext('2d');ctx.filter='blur(12px)';ctx.drawImage(imgs[0],-45,-60,1370,840);ctx.filter='none';ctx.fillStyle='#061334bc';ctx.fillRect(0,0,W,H)
let id=+process.argv[2]
if(!id){let sheet=createCanvas(1536,864);let sc=sheet.getContext('2d');for(let j=1;j<=3;j++)for(let k=0;k<3;k++){
frame(j,[1.34,4.84,5.95][k]);sc.drawImage(canvas,512*k,288*(j-1),512,288)}fs.writeFileSync(path+'proof.jpg',sheet.toBuffer('image/jpeg',92));return}
const snd=path+id+'.pcm'
fs.writeFileSync(snd,sound(id))
const p=spawn(ff,['-loglevel','error','-y','-f','rawvideo','-pix_fmt','rgba','-s','1280x720','-framerate',String(FPS),'-i','pipe:0','-f','s16le','-ar','48000','-ac','1','-i',snd,'-c:v','libx264','-preset','veryfast','-threads','3','-crf','16','-pix_fmt','yuv420p','-c:a','aac','-b:a','160k','-movflags','+faststart',path+name[id]+'.mp4'],{stdio:['pipe','ignore','inherit'],windowsHide:true})
for(let i=0;i<sec*FPS;i++){
frame(id,i/FPS);
if(!p.stdin.write(Buffer.from(c.getImageData(0,0,W,H).data.buffer))) await once(p.stdin,'drain')
}
p.stdin.end();let [code]=await once(p,'close');if(code)throw Error('ffmpeg '+code);fs.unlinkSync(snd);console.log('Done',id)
}
run().catch(e=>{console.error(e);process.exit(1)})
