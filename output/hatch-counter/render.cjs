const {createCanvas,GlobalFonts,ImageData}=require('C:/Users/USER/AppData/Local/Temp/ballHatchMedia/node_modules/@napi-rs/canvas'),{spawn,execFileSync}=require('child_process'),fs=require('fs');
GlobalFonts.registerFromPath('C:/Windows/Fonts/seguibl.ttf','Heavy')
const ff=process.argv[2],src=process.argv[3],W=1280,H=800,S=W*H*4,pi=Math.PI,cl=x=>Math.min(1,Math.max(0,x)),smooth=x=>cl(x)**2*(3-2*cl(x));
const base=createCanvas(W,H),b=base.getContext('2d'),can=createCanvas(W,H),c=can.getContext('2d')
const marks=[0,.74,1.56,2.4,2.94],colors=['#f4fcff','#5bffad','#57dcff','#d585ff','#ffcd38'],names=['','','LUCKY!','VERY LUCKY!','ULTRA LUCKY!']
const sounds=new Float32Array(48000*12)
function tone(t,f,g,d,k=0){for(let i=0;i<48000*d;i++){let x=i/48000;sounds[Math.round(t*48000)+i]+=g*Math.min(1,x*260)*Math.exp(-5*x/d)*Math.sin(2*pi*(f*x+k*x*x/2))}}
for(let i=0;i<25;i++){let t=i/25;tone(5.7+2.9*(1-(1-t)**1.45),490*2**(i/15),.13,.14,550)}
marks.forEach((v,i)=>{tone(5.7+v,130+i*19,.32,.38,-170);tone(5.7+v,660*2**(i/4),.15,.42)})
for(let i=0;i<4;i++)tone(9.14+i*.065,[523,659,784,1046][i],.18,1.7)
tone(9.14,100,.42,1,-75)
fs.writeFileSync('ticks.raw',Buffer.from(sounds.buffer))
const input=spawn(ff,['-loglevel','error','-ss','8.3','-i',src,'-vf','scale=1280:800','-pix_fmt','rgba','-f','rawvideo','-'],{stdio:['ignore','pipe','inherit']})
const enc=spawn(ff,['-loglevel','error','-y','-f','rawvideo','-s','1280x800','-pix_fmt','rgba','-r','30','-i','-','-i',src,'-f','f32le','-ar','48000','-ac','1','-i','ticks.raw','-filter_complex','[1:a]asplit[a][b];[a]atrim=start=8.3:end=14,asetpts=PTS-STARTPTS,afade=t=out:st=5.59:d=0.11[x];[b]atrim=start=14.9,asetpts=PTS-STARTPTS,adelay=8900|8900[y];[x][y][2:a]amix=inputs=3:dropout_transition=100,volume=3,alimiter=limit=0.94[m]','-map','0:v','-map','[m]','-c:v','libx264','-preset','veryfast','-crf','16','-pix_fmt','yuv420p','-c:a','aac','-shortest','-movflags','+faststart','BALL-Frost-Egg.mp4'],{stdio:['pipe','ignore','inherit']})
function label(s,x,y,size,color,stroke){c.font=size+'px Heavy';c.textAlign='center';c.textBaseline='middle';c.lineJoin='round';c.lineWidth=stroke;c.strokeStyle='#100c24';c.strokeText(s,x,y+4);c.strokeText(s,x,y);c.fillStyle=color;c.fillText(s,x,y)}
function draw(t){
let u=t-5.7,j=marks.filter(m=>u>=m).length-1,v=u-marks[j],pulse=Math.exp(-9*v),z=1+.14*smooth(u/3.2)*(1-smooth((u-3.32)/.34))
c.drawImage(base,640*(1-z),400*(1-z),W*z,H*z)
if(u<0||u>3.64)return
let a=smooth(u/.15)*(1-smooth((u-3.29)/.19))
c.save();c.globalAlpha=a
let shade=c.createRadialGradient(640,400,125,640,400,720);shade.addColorStop(0,'#08062000');shade.addColorStop(1,'#06031bcf');c.fillStyle=shade;c.fillRect(0,0,W,H)
c.save();c.translate(640,400);c.globalCompositeOperation='lighter'
for(let i=0;i<115;i++){let angle=i*2.4+u*.06,r=178+((i*37+u*100+u*u*48)%535);c.save();c.rotate(angle);c.globalAlpha=a*(.22+.33*Math.sin(i*31)**2);c.fillStyle=colors[j];c.beginPath();c.moveTo(r,0);c.lineTo(r+4+u*u*(i%8),1.5);c.lineTo(r+3,2);c.fill();c.restore()}
if(v<.48){c.globalAlpha=a*(1-v/.48)*.7;c.lineWidth=4;c.strokeStyle=colors[j];c.beginPath();c.arc(0,0,145+v*920,0,pi*2);c.stroke()}
c.restore()
let pts=[[0,1],[.74,5],[1.56,20],[2.4,65],[2.94,100]],p=pts[j],q=pts[j+1]||p,n=Math.round(p[1]+(q[1]-p[1])*smooth(v/(q[0]-p[0]||1)))
c.translate(640,104);let scale=1+pulse*.21+.08*j/4;c.scale(scale,scale)
c.font='88px Heavy';let left=c.measureText('1 in ').width,right=c.measureText(''+n).width
label('1 in ',-right/2,0,88,'white',14);label(''+n,left/2,0,88,colors[j],14)
if(names[j])label(names[j],0,81,44,colors[j],9)
c.restore()
if(u>3.25){c.fillStyle='rgba(255,244,204,'+.84*Math.exp(-(((u-3.44)/.075)**2))+')';c.fillRect(0,0,W,H)}
}
;(async()=>{let buf=Buffer.alloc(S),o=0,i=0,h=0;for await(let data of input.stdout){let k=0;while(k<data.length){let l=Math.min(S-o,data.length-k);data.copy(buf,o,k,k+l);k+=l;o+=l;if(o===S){o=0;b.putImageData(new ImageData(new Uint8ClampedArray(buf.buffer),W,H),0,0);let reps=i>=171&&i<201?(i%3===0?4:3):1;for(let r=0;r<reps;r++){draw(h++/30);if(!enc.stdin.write(can.data()))await require('events').once(enc.stdin,'drain')}i++}}}enc.stdin.end();console.log(h)})()


