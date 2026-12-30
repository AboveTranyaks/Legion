// Run from repository root: node campaign-test.cjs <seed>
const fs=require('fs'),code=fs.readFileSync('index.html','utf8').split('<script>')[1].split('</script>')[0].replace(/init\(\).then[\s\S]*$/,'')
let els={},el=()=>({classList:{add(){},remove(){}},insertAdjacentHTML(){},previousElementSibling:{},children:[],style:{},showModal(){},close(){},getContext:()=>({scale(){}})})
const document={querySelectorAll:()=>[],getElementById:id=>els[id]??=el(),querySelector:()=>el(),addEventListener(){}}
function simulation(){return `const setTimeout=fn=>fn();function setInterval(){}
pass18=contracts=()=>{};home=()=>mode='menu';popup=decorate=promotion=ui=calendar=()=>{}
let seed=Number(process.argv[2])||2026
Math.random=()=>((seed=Math.imul(seed,1664525)+1013904223>>>0)/4294967296)
muzzle=(x,y)=>[x,y];

let stats=Array.from({length:20},(_,i)=>({floor:i+1,attempts:0,wins:0,losses:0,chests:0,heroes:[],talents:[],team:[]}))
let swaps=[],target=1,attempts=0
if(process.argv.includes("--winter"))world19().pet=1;save.nick='Игрок';home()
function merge(){let a=board.findIndex((u,i)=>u&&board.findIndex((v,j)=>j!==i&&same(u,v))>=0);if(a<0)return;let b=board.findIndex((v,j)=>j!==a&&same(board[a],v));drag={i:a,u:board[a],id:1,el:{remove(){}}};c.getBoundingClientRect=()=>({left:0,top:0,width:500,height:630});let [clientX,clientY]=pos(b,false);c.onpointerup({pointerId:1,clientX,clientY})}
function talents(){
for(let id of party)for(let k=0;k<4;k++)if(save.stars[id]+1>=5*(k+1)&&!save.talents[id][k]){
let value=id===50||id===51?1:k===0&&[0,1,6,12,58,59,60].includes(id)?1:2
save.talents[id][k]=value;stats[target-1].talents.push(jobs[id]+' '+5*(k+1))
}}
function loot(row){while(save.box.length){let o=chest(save.box.shift()),r=openReward(o);row.chests++;if(r.id!==undefined&&!r.practice)row.heroes.push(jobs[r.id])}}
function upgradeTeam(){floor=target;let before=party.map(i=>save.stars[i]);prepare();talents();if(before.some((v,k)=>v!==save.stars[party[k]]))stats[target-1].team=party.map(i=>jobs[i]+' '+(save.stars[i]+1))}
function swapNew(row){let options=save.open.filter(i=>!party.includes(i)&&i!==50&&i!==51).sort((a,b)=>rar(b)-rar(a)||save.stars[b]-save.stars[a]);if(!options.length)return;let id=options[0],weak=party.filter(i=>i<50).sort((a,b)=>rar(a)-rar(b)||save.stars[a]-save.stars[b])[0];if(weak===undefined||rar(id)<=rar(weak))return;swap(id,weak);swaps.push([row.floor,jobs[weak],jobs[id]])}
while(target<=20&&attempts<100){
upgradeTeam()
if(process.argv.includes("--winter"))for(let id of party)if(save.stars[id]>=9)world19().spec[id]=id%3
let f=target>1&&plan().cost?target-1:target
if(f>save.limit)throw Error('locked '+f)
floor=f;let row=stats[f-1];row.attempts++;attempts++
battle()
for(let z=0;z<85000&&mode==='play';z++){if(z%20===0){
if(!cd&&en.some(e=>e.k!==4&&e.d>280))$('ice').onclick()
if(board.indexOf(null)<0)merge()
if(cost>=100)for(let i of [0,1,2,3,4].sort((a,b)=>levels[a]-levels[b]))if(levels[i]<Math.min(5,armor()+1)&&money>=prices[levels[i]]){upgrade(i);break}
if(board.indexOf(null)>=0&&money>=cost&&(cost<100||levels.every(l=>l>=armor())))$('go').onclick()
}step(.03);fx.length=0}
if(!['won','lost'].includes(mode))throw Error(mode)
if(mode==='won'){row.wins++;
if(process.argv.includes('--rewards')){
 for(let k=0;k<3;k++)awardField(k,true)
 const pass=season18()
 while(pass.claimed<30&&pass.points>=100*(pass.claimed+1))take18()
}
loot(row);if(save.tokens){save.tokens--;let ix=Math.floor(Math.random()*8);prize(ix);loot(row)}swapNew(row);if(f===target)target++}
else row.losses++
home()
}
console.log(JSON.stringify({seed:Number(process.argv[2])||2026,target,stats,swaps,pass:season18(),open:save.open.length,games:save.games,wins:save.wins,xp:save.xp}))
`}
new Function('document','window','Image','c','localStorage','fs',code+'\n'+simulation())(document,document,class{},el(),{},fs)
