"""Queue original game models in Edit mode; results are stored for deterministic follow-up."""
import json, sys
from pathlib import Path
from rpc import call,studio
sid=studio()
defs=[
 {'id':'Rifleman','triangles':6500,'size':{'x':3,'y':6,'z':3},'prompt':'Armored military sci-fi infantry rifleman, dark olive ceramic armor, helmet with narrow cyan visor, tactical backpack, detailed boots and gloves, holding a compact futuristic rifle. Serious realistic game character, standing upright, no pedestal.'},
 {'id':'SiegeTank','triangles':9500,'size':{'x':7,'y':4,'z':11},'prompt':'Detailed futuristic siege tank, low angular gunmetal hull, heavy segmented tracks, reinforced turret with a long cannon, reactive armor plates, copper vents, subtle cyan optics, worn military paint. Serious hard-surface game vehicle, no ground or pedestal.'},
 {'id':'TitanLegs','triangles':9500,'size':{'x':20,'y':26,'z':16},'prompt':'Pair of massive industrial armored robot legs and pelvis, broad mechanical feet, layered gunmetal shin armor, exposed hydraulic pistons, heavy knee joints, copper cabling and worn metal. Standing upright. No torso, arms, head, ground or pedestal.'},
 {'id':'ReaverBody','triangles':14000,'size':{'x':27,'y':30,'z':18},'prompt':'Upper body of a threatening alien siege robot, jagged black armored chest, red glowing reactor, narrow brutal helmet, enormous angular shoulder cannon pods and mechanical arms, exposed steel hydraulics. Serious military sci-fi boss, no legs or pedestal.'},
]
if len(sys.argv)>1:
 defs=json.loads(Path(sys.argv[1]).read_text())
root=Path('games/epic-boss-battle/docs')
output=root/('model-generation-'+sys.argv[2]+'.json' if len(sys.argv)>2 else 'model-generation-jobs.json')
records=[]
for definition in defs:
    result=call('generate_mesh',{'studio_id':sid,'async':True,'maxTriangles':definition['triangles'],'size':definition['size'],'textPrompt':definition['prompt']})
    data=json.loads(result['content'][0]['text'])
    record={**definition,'job':data,'studio':sid};records.append(record)
    output.write_text(json.dumps(records,indent=2)+'\n')
    print(definition['id'],data,flush=True)
