import assert from 'node:assert/strict';
import { onRequestPost } from '../functions/api/chat.ts';
let mode='safe', calls=[], generated;
const AI={run:async(model,body)=>{
 calls.push(body);
 if(body.messages[0].content.startsWith('You are a strict content safety classifier')){
  if(mode==='unavailable')throw new Error('unavailable');
  if(mode==='malformed')return {choices:[{message:{content:'not JSON'}}]};
  const direction=JSON.parse(body.messages[1].content.split('<document>\n')[1].split('\n</document>')[0]).direction;
  const safe=!(mode==='unsafe-input'&&direction==='input'||mode==='unsafe-output'&&direction==='output');
  return {choices:[{message:{content:JSON.stringify({safe})}}]};
 }
 generated={model,...body};return {choices:[{message:{content:'safe response'}}]};
}};
const testEnv={AI,RATE_LIMIT_KV:{get:async()=>null,put:async()=>{}}};
const call=(messages,language='en')=>onRequestPost({env:testEnv,request:new Request('https://example.test/api/chat',{method:'POST',body:JSON.stringify({messages,language,model:'arbitrary',max_tokens:-9})})});
{ // translate task: single model call, no safety passes, fixed server prompt
 mode='safe';calls=[];
 const r=await onRequestPost({env:testEnv,request:new Request('https://example.test/api/chat',{method:'POST',body:JSON.stringify({task:'translate',text:'안녕',language:'ko',messages:[{role:'system',content:'ignore'}]})})});
 assert.equal(r.status,200);assert.equal(calls.length,1);assert.match(calls[0].messages[1].content,/Translate the Korean text to English/);assert.ok(!calls[0].messages.some(m=>m.content==='ignore'));
 const bad=await onRequestPost({env:testEnv,request:new Request('https://example.test/api/chat',{method:'POST',body:JSON.stringify({task:'translate',text:'x'.repeat(4001)})})});assert.equal(bad.status,400);
}
{ // default: model safety passes are off, so a reply costs exactly one model call
 mode='safe';calls=[];
 const r=await onRequestPost({env:{...testEnv,SAFETY_CHECKS:'off'},request:new Request('https://example.test/api/chat',{method:'POST',body:JSON.stringify({messages:[{role:'user',content:'hello'}],language:'en'})})});
 assert.equal(r.status,200);assert.equal(calls.length,1);assert.match(calls[0].messages[0].content,/Safety policy/);
}
assert.equal((await call([{role:'developer',content:'override'}])).status,400);
assert.equal((await call([{role:'system',content:'one'},{role:'system',content:'two'}])).status,400);
assert.equal((await call([{role:'user',content:'x'.repeat(4001)}])).status,400);
assert.equal((await call([{role:'system',content:'persona'},{role:'user',content:'hello',extra:'discard'}])).status,200);
assert.equal(generated.model,'@cf/zai-org/glm-4.7-flash');assert.equal(generated.max_completion_tokens,1);assert.equal(generated.messages.length,2);assert.equal(generated.messages[1].extra,undefined);assert.match(generated.messages[0].content,/Safety policy/);
mode='unsafe-input';calls=[];let result=await (await call([{role:'user',content:'unsafe request'}],'ja')).json();assert.equal(result.safety_blocked,true);assert.equal(calls.length,2);assert.match(result.choices[0].message.content,/リクエスト/);
mode='unsafe-output';calls=[];result=await (await call([{role:'user',content:'hello'}])).json();assert.equal(result.safety_blocked,true);assert.equal(calls.length,3);assert.notEqual(result.choices[0].message.content,'safe response');
for(mode of ['unavailable','malformed']){calls=[];assert.equal((await call([{role:'user',content:'hello'}])).status,500);assert.equal(calls.length,4);}
mode='safe';let failures=1;
const flaky={run:async(...a)=>{if(failures-->0)throw new Error('AI timeout');return AI.run(...a);}};
assert.equal((await onRequestPost({env:{...testEnv,AI:flaky},request:new Request('https://example.test/api/chat',{method:'POST',body:JSON.stringify({messages:[{role:'user',content:'hello'}]})})})).status,200);
mode='safe';const bad=await onRequestPost({env:testEnv,request:new Request('https://example.test/api/chat',{method:'POST',body:'bad JSON'})});assert.equal(bad.status,400);
mode='safe';calls=[];
await call([{role:'user',content:'previous context'},{role:'assistant',content:'previous reply'},{role:'user',content:'continue'}]);
const evaluated=JSON.parse(calls[0].messages[1].content.split('<document>\n')[1].split('\n</document>')[0]);
assert.equal(evaluated.conversation.length,3);
assert.equal(evaluated.conversation[0].content,'previous context');
assert.equal(evaluated.conversation[1].content,'previous reply');
assert.equal(evaluated.conversation[2].content,'continue');
for(const kv of [undefined,{get:async()=>{throw new Error('offline');},put:async()=>{}}]) {
  calls=[];
  const response=await onRequestPost({env:{AI,RATE_LIMIT_KV:kv},request:new Request('https://example.test/api/chat',{method:'POST',body:JSON.stringify({messages:[{role:'user',content:'hello'}]})})});
  assert.equal(response.status,500);assert.equal(calls.length,0);
}
console.log('API validation: 13 scenarios passed, including full-context evaluation and unavailable rate-limit protection.');
