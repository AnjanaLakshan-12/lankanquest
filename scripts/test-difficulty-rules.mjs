import assert from 'node:assert/strict';
const project = 'demo-lankaquest';
const root = `http://${process.env.FIRESTORE_EMULATOR_HOST}/v1/projects/${project}/databases/(default)/documents`;
const token = uid => {
  const b64 = value => Buffer.from(JSON.stringify(value)).toString('base64url');
  return `${b64({alg:'none',typ:'JWT'})}.${b64({iss:`https://securetoken.google.com/${project}`,aud:project,sub:uid,user_id:uid,iat:Math.floor(Date.now()/1000),exp:Math.floor(Date.now()/1000)+3600,email:`${uid}@example.com`,firebase:{sign_in_provider:'password'}})}.`;
};
const fields = data => Object.fromEntries(Object.entries(data).map(([k,v])=>[k,value(v)]));
const value = v => typeof v === 'string' ? {stringValue:v} : typeof v === 'boolean' ? {booleanValue:v} : Number.isInteger(v) ? {integerValue:String(v)} : Array.isArray(v) ? {arrayValue:{values:v.map(value)}} : {mapValue:{fields:fields(v)}};
let count = 0;
async function check(label, path, uid, data, expected = 200) {
  const response = await fetch(`${root}/${path}`, {method:'PATCH',headers:{'Content-Type':'application/json',Authorization:`Bearer ${token(uid)}`},body:JSON.stringify({fields:fields(data)})});
  assert.equal(response.status, expected, `${label}: ${await response.text()}`);
  count++;
}
const learning = {startingLevel:'beginner',onboardingComplete:false,choiceMade:true,games:{},assessment:[],recentResults:{}};
const user = {name:'Learner',email:'learner@example.com',xp:0,level:1,levelTitle:'Explorer',streak:1,avatarId:'avatar_scout',explorerCode:'LQ-NEW',friendIds:[],createdAt:new Date().toISOString(),learning};
await check('new signup with level', 'users/learner','learner', user);
await check('resume partial assessment', 'users/learner','learner', {...user,learning:{...learning,assessment:[2,1]}});
await check('invalid starting level', 'users/learner','learner', {...user,learning:{...learning,startingLevel:'expert'}},403);
await check('invalid per-game level', 'users/learner','learner', {...user,learning:{...learning,games:{map:'expert'}}},403);
await check('too many activities', 'users/learner','learner', {...user,learning:{...learning,assessment:[2,2,2,2,2,2,2]}},403);
await check('invalid activity score', 'users/learner','learner', {...user,learning:{...learning,assessment:[9]}},403);
await check('invalid recent results', 'users/learner','learner', {...user,learning:{...learning,recentResults:{photo:['yes']}}},403);
await check('other player cannot change level', 'users/learner','someone-else', {...user,learning:{...learning,startingLevel:'advanced'}},403);
await check('finish and set per-game level', 'users/learner','learner', {...user,learning:{...learning,onboardingComplete:true,games:{photo:'advanced'},recentResults:{photo:[true,false]}}});
await check('explicit starter completion', 'users/learner','learner', {...user,learning:{...learning,onboardingComplete:true,onboardingVersion:1}});
await check('incomplete starter cannot claim completion version', 'users/learner','learner', {...user,learning:{...learning,onboardingVersion:1}},403);
await check('unsupported completion version', 'users/learner','learner', {...user,learning:{...learning,onboardingComplete:true,onboardingVersion:2}},403);
await check('room difficulty', 'matches/difficulty-test','learner', {hostId:'learner',difficulty:'beginner',currentRound:1});
await check('room difficulty cannot change during match', 'matches/difficulty-test','learner', {hostId:'learner',difficulty:'advanced',currentRound:1},403);
await check('round advance preserves difficulty', 'matches/difficulty-test','learner', {hostId:'learner',difficulty:'beginner',currentRound:2});
console.log(`${count} difficulty rule checks passed.`);
await import('./test-kingdom-quiz-rules.mjs');
