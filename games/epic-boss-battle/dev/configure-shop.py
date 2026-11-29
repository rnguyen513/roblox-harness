"""Register Epic's fixed-price products via Open Cloud; key stays outside project.
Rerunning discovers products by exact name before creating anything. No POST retries:
after ambiguous network failure, rerun to rediscover the server's result.
"""
import argparse, json, time
from pathlib import Path
import requests
ROOT=Path(__file__).resolve().parents[1]
UNIVERSE=10769834171
PRICES=[5,10,25,50,100,250,500,1000,2500,5000,10000,25000,50000,100000,250000,500000,1000000,2500000,5000000,10000000,25000000,50000000,100000000,250000000,500000000,1000000000]
p=argparse.ArgumentParser();p.add_argument('--key-file',type=Path,required=True);p.add_argument('--apply',action='store_true');args=p.parse_args()
key=args.key_file.read_text().strip();session=requests.Session();session.headers['x-api-key']=key

def api(method,route,fields=None,params=None):
    response=session.request(method,'https://apis.roblox.com/'+route,params=params,files={k:(None,str(v).lower() if isinstance(v,bool) else str(v)) for k,v in fields.items()} if fields else None,timeout=(10,30))
    if not response.ok: raise SystemExit(f'{method} {route}: HTTP {response.status_code}: {response.text[:800].replace(key,"[REDACTED]")}')
    return response.json() if response.content else None

def listing(route,field):
    found=[];token=None
    while True:
        data=api('GET',route+'/creator',params={'pageSize':50,**({'pageToken':token} if token else {})});found+=data[field];token=data.get('nextPageToken')
        if not token:return found

def ensure(route,items,fields,id_key):
    matches=[x for x in items if x['name']==fields['name']]
    if len(matches)>1:raise SystemExit('Duplicate names require review: '+fields['name'])
    if not matches:
        if not args.apply:raise SystemExit('Missing '+fields['name']+'; use --apply to register the catalog')
        result=api('POST',route,fields);time.sleep(.4)
    else:result=matches[0]
    if result.get('isForSale')!=True or result.get('priceInformation',{}).get('defaultPriceInRobux')!=fields['price']:
        raise SystemExit('Existing configuration differs; inspect '+fields['name'])
    print(fields['name'],result[id_key],flush=True)
    return result

products_route=f'developer-products/v2/universes/{UNIVERSE}/developer-products'
passes_route=f'game-passes/v1/universes/{UNIVERSE}/game-passes'
products=listing(products_route,'developerProducts');passes=listing(passes_route,'gamePasses')
registered=[]
for price in PRICES:
    result=ensure(products_route,products,{'name':f'{price*100:,} Credits','description':f'Adds {price*100:,} credits in Epic Boss Battle. Spend on unlocked machines and upgrades. Credits reset when you prestige.','price':price,'isForSale':True,'isRegionalPricingEnabled':False},'productId')
    registered.append({'key':f'credits_{price}','id':result['productId'],'robux':price,'credits':price*100,'featured':price in [5,25,100,250,500,1000]})
pass_result=ensure(passes_route,passes,{'name':'Permanent 2x Damage','description':'Permanently doubles damage from your weapons, soldiers, and support abilities. Survives prestige and stacks with prestige bonuses. One-time purchase.','price':199,'isForSale':True,'isRegionalPricingEnabled':False},'gamePassId')
manifest={'universeId':UNIVERSE,'damagePassId':pass_result['gamePassId'],'damagePassPrice':199,'products':registered}
(ROOT/'monetization.json').write_text(json.dumps(manifest,indent=2)+'\n')
lines=['-- Registered fixed-credit products. Regenerate with dev/configure-shop.py.',f'local Catalog={{UniverseId={UNIVERSE},CreditsPerRobux=100,DamagePassId={pass_result["gamePassId"]},DamagePassPrice=199,Products={{']
for x in registered:lines.append(' {key="%s",id=%s,robux=%s,credits=%s,featured=%s},'%(x['key'],x['id'],x['robux'],x['credits'],str(x['featured']).lower()))
lines+=['}}','return Catalog',''];(ROOT/'src/shared/ShopCatalog.luau').write_text('\n'.join(lines))
print('Catalog verified and written; no credentials stored in project.')
