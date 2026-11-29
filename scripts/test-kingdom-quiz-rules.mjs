import assert from 'node:assert/strict';

const project = 'demo-lankaquest';
const database = `projects/${project}/databases/(default)`;
const root = `http://${process.env.FIRESTORE_EMULATOR_HOST}/v1/${database}/documents`;
const token = uid => {
  const b64 = value => Buffer.from(JSON.stringify(value)).toString('base64url');
  return `${b64({alg:'none',typ:'JWT'})}.${b64({iss:`https://securetoken.google.com/${project}`,aud:project,sub:uid,user_id:uid,iat:Math.floor(Date.now()/1000),exp:Math.floor(Date.now()/1000)+3600,email:`${uid}@example.com`,firebase:{sign_in_provider:'password'}})}.`;
};
const value = v => typeof v === 'string' ? {stringValue:v} : Number.isInteger(v) ? {integerValue:String(v)} : {arrayValue:{values:[]}};
const fields = data => Object.fromEntries(Object.entries(data).map(([k,v])=>[k,value(v)]));
const headers = uid => ({'Content-Type':'application/json',Authorization:`Bearer ${token(uid)}`});
const uid = 'quiz-player';
const user = {name:'Quiz Tester',email:`${uid}@example.com`,xp:0,level:1,levelTitle:'Explorer',streak:1,avatarId:'avatar_scout',explorerCode:'LQ-QUIZ',friendIds:[],createdAt:new Date().toISOString()};
let response = await fetch(`${root}/users/${uid}`, {method:'PATCH',headers:headers(uid),body:JSON.stringify({fields:fields(user)})});
assert.equal(response.status, 200, await response.text());
async function complete(id, correctAnswers, xp, total, expected, actor = uid, kingdom = 'kandy') {
  const receipt = `${database}/documents/users/${uid}/quizSessions/${id}`;
  const writes = [
    {update:{name:`${database}/documents/users/${uid}`,fields:fields({xp:total})},updateMask:{fieldPaths:['xp']}},
    {update:{name:receipt,fields:fields({kingdom,correctAnswers,xp})},updateTransforms:[{fieldPath:'completedAt',setToServerValue:'REQUEST_TIME'}]},
  ];
  const result = await fetch(`${root}:commit`, {method:'POST',headers:headers(actor),body:JSON.stringify({writes})});
  assert.equal(result.status, expected, `${id}: ${await result.text()}`);
}
await complete('perfect', 5, 100, 100, 200);
await complete('perfect', 5, 100, 200, 403); // Receipts cannot be rewritten.
await complete('wrong-xp', 5, 200, 300, 403);
await complete('wrong-total', 3, 60, 500, 403);
await complete('invalid-score', 6, 120, 220, 403);
await complete('invalid-kingdom', 3, 60, 160, 403, uid, 'unknown');
await complete('cross-user', 3, 60, 160, 403, 'bob');
await complete('zero', 0, 0, 100, 200);
await complete('mixed', 3, 60, 160, 200, uid, 'all');
response = await fetch(`${root}/users/${uid}/badges/kingdom_kandy_master`, {method:'PATCH',headers:headers(uid),body:JSON.stringify({fields:fields({badgeId:'kingdom_kandy_master',unlockedAt:new Date().toISOString()})})});
assert.equal(response.status, 200, await response.text());
console.log('10 Kingdom Quiz Firestore rule checks passed.');
