import test from 'node:test';import assert from 'node:assert/strict';import {bucketStore} from '../chess-accounts.js';
test('chess accounts stay under their own prefix of the room bucket',async()=>{
 const files=new Map(),bucket={file:name=>({download:async()=>{if(!files.has(name))throw Object.assign(Error('missing'),{code:404});return [Buffer.from(files.get(name))];},save:async text=>{files.set(name,text);},delete:async()=>{files.delete(name);}})};
 const store=bucketStore(bucket),key='chess/profiles/'+'a'.repeat(43);
 assert.equal(await store.get(key),null);await store.put(key,{elo:800});assert.deepEqual(await store.get(key),{elo:800});assert.deepEqual([...files.keys()],[key+'.json']);await store.delete(key);assert.equal(files.size,0);
 for(const bad of ['rooms/abcdefghijkl','chess/profiles/../../rooms/x','chess/profiles/a'])await assert.rejects(async()=>store.get(bad),/Invalid chess key/);
});
