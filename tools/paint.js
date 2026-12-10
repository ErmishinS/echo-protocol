let c,wallTime=0,open=false,door=0;const L={exit:334},reduce=false;
const aqua='#62faff',amber='#ffd17b',ice='#eafdff',mono='Menlo,Consolas,monospace';
function rect(x,y,w,h,f){c.fillStyle=f;c.fillRect(x,y,w,h)}
function circle(x,y,r,f){c.fillStyle=f;c.beginPath();c.arc(x,y,r,0,Math.PI*2);c.fill()}
function line(points,color,w=1,r='round'){
 c.strokeStyle=color;c.lineWidth=w;c.lineCap=r;c.lineJoin='round';c.beginPath();c.moveTo(points[0],points[1]);for(let i=2;i<points.length;i+=2)c.lineTo(points[i],points[i+1]);c.stroke()
}
function polygon(points,f,s,width=1){
 c.beginPath();c.moveTo(points[0],points[1]);for(let i=2;i<points.length;i+=2)c.lineTo(points[i],points[i+1]);c.closePath();c.fillStyle=f;c.fill();
 if(s){c.lineWidth=width;c.strokeStyle=s;c.stroke()}
}
function bevel(x,y,w,h,r,f,edge,sw=1){
 polygon([x+r,y,x+w-r,y,x+w,y+r,x+w,y+h-r,x+w-r,y+h,x+r,y+h,x,y+h-r,x,y+r],f,edge,sw)
}
function grad(x,y,w,h,...stops){
 const g=c.createLinearGradient(x,y,x+w,y+h);
 stops.forEach((col,i)=>g.addColorStop(i/(stops.length-1),col));return g
}
function glow(x,y,w,h,color){
 c.save();c.translate(x,y);c.scale(w,h);let g=c.createRadialGradient(0,0,0,0,0,1);
 g.addColorStop(0,color);g.addColorStop(1,'transparent');rect(-1,-1,2,2,g);c.restore()
}
function text(s,x,y,sz,color,align='center',font=mono,bold=650){
 c.fillStyle=color;c.font=bold+' '+sz+'px '+font;c.textAlign=align;c.textBaseline='middle';c.fillText(s,x,y);
}
function stripe(x,y,n,size=12){
 rect(x,y,n*size*1.65+size*.45,size,'#141d28');
 for(let j=0;j<n;j++){
  const a=x+j*size*1.65;
  polygon([a,y+size,a+size*.8,y,a+size*1.7,y,a+size*.9,y+size],grad(0,y,0,size,'#ffcf52','#c6801b'))
 }
}
function pillar(x,y,h,w=48){
 rect(x-6,y,w+12,h,'#06121c');rect(x,y,w,h,grad(x,0,w,0,'#364857','#0a121c','#627281','#172532','#070f17','#294154','#0a1723'));
 for(let j=y+26;j<y+h-12;j+=77){
  bevel(x-4,j,w+8,14,3,'#182738','#45596a');rect(x,j+1,w,3,'#60778a');rect(x+5,j+8,w-8,3,'#0c1621')
 }
}
function support(x,y,dx,dy){
 line([x,y,x+dx,y+dy],'#060d17',35,'butt');line([x,y,x+dx,y+dy],'#2d3d4b',27,'butt');line([x,y+2,x+dx,y+dy+2],'#101d2a',23,'butt');
}
function platform(x,y,w,h=54,moving=false){
 c.save();c.translate(x,y);
 polygon([0,4,w,4,w,h-13,w-15,h,12,h,0,h-11],grad(0,0,0,h,'#5b7388','#1f3041','#0e1a24','#060c13'),'#020b15',3);
 let n=Math.round(w/103);
 for(let i=0;i<n;i++){
  let l=w*i/n,k=w/n;
  bevel(l+1,5,k-2,h-16,5,grad(0,5,0,h,'#48596e','#273545','#192736','#111c27'),'#0a131e',1.6);
  rect(l+7,10,k-14,1,'#7384978a');
  for(const xx of [l+9,l+k-9]){circle(xx,15,2.6,'#0d1520');circle(xx-1,14,1,'#a3bac8')}
  if(i%3===1||moving){
    bevel(l+15,h-26,k-30,13,3,'#060d14','#2c4052');const mx=l+k/2;
    rect(mx-13,h-22,26,3,moving?aqua:amber);glow(mx,h-19,40,14,moving?'#12eaff80':'#ffb02c73')
  }else if(i%3===2){
    for(let j=0;j<6;j++)rect(l+19+j*7,19,4,12,'#0d1924')
  }
  polygon([l,5,l+4,-2,l+k-3,-2,l+k,5],grad(0,-2,0,8,'#bfd9e8','#7a91a8','#394e62'),'#17212c');
  rect(l+5,0,k-10,1.8,'#e1f5ff');
 }
 if(moving){stripe(11,7,12,10);rect(6,-3,w-12,3,aqua)}
 else if(w<800){
  if(x>0)stripe(16,9,4,10);
  if(x+w<1279)stripe(w-89,9,4,10);
 }
 c.restore()
}
function doorFrame(){
 c.save();c.translate(1150,L.exit);
 bevel(-74,-145,148,151,16,grad(-74,0,148,0,'#445363','#1d2b3b','#101923','#364554','#657789'),'#071420',4);
 bevel(-66,-137,132,145,14,'#07131f','#8796a6',2);
 bevel(-56,-127,112,138,12,'#152334','#ba7928',3);
 for(let s of [-1,1]){
  bevel(s*70-10,-85,20,64,4,'#263447','#0d141d',2);
  rect(s*70-3,-75,6,36,'#b27a3b');
  for(let j=0;j<4;j++)circle(s*65,-119+j*35,2,'#080d13');
 }
 c.restore()
}
function drawDoor(){
 c.save();c.translate(1150,L.exit);
 if(open){
  glow(0,-60,82,80,'#ff931f91');
  bevel(-53,-124,106,121,10,grad(0,-122,0,122,'#ffb417','#ffcc42','#fffbc4'));
  for(let i=0;i<13;i++){
    let yy=(wallTime*45+i*15)%114;
    rect(42*Math.sin(i*1.34),-yy-2,2,6,'#fffedf9a');
  }
 }
 c.save();c.beginPath();c.rect(-53,-124,106,123);c.clip();
 for(let s of [-1,1]){
  c.save();c.scale(s,1);c.translate(door*56,0);
  bevel(0,-124,54,128,5,grad(0,-124,0,124,'#3e4a57','#1d2937','#0d1723','#253648'),'#050c15',3);
  line([5,-116,5,-80,15,-70,15,-50,5,-40,5,-4],'#0c1721',4);
  line([3,-119,3,-78,13,-69,13,-50,3,-41,3,-5],'#d98a32',2.2);
  for(let j=0;j<4;j++)rect(24,-35+j*5,19,3,'#09131e');
  c.restore()
 }
 c.restore();
 c.shadowBlur=open?17:9;c.shadowColor='#ffae26';
 line([-55,-2,-55,-113,-43,-126,43,-126,55,-113,55,-2],open?'#fffbd3':'#ffaf3f',open?5:3);
 rect(-25,-142,50,5,open?'#ffffcb':'#ffbe4f');
 if(open)glow(0,1,88,21,'#ffae28ba');
 c.shadowBlur=0;
 if(door<.6){
  bevel(-21,-83,42,42,6,'#111b27','#d3842a',2);
  c.strokeStyle='#ffc067';c.lineWidth=3;c.beginPath();c.arc(0,-66,7,Math.PI,2*Math.PI);c.stroke();
  bevel(-11,-66,22,15,2,'#ffbe54');circle(0,-60,2,'#6d3d16')
 }else{
  for(let i=-1;i<=1;i++)line([i*19-9,-79,i*19+5,-65,i*19-9,-51],'#784709',5);
 }
 rect(-78,-3,156,5,'#ffd66e');c.restore()
}
// Joint positions are derived from the recorded stride, so the silhouette replays with the route.
function knee(x,y,X,Y,len){
 const dx=X-x,dy=Y-y,D=Math.max(.01,Math.hypot(dx,dy)),h=Math.sqrt(Math.max(0,len*len-D*D*.25));
 return [(x+X)/2+h*dy/D,(y+Y)/2-h*dx/D]
}
function runner(a,id,alpha=1,trail=false){
 const ghost=id>0,m=Math.min(1,Math.abs(a.v)/378),air=!a.on,phase=a.phase;
 const shift=air?0:Math.sin(phase*2)*1.85*m,breath=reduce?0:Math.sin(wallTime*3)*.85;
 const H=-46+shift+m*4+a.land*8+(air?0:breath*.5),lean=air?8:2+10*m,sy=H-25+breath*(1-m),hx=lean+3,hy=sy-15;
 const edge=ghost?'#65faff':'#071622',dark=ghost?'#106a9b':'#131d2d',mid=ghost?'#138cc0':'#6d8298',white=ghost?'#54e5ff':'#f3f9ff',light=ghost?'#dbffff':'#fff';
 const cc=ghost?aqua:amber,scarf=ghost?'#0ecdfa':'#ff581c';
 c.save();c.translate(a.x,a.y);c.scale(a.dir,1);c.globalAlpha=alpha;
 if(ghost&&!trail){
  glow(0,-52,57,89,'#00d9ff70');
  for(let q=0;q<5;q++){
   let y=-17-q*15;
   let k=(wallTime*1.95+q*.43)%1;
   rect(-15-78*k,y,10+23*(1-k),1,'#54efff99')
  }
 }
 if(!air&&!trail)glow(0,1,44,7,'#000e1cf5');
 function part(x,y,X,Y,w,f,shade){
  line([x,y,X,Y],edge,w+3);
  line([x,y,X,Y],dark,w);
  let dx=X-x,dy=Y-y;
  const st=.13,ed=.81;
  line([x+dx*st,y+dy*st,x+dx*ed,y+dy*ed],shade?mid:f,w*.89);
  line([x+dx*.15-1,y+dy*.15-1,x+dx*.61-1,y+dy*.61-1],shade?f:light,1.85)
 }
 function leg(side){
  const q=phase+(side===1?0:Math.PI),far=side<0;
  let x=side*10*(1-m)+m*(Math.cos(q)*21-3),y=-5+Math.min(0,Math.sin(q))*17*m;
  if(air){x=far?-33:24;y=far?-16:-28; if(a.vy>170){y+=far?8:9;x+=far?6:0}}
  let [kx,ky]=knee(side*3,H,x,y,22.5);
  part(side*3,H,kx,ky,12,white,far);circle(kx,ky,5.6,edge);circle(kx+1,ky,3,mid);
  part(kx,ky,x,y,9.5,white,far);
  c.save();c.translate(x,y);c.rotate(air&&far?-.78:Math.min(0,Math.sin(q))*.63*m);
  polygon([-5,-3,3,-4,7,0,13,2,13,5,-5,5],dark,edge,1.6);line([-3,1,3,1,9,3],far?mid:white,3);c.restore()
 }
 function arm(far){
   let swing=(air?1:Math.cos(phase)*m)*(far?1:-1);
   let x=lean+(far?-3:0),y=sy+2;
   let angle=(air?1.21:1.05)*swing-.19,ex=x+Math.sin(angle)*16,ey=y+Math.cos(angle)*16;
   let aa=angle+1.27*(air?1:m)+.46*(air?0:1-m),fx=ex+Math.sin(aa)*15,fy=ey+Math.cos(aa)*15;
   part(x,y,ex,ey,8.2,white,far);part(ex,ey,fx,fy,7,white,far);circle(fx,fy,5.7,edge);circle(fx,fy-1,3.8,dark);
   line([fx-2,fy-3,fx+1,fy-3],white,1.6)
 }
 arm(true);leg(-1);leg(1);
 bevel(-10,H-7,20,13,5,dark,edge,1.5);
 line([-5,H-3,lean-8,sy+6],edge,9);
 polygon([-7,H-5,lean-10,sy+1,lean+2,sy-4,lean+12,sy+1,lean+11,sy+9,8,H-4],grad(lean-8,0,18,0,mid,white,mid),edge,1.8);
 line([lean+8,sy+8,lean+3,H-12,4,H-11],dark,3);
 line([-6,H-6,7,H-6],dark,5);line([3,H-6,7,H-6],cc,2);
 circle(lean+6,sy+5,2.5,scarf);
 arm(false);
 const tail=32+31*m+(air?7:0),rise=air?1:m,flutter=reduce?0:Math.sin(wallTime*10)*3;
 c.save();c.translate(lean,sy-3);
 c.fillStyle=scarf;c.beginPath();c.moveTo(7,-4);c.lineTo(-6,-4);
 c.bezierCurveTo(-23,1,-tail*.7,-8+flutter+16*(1-rise),-tail,4+flutter+17*(1-rise));
 c.lineTo(-tail+10,5+flutter+16*(1-rise));c.lineTo(-tail+2,11+flutter+17*(1-rise));
 c.bezierCurveTo(-tail*.66,flutter+6+14*(1-rise),-23,8,-6,4);c.lineTo(7,3);c.closePath();c.fill();
 line([-17,1,-3,-2,6,1],ghost?ice:'#ffac46',2);c.restore();
 circle(hx,hy,15.4,edge);
 circle(hx,hy,14,grad(0,hy-13,0,27,light,white,mid));
 polygon([hx-4,hy-4,hx+11,hy-7,hx+15,hy-3,hx+14,hy+5,hx+7,hy+11,hx+1,hy+8],ghost?'#0d6390':'#06131e',edge,1.3);
 line([hx,hy-4,hx+10,hy-5,hx+13,hy-2],ghost?light:'#55cdff',1.7);circle(hx+9,hy,1.5,aqua);
 circle(hx-8,hy+2,4.3,mid);circle(hx-8,hy+2,2.3,dark);circle(hx-8,hy+2,1,light);
 if(ghost&&!trail){
  for(let y=-100;y<0;y+=4)rect(-12,y,28,1,'#60efff39');
 }
 c.restore();
}
