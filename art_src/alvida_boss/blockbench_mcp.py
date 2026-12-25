#!/usr/bin/env python3
"""Cliente local limitado ao servidor MCP do Blockbench; não chama redes externas."""
import json
import sys
import urllib.request
from pathlib import Path

URL = 'http://127.0.0.1:3000/bb-mcp'
opener = urllib.request.build_opener(urllib.request.ProxyHandler({}))

def request(payload, session=None):
    headers = {'Content-Type':'application/json', 'Accept':'application/json, text/event-stream'}
    if session:
        headers['Mcp-Session-Id'] = session
    req = urllib.request.Request(URL, data=json.dumps(payload).encode(), headers=headers, method='POST')
    with opener.open(req, timeout=30) as response:
        body = response.read().decode()
        session = response.headers.get('Mcp-Session-Id') or session
        if response.headers.get('Content-Type','').startswith('text/event-stream'):
            body = '\n'.join(line[5:].strip() for line in body.splitlines() if line.startswith('data:'))
        return json.loads(body) if body else {}, session

init = {'jsonrpc':'2.0','id':1,'method':'initialize','params':{'protocolVersion':'2024-11-05','capabilities':{},'clientInfo':{'name':'codex-alvida','version':'1.0'}}}
_, session = request(init)
request({'jsonrpc':'2.0','method':'notifications/initialized'}, session)
if sys.argv[1] == 'list':
    result, _ = request({'jsonrpc':'2.0','id':2,'method':'tools/list'}, session)
    print(json.dumps(result, ensure_ascii=False, indent=2))
elif sys.argv[1] in ('call', 'batch'):
    if sys.argv[1] == 'call':
        actions = [{'name':sys.argv[2], 'arguments':json.loads(Path(sys.argv[3]).read_text()) if len(sys.argv)>3 else {}}]
    else:
        actions = json.loads(Path(sys.argv[2]).read_text())
    for index, action in enumerate(actions, 2):
        name=action['name']
        result, _ = request({'jsonrpc':'2.0','id':index,'method':'tools/call','params':{'name':name,'arguments':action.get('arguments',{})}}, session)
        for item in result.get('result',{}).get('content',[]):
            if item.get('type')=='image':
                import base64
                target=Path(action.get('imagem','/tmp/blockbench_mcp_captura.png'))
                target.write_bytes(base64.b64decode(item['data']))
                item.pop('data',None)
                item['arquivo']=str(target)
        print(json.dumps({'tool':name, **result}, ensure_ascii=False))
        if 'error' in result or result.get('result',{}).get('isError'): sys.exit(1)
else:
    raise SystemExit('Use list ou call NOME [ARGS.json]')
