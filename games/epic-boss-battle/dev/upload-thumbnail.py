"""Upload an experience homepage thumbnail using a scoped Open Cloud key.

Credentials are read from a local file and are never logged or written to evidence.
"""
import argparse,json,urllib.request,urllib.error,uuid
from pathlib import Path
p=argparse.ArgumentParser();p.add_argument('--key-file',required=True);p.add_argument('--image');p.add_argument('--operation');p.add_argument('--list',action='store_true');p.add_argument('--output',required=True);a=p.parse_args()
base='https://apis.roblox.com/thumbnail-personalization-api/v1/universes/10769834171'
key=Path(a.key_file).read_text().strip()
def request(path,body=None,content=None):
 headers={'x-api-key':key}
 if content:headers['Content-Type']=content
 try:
  with urllib.request.urlopen(urllib.request.Request(base+path,data=body,headers=headers),timeout=25) as response:return json.load(response)
 except urllib.error.HTTPError as e:raise SystemExit(f'Roblox HTTP {e.code}: '+e.read().decode()[:700])
if a.image:
 image=Path(a.image);boundary='EpicThumbnail'+uuid.uuid4().hex
 body=(f'--{boundary}\r\nContent-Disposition: form-data; name="files"; filename="{image.name}"\r\nContent-Type: image/png\r\n\r\n').encode()+image.read_bytes()+f'\r\n--{boundary}--\r\n'.encode()
 result=request('/thumbnails/uploads',body,'multipart/form-data; boundary='+boundary)
elif a.operation:result=request('/thumbnails/uploads/status?operationIds='+a.operation)
else:result=request('/thumbnails')
Path(a.output).write_text(json.dumps(result,indent=2)+'\n');print(json.dumps(result))
