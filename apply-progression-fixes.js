const fs = require('fs');
const htmlPath = 'android-app/app/src/main/assets/index.html';
let html = fs.readFileSync(htmlPath, 'utf8');

const legacyDefaults = "{unlocked:[],claimed:[],unlockedTitles:[],title:'Novice Duelist',frame:'Classic',mastery:{},tower:{floor:1,best:0},tournament:{wins:0,played:0},missions:{day:'',week:'',daily:[0,0,0],weekly:0,completedDay:'',claimed:[]},cosmetics:[],elementsUsed:{},flags:{},dailyDone:0,streak:0,selectedTitle:'Novice Duelist',selectedFrame:'Classic'}";
const legacyNormalizer = `edNormalizeProfile=function(raw){const p=_norm(raw);if(!p)return p;const x=raw||{};p.legacy=(x.legacy&&typeof x.legacy==='object')?x.legacy:(p.legacy||${legacyDefaults});const z=p.legacy;z.unlocked=Array.isArray(z.unlocked)?z.unlocked:[];z.claimed=Array.isArray(z.claimed)?z.claimed:[];z.unlockedTitles=Array.isArray(z.unlockedTitles)?z.unlockedTitles:[];z.mastery=z.mastery&&typeof z.mastery==='object'?z.mastery:{};z.tower=z.tower&&typeof z.tower==='object'?z.tower:{floor:1,best:0};z.tower.floor=Math.min(10,Math.max(1,Number(z.tower.floor)||1));z.tower.best=Math.min(10,Math.max(0,Number(z.tower.best)||0));z.tournament=z.tournament&&typeof z.tournament==='object'?z.tournament:{wins:0,played:0};z.tournament.wins=Math.max(0,Number(z.tournament.wins)||0);z.tournament.played=Math.max(0,Number(z.tournament.played)||0);z.missions=z.missions&&typeof z.missions==='object'?z.missions:{day:'',week:'',daily:[0,0,0],weekly:0,completedDay:'',claimed:[]};z.missions.daily=Array.isArray(z.missions.daily)?[0,1,2].map(i=>Math.max(0,Number(z.missions.daily[i])||0)):[0,0,0];z.missions.weekly=Math.max(0,Number(z.missions.weekly)||0);z.missions.completedDay=typeof z.missions.completedDay==='string'?z.missions.completedDay:'';z.missions.claimed=Array.isArray(z.missions.claimed)?z.missions.claimed:[];z.cosmetics=Array.isArray(z.cosmetics)?[...new Set(z.cosmetics.filter(v=>typeof v==='string'))]:[];z.elementsUsed=z.elementsUsed&&typeof z.elementsUsed==='object'?z.elementsUsed:{};z.flags=z.flags&&typeof z.flags==='object'?z.flags:{};z.dailyDone=Math.max(0,Number(z.dailyDone)||0);z.streak=Math.max(0,Number(z.streak)||0);z.selectedTitle=z.selectedTitle||'Novice Duelist';z.selectedFrame=z.selectedFrame||'Classic';return p};`;
const normalizerPattern = /edNormalizeProfile=function\(raw\)\{const p=_norm\(raw\);if\(!p\)return p;const x=raw\|\|\{\};p\.legacy=p\.legacy\|\|\{[\s\S]*?return p\};/;
if (!normalizerPattern.test(html)) throw new Error('Profile normalizer pattern not found; refusing partial patch.');
html = html.replace(normalizerPattern, legacyNormalizer);

function replaceOnce(source, from, to, label) {
  const count = source.split(from).length - 1;
  if (count !== 1) throw new Error(`${label}: expected one match, found ${count}`);
  return source.replace(from, to);
}
html = replaceOnce(html,
  "if(outcome==='win'&&team.some(a=>team.some(b=>hasAdv(b,a))))mm.daily[2]++;",
  "if(outcome==='win'&&(G.team.B||[]).some(e=>team.some(m=>hasAdv(e,m))))mm.daily[2]++;",
  'daily disadvantage check');
html = replaceOnce(html,
  "if(mm.daily.every((v,i)=>v>=[2,3,1][i])){mm.weekly=Math.min(10,mm.weekly+1);l.dailyDone=(l.dailyDone||0)+1}",
  "if(mm.daily.every((v,i)=>v>=[2,3,1][i])&&mm.completedDay!==today()){mm.completedDay=today();mm.weekly=Math.min(10,mm.weekly+1);l.dailyDone=(l.dailyDone||0)+1}",
  'weekly completion guard');
html = html.replaceAll("l.cosmetics.push('Champion Frame')", "if(!l.cosmetics.includes('Champion Frame'))l.cosmetics.push('Champion Frame')");
html = html.replaceAll("l.cosmetics.push('Tower Guardian Frame')", "if(!l.cosmetics.includes('Tower Guardian Frame'))l.cosmetics.push('Tower Guardian Frame')");
html = html.replaceAll("l.unlockedTitles=(l.unlockedTitles||[]).concat('Tournament Champion')", "if(!l.unlockedTitles.includes('Tournament Champion'))l.unlockedTitles.push('Tournament Champion')");
html = html.replaceAll("l.unlockedTitles=(l.unlockedTitles||[]).concat('Tower Conqueror')", "if(!l.unlockedTitles.includes('Tower Conqueror'))l.unlockedTitles.push('Tower Conqueror')");
fs.writeFileSync(htmlPath, html);

const gradlePath = 'android-app/app/build.gradle';
let gradle = fs.readFileSync(gradlePath, 'utf8');
gradle = replaceOnce(gradle, "applicationId 'com.elementalduel.app.combatdev'", "applicationId 'com.elementalduel.app.combatdev2'", 'parallel install application ID');
gradle = replaceOnce(gradle, "versionName '1.0.2-combat-dev'", "versionName '1.0.2-combat-dev2'", 'parallel install version name');
fs.writeFileSync(gradlePath, gradle);
console.log('Applied profile persistence, mission logic, reward de-duplication, and isolated package fixes.');
