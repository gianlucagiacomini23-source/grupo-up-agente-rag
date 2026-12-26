// Prueba aislada del mismo código que corre en el nodo Validar decisión.
const {nodes,connections}=require('./workflow-agente-rag.json');
const assert=require('node:assert/strict');
for(const outputs of Object.values(connections))
 for(const ports of Object.values(outputs))
  for(const edge of ports.flat())assert(nodes.some(n=>n.name===edge.node));
const validar=new Function('$json','$',nodes.find(n=>n.name==='Validar decisión').parameters.jsCode);
const pasos=[{action:{tool:'CatalogoGrupoUp'},observation:'Cleaning Up ofrece limpieza final de obra'}];
const ejecutar=(output,steps=pasos,unidades=['Cleaning Up'])=>validar({output,intermediateSteps:steps},()=>({first:()=>({json:{unidades}})}))[0].json;
const pregunta=JSON.stringify({accion:'preguntar',unidad:'Cleaning Up',campo:'fecha'});
const resumen=resumen=>JSON.stringify({accion:'resumir',unidad:'Cleaning Up',resumen});
assert.equal(ejecutar(pregunta).respuesta,'¿Para qué fecha lo necesitás?');
assert(ejecutar(resumen('Local de 180 m² en Rosario')).ok);
for(const r of [ejecutar(null),ejecutar('texto'),ejecutar(pregunta,[]),ejecutar(pregunta,pasos,[]),ejecutar(resumen('Reserva confirmada')),ejecutar('{"accion":"revisar"}'),ejecutar(pregunta.replace('fecha','clave'))])assert.equal(r.ok,false);
console.log('Conexiones verificadas. Pasaron 9 casos del validador.');
