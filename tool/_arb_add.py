import json,sys,re
# usage: _arb_add.py <json file with {key: [tr, en, description, placeholders?]}>
spec=json.load(open(sys.argv[1],encoding='utf-8'))
for lang,i in (('tr',0),('en',1)):
    p=f'lib/l10n/app_{lang}.arb'
    s=open(p,encoding='utf-8',newline='').read()
    nl='\r\n' if '\r\n' in s else '\n'
    body=s[:s.rindex('}')].rstrip()
    out=[]
    for k,v in spec.items():
        meta={"description":v[2]}
        if len(v)>3:
            meta["placeholders"]={n:{"type":"String"} for n in v[3]}
        out.append(f'  {json.dumps(k)}: {json.dumps(v[i],ensure_ascii=False)},\n  {json.dumps("@"+k)}: '+json.dumps(meta,ensure_ascii=False,indent=2).replace('\n','\n  '))
    new=body+',\n'+',\n'.join(out)+'\n}\n'
    open(p,'w',encoding='utf-8',newline='').write(new.replace('\n',nl) if nl!='\n' else new)
