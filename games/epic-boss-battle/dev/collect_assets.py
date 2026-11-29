import json, sys
from pathlib import Path
from rpc import call,studio
path=Path(sys.argv[1] if len(sys.argv)>1 else 'games/epic-boss-battle/docs/model-generation-jobs.json')
records=json.loads(path.read_text());sid=studio()
for record in records:
 if record.get('result',{}).get('status')=='Completed': continue
 try:
  result=call('wait_job_finished',{'studio_id':sid,'jobId':record['job']['jobId'],'timeout':1})
 except RuntimeError as exc:
  if 'Timeout' in str(exc):
   print(record['id'],'still generating',flush=True);continue
  raise
 data=json.loads(result['content'][0]['text']);record['result']=data
 path.write_text(json.dumps(records,indent=2)+'\n')
 print(record['id'],data,flush=True)
