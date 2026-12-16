from pathlib import Path
import json,yaml,sys
from referencing import Registry, Resource
from referencing.jsonschema import DRAFT202012
from jsonschema import Draft202012Validator, FormatChecker
root=Path(sys.argv[1] if len(sys.argv)>1 else '.').resolve(); r=root/'releases/release2'; p=r/'schema/extension/trade'; reg=Registry()
for f in r.glob('schema/**/*.yaml'):
 try:
  d=yaml.safe_load(f.read_text());reg=reg.with_resource('https://schema.ion.id/release2/'+f.relative_to(r).as_posix(), Resource.from_contents(d,default_specification=DRAFT202012))
 except Exception as e: print('registration error',f,e);raise
for f in r.glob('schema/**/schema.json'):
 d=json.loads(f.read_text());reg=reg.with_resource('https://schema.ion.id/release2/'+f.relative_to(r).as_posix(), Resource.from_contents(d,default_specification=DRAFT202012))
def validator(pack):
 d=json.loads((p/pack/'v1/schema.json').read_text());return Draft202012Validator(d,registry=reg,format_checker=FormatChecker())
errors=[];count=0
for f in sorted(p.glob('*/v1/examples/*.json')):
 d=json.loads(f.read_text())
 comment=d.get('_comment','')
 if not comment.startswith('Source metadata:'):
  continue
 pack=f.parents[2].name
 count+=1; es=list(validator(pack).iter_errors(d));errors += [(f.name,pack,list(e.absolute_path),e.message) for e in es]
 assert d.get('@context'),f'{f}: migrated object example has no @context'
 assert d.get('@type'),f'{f}: migrated object example has no @type'
 assert f'pack={pack}' in comment,f'{f}: _comment does not preserve pack metadata'
print('Focused extension object examples:',count,'errors:',len(errors))
assert count == 16,count
for e in errors:print(e)
# Check graph references for all defined transitions.
state=yaml.safe_load((p/'TradePerformanceStates/v1/states.yaml').read_text());trans=0
for name,m in state['stateMachines'].items():
 codes={s['code'] for s in m['states']}
 for t in m.get('transitions',[]):
  assert t['from'] in codes and set(t['to'])<=codes,(name,t)
  trans+=len(t['to'])
print('State transitions with valid endpoints:',trans)
# Targeted invalid cases must be rejected by JSON Schema.
negative=[('TradeOffer',{'commercialModel':'HYBRID'}),('TradePerformance',{'commitmentAllocations':[{'commitmentId':'L','resourceId':'R','quantity':0}]}),('TradeContract',{'partialFulfilmentAccepted':'yes'}),('TradeResource',{'locationAvailability':[{'locationId':'L','status':'UNKNOWN'}]})]
for pack,d in negative:
 assert not validator(pack).is_valid(d),(pack,d)
print('Focused negative schema checks:',len(negative),'passed')
if errors:sys.exit(1)
