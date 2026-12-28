// Run from repository root: node balance.cjs <seed> <team 0..3>
const fs=require('fs'),code=fs.readFileSync('index.html','utf8').split('<script>')[1].split('</script>')[0].replace(/init\(\).then[\s\S]*$/,'')
let els={},el=()=>({previousElementSibling:{},children:[],style:{},showModal(){},close(){},getContext:()=>({scale(){}})})
const document={getElementById:id=>els[id]??=el(),querySelector:()=>el(),addEventListener(){}}
function simulation(){return `const setTimeout=fn=>fn()
home=()=>mode='menu';popup=decorate=promotion=ui=calendar=logHit=()=>{}
let seed6=Number(process.argv[2])||1
Math.random=()=>((seed6=Math.imul(seed6,1664525)+1013904223>>>0)/4294967296)
let originalSpin=sectorRoll,rolls
rollWave=()=>{originalSpin();$('spinMods').onclick();$('spinMods').onclick();rolls.push([w,good,bad,pairTitle()])}
let retry=false

function team6(){return party.map(i=>jobs[i]+' '+(save.stars[i]+1)).join(', ')}
function merge6(){
for(let a of board)if(a){let b=board.findIndex(x=>same(x,a));if(b>=0){
drag={i:board.indexOf(a),u:a,id:1,el:{remove(){}}}
c.getBoundingClientRect=()=>({left:0,top:0,width:500,height:630})
let [clientX,clientY]=pos(b,false);c.onpointerup({pointerId:1,clientX,clientY});return}}}

let configs=[[0,1,2,3,4],[5,6,12,50,51],[58,59,60,55,56],[11,14,28,41,38]]
let scenario=Number(process.argv[3])||0
party.splice(0,5,...configs[scenario]);save.open=[...party];save.team=party;save.nick='Sim';home()
let wins=Array(20).fill(0),losses=[],target=1
save.limit=1
while(target<=20&&losses.length<45){
floor=target;prepare()
let f=target>1&&(plan().cost&&(retry||wins[target-2]<2))?target-1:target
floor=f
for(let id of party)save.talents[id]=[5,10,15,20].map(v=>save.stars[id]+1>=v?1+(scenario%2):0)
rolls=[]
battle()
for(let z=0;z<85000&&mode==='play';z++){
if(z%20===0){
if(!cd&&en.some(e=>e.k!==4&&e.d>280))$('ice').onclick()
let free=board.indexOf(null)
if(free<0)merge6()
if(cost>=100)for(let i of [0,1,2,3,4].sort((a,b)=>levels[a]-levels[b]))if(levels[i]<Math.min(5,armor()+1)&&money>=prices[levels[i]]){upgrade(i);break}
if(free>=0&&money>=cost&&(cost<100||levels.every(l=>l>=armor())))$('go').onclick()
}
step(.03);fx.length=0
}
if(!['won','lost'].includes(mode))throw Error(mode)


if(mode==='won'){
wins[f-1]++
while(save.box.length)openReward(chest(save.box.shift()))
if(save.tokens){save.tokens--;prize(Math.floor(Math.random()*8))}
while(save.box.length)openReward(chest(save.box.shift()))
if(f===target){target++;retry=false}
}else{losses.push(f);retry=true}
home()
}
console.log(JSON.stringify({scenario,wins,losses}))
`}
new Function('document','window','Image','c','localStorage','fs',code+'\n'+simulation())(document,document,class{},el(),{},fs)
