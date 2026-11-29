import assert from 'node:assert/strict';
const project = 'demo-lankaquest';
const root = `http://${process.env.FIRESTORE_EMULATOR_HOST}/v1/projects/${project}/databases/(default)/documents`;
const token = uid => {
  const b64 = value => Buffer.from(JSON.stringify(value)).toString('base64url');
  return `${b64({alg:'none',typ:'JWT'})}.${b64({iss:`https://securetoken.google.com/${project}`,aud:project,sub:uid,user_id:uid,iat:Math.floor(Date.now()/1000),exp:Math.floor(Date.now()/1000)+3600,email:`${uid}@example.com`,firebase:{sign_in_provider:'password'}})}.`;
};
const value = v => typeof v === 'string' ? {stringValue:v} : Number.isInteger(v) ? {integerValue:String(v)} : Array.isArray(v) ? {arrayValue:{values:v.map(value)}} : {booleanValue:v};
const fields = data => Object.fromEntries(Object.entries(data).map(([k,v])=>[k,value(v)]));
async function request(path, uid, method='GET', data) {
  const headers = {'Content-Type':'application/json'};
  if (uid) headers.Authorization = `Bearer ${token(uid)}`;
  const result = await fetch(`${root}/${path}`,{method,headers,body:data ? JSON.stringify({fields:fields(data)}) : undefined});
  return {status:result.status,body:await result.json()};
}
const user = {name:'Rule Test',email:'alice@example.com',xp:0,level:1,levelTitle:'Explorer',streak:1,avatarId:'avatar_scout',explorerCode:'LQ-ALIC',friendIds:[],createdAt:new Date().toISOString()};
let checks = 0;
async function check(label, path, uid, method, data, expected) {
  const result = await request(path,uid,method,data);
  assert.equal(result.status,expected,`${label}: ${JSON.stringify(result.body)}`);
  console.log(`PASS ${label}`); checks++;
}
await check('unauthenticated create denied','users/alice',null,'PATCH',user,403);
await check('owner account create allowed','users/alice','alice','PATCH',user,200);
await check('owner read allowed','users/alice','alice','GET',null,200);
await check('unauthenticated read denied','users/alice',null,'GET',null,403);
await check('cross-user read denied','users/alice','bob','GET',null,403);
await check('cross-user write denied','users/alice','bob','PATCH',user,403);
await check('owner bounded XP save allowed','users/alice','alice','PATCH',{...user,xp:120},200);
await check('oversized update denied','users/alice','alice','PATCH',{...user,xp:120,name:'x'.repeat(101)},403);
await check('schema injection denied','users/alice','alice','PATCH',{...user,xp:120,isAdmin:true},403);
await check('immutable email change denied','users/alice','alice','PATCH',{...user,xp:120,email:'bob@example.com'},403);
await check('public profile collection denied','users',null,'GET',null,403);
await check('authenticated private profile enumeration denied','users','bob','GET',null,403);
await check('owner discovery write allowed','users/alice/discoveries/sigiriya','alice','PATCH',{locationId:'sigiriya',pointsEarned:120,unlockedAt:new Date().toISOString()},200);
await check('cross-user discovery read denied','users/alice/discoveries/sigiriya','bob','GET',null,403);
await check('orphaned progress denied','users/bob/discoveries/sigiriya','bob','PATCH',{locationId:'sigiriya',pointsEarned:120,unlockedAt:new Date().toISOString()},403);
console.log(`${checks} Firestore emulator security checks passed.`);
