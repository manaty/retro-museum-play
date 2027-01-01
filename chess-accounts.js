/** Chess profiles and sessions, under `chess/` in the private room bucket. */
const KEY=/^chess\/(sessions|profiles)\/[A-Za-z0-9_-]{43}$/;
export function bucketStore(bucket){
 const file=key=>{if(!KEY.test(key))throw Error('Invalid chess key');return bucket.file(key+'.json');};
 return {
  async get(key){try{const [bytes]=await file(key).download();return JSON.parse(bytes.toString('utf8'));}catch(error){if(error.code===404)return null;throw error;}},
  async put(key,value){await file(key).save(JSON.stringify(value),{resumable:false,contentType:'application/json'});},
  async delete(key){await file(key).delete({ignoreNotFound:true});}
 };
}
