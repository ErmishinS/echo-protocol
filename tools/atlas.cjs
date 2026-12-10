// Build the transparent sprite atlas from the demo's procedural artwork. Only the PNGs ship in the game.
// Regenerate with node tools/atlas.cjs from the project root and Playwright installed.
const {chromium}=require('playwright');
const fs=require('fs');
(async()=>{
const browser=await chromium.launch({headless:true});
try{
const page=await browser.newPage({offline:true});
const code=fs.readFileSync(__dirname+'/paint.js','utf8');
await page.addScriptTag({content:code});
const assets=await page.evaluate(()=>{
 const outputs={};
 const bake=(key,w,h,paint)=>{
   const canvas=document.createElement('canvas');canvas.width=w*2;canvas.height=h*2;
   c=canvas.getContext('2d');c.scale(2,2);paint();
   outputs[key]=canvas.toDataURL().split(',')[1];
 };
 bake('runners',8*144,8*128,()=>{
  for(let id=0;id<2;id++)for(let i=0;i<32;i++){
   wallTime=i*.105;
   const t={x:72+i%8*144,y:112+128*(Math.floor(i/8)+id*4),dir:1,phase:i*Math.PI/8,
     on:i<24||i>=30,land:i===30?1:i===31?.55:0,v:i<8||i>=30?0:378,vy:i<27?-120:240};
   runner(t,id,1,true);
  }
 });
 bake('machine',640,492,()=>{
  platform(8,6,300,54,false);platform(344,6,230,43,true);
  pillar(8,72,410,48);
  for(let j=0;j<6;j++){
   c.save();c.translate(158+181*(j%3)-1150,247+194*Math.floor(j/3)-L.exit);
   door=j/5;open=!!j;doorFrame();drawDoor();c.restore()
  }
 });
 bake('bloom',120,120,()=>glow(60,60,60,60,'#ffffff'));
 return outputs
});
for(const [k,v] of Object.entries(assets))fs.writeFileSync('art/'+k+'.png',Buffer.from(v,'base64'));
}finally{await browser.close()}
})()
