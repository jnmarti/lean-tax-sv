(() => {
"use strict";
const $ = id => document.getElementById(id);
const el = (tag, text, cls) => { const e=document.createElement(tag); if(text!==undefined)e.textContent=text;if(cls)e.className=cls;return e; };
const svg = (tag, attrs={}) => {const e=document.createElementNS("http://www.w3.org/2000/svg",tag);for(const [k,v] of Object.entries(attrs))e.setAttribute(k,v);return e;};
const law = d => ({230:"Código Tributario",134:"Renta",296:"IVA"}[d]||"D.L. "+d);
const fuente = f => law(f.decreto)+" · art. "+f.articulo+(f.ordinal?" · cláusula "+f.ordinal:"");
const atom = a => a.split(".").pop().replace(/([a-záéíóú])([A-Z])/g,"$1 $2");
const short = n => n.nombre.split(".").pop();
const color = n => n.clase==="teorema"?"#213f58":n.clase==="axioma"?"#9a4a40":n.principal?"#536e45":"#9aaba6";
let data, nodes, incoming, active, mode="theorems";
function source(path, label) {const a=el("a",label);a.href="https://github.com/jnmarti/lean-tax-sv/blob/"+data.sha+"/"+path;return a}
function select(id) {active=id; details(); render();}
function details(){
 const n=nodes.get(active);const panel=$("graph-detail");panel.replaceChildren();
 if(!n){panel.append(el("p","Seleccione una declaración para examinar sus conexiones."));return;}
 panel.append(el("h3",n.nombre),el("p",n.clase+" · "+n.modulo,"graph-meta"));
 panel.append(source(n.modulo.replaceAll(".","/")+".lean"+(n.linea?"#L"+n.linea:""),"Abrir código Lean ↗"));
 const parts=el("div",undefined,"graph-parts");
 for(const [label, ids] of [["Depende de",[...new Set([...n.tipo,...n.cuerpo])].filter(x=>x!==n.id)],["Utilizada por",incoming.get(n.id)||[]]]){
  const col=el("div");col.append(el("strong",label+" ("+ids.length+")"));
  const list=el("ul");for(const id of ids.sort((a,b)=>nodes.get(a).nombre.localeCompare(nodes.get(b).nombre))){const li=el("li"),b=el("button",nodes.get(id).nombre);b.type="button";b.onclick=()=>{mode="focus";select(id);render()};li.append(b);if(label==="Depende de")li.append(document.createTextNode(n.cuerpo.includes(id)?" · cuerpo/prueba":" · tipo"));list.append(li);}
  if(!ids.length)list.append(el("li","Sin conexiones internas en esta dirección."));
  col.append(list);parts.append(col);
 }
 panel.append(parts);
}
function current(){
 let ns=[...nodes.values()];
 if(mode==="theorems") ns=ns.filter(n=>n.principal&&["teorema","axioma"].includes(n.clase));
 if(mode==="focus"&&active){const n=nodes.get(active), ids=new Set([active,...n.tipo,...n.cuerpo,...(incoming.get(active)||[])]);ns=ns.filter(x=>ids.has(x.id));}
 const q=$("graph-search").value.trim().toLowerCase(),mod=$("graph-module").value;
 if(mode!=="focus")ns=ns.filter(n=>(!q||(n.nombre+" "+n.modulo).toLowerCase().includes(q))&&(!mod||n.modulo===mod));
 return ns.sort((a,b)=>a.modulo.localeCompare(b.modulo)||a.nombre.localeCompare(b.nombre)||a.id.localeCompare(b.id));
}
function render(){
 for(const b of document.querySelectorAll("[data-graph-mode]"))b.setAttribute("aria-pressed",String(b.dataset.graphMode===mode));
 const ns=current(), ids=new Set(ns.map(n=>n.id)),pos=new Map(),compact=ns.length>100;
 const frame=$("graph-frame");frame.replaceChildren();
 const edges=[];for(const n of ns)for(const d of new Set([...n.tipo,...n.cuerpo]))if(d!==n.id&&ids.has(d))edges.push([d,n.id,n.cuerpo.includes(d)]);
 $("graph-count").textContent=ns.length.toLocaleString("es-SV")+" declaraciones · "+edges.length.toLocaleString("es-SV")+" conexiones directas visibles"+(compact?" · Vista general: seleccione un punto o filtre por nombre.":"");
 if(!ns.length){frame.append(el("p","No hay declaraciones que coincidan con el filtro.","graph-meta"));$("graph-pick").replaceChildren(new Option("Sin resultados",""));return;}
 let width,height;
 if(compact){
  const cols=64, step=17; width=cols*step+32;height=Math.ceil(ns.length/cols)*step+40;
  ns.forEach((n,i)=>pos.set(n.id,{x:24+i%cols*step,y:24+Math.floor(i/cols)*step,w:0,h:0}));
 }else if(mode==="theorems"){
  // Separate connected proof families; place each prerequisite above its users.
  const adjacency=new Map(ns.map(n=>[n.id,[]])), predecessors=new Map(ns.map(n=>[n.id,[]]));
  for(const [a,b] of edges){adjacency.get(a).push(b);adjacency.get(b).push(a);predecessors.get(b).push(a);}
  const seen=new Set(),components=[];
  for(const n of ns){if(seen.has(n.id))continue;const component=[],queue=[n.id];seen.add(n.id);
   while(queue.length){const id=queue.pop();component.push(id);for(const next of adjacency.get(id))if(!seen.has(next)){seen.add(next);queue.push(next);}}components.push(component);
  }
  components.sort((a,b)=>b.length-a.length);const w=250,h=57,gap=25,step=100;let y=20;
  const layouts=[];let maxCols=3;
  for(const c of components.filter(c=>c.length>1)){
   const rank=new Map(c.map(id=>[id,0]));for(let i=0;i<c.length;i++)for(const id of c)for(const p of predecessors.get(id))rank.set(id,Math.max(rank.get(id),Math.min(c.length-1,rank.get(p)+1)));
   const rows=[];for(const id of c){const i=rank.get(id);(rows[i]??=[]).push(id);}
   layouts.push(rows);maxCols=Math.max(maxCols,...rows.filter(Boolean).map(r=>r.length));
  }
  const isolated=components.filter(c=>c.length===1).flat();for(let i=0;i<isolated.length;i+=maxCols)layouts.push([isolated.slice(i,i+maxCols)]);
  width=maxCols*(w+gap)+40;
  for(const rows of layouts){for(const row of rows){if(row)row.forEach((id,i)=>pos.set(id,{x:(width-row.length*(w+gap)+gap)/2+i*(w+gap),y,w,h}));y+=step;}y+=12;}
  height=y+8;
 }else{
  // Cap columns at four; order by source module. Every visible declaration is drawn.
  const cols=Math.min(4,Math.max(1,Math.ceil(Math.sqrt(ns.length)))),w=250,h=57;
  width=cols*(w+35)+20;height=Math.ceil(ns.length/cols)*(h+42)+25;
  ns.forEach((n,i)=>pos.set(n.id,{x:20+i%cols*(w+35),y:20+Math.floor(i/cols)*(h+42),w,h}));
 }
 const s=svg("svg",{width,height,viewBox:"0 0 "+width+" "+height,role:"group","aria-label":"Red de dependencias de Lean"});
 const defs=svg("defs"),marker=svg("marker",{id:"lex-arrow",viewBox:"0 0 10 10",refX:9,refY:5,markerWidth:6,markerHeight:6,orient:"auto-start-reverse"});
 marker.append(svg("path",{d:"M 0 0 L 10 5 L 0 10 z",fill:"#536e65"}));defs.append(marker);s.append(defs);
 for(const [a,b,inBody] of edges){const p=pos.get(a),q=pos.get(b),x=p.x+p.w/2,y=p.y+p.h/2,X=q.x+q.w/2,Y=q.y+q.h/2;
  const vertical=mode==="theorems";
  const x1=compact||vertical?x:x+(X>x?p.w/2:X<x?-p.w/2:0),y1=compact?y:y+(vertical||X===x?(Y>y?p.h/2:-p.h/2):0);
  const x2=compact||vertical?X:X+(X>x?-q.w/2:X<x?q.w/2:0),y2=compact?Y:Y+(vertical||X===x?(Y>y?-q.h/2:q.h/2):0);
  s.append(svg("path",{d:"M"+x1+" "+y1+" Q"+((x1+x2)/2+((Y-y)*.12))+" "+((y1+y2)/2-((X-x)*.08))+" "+x2+" "+y2,fill:"none",stroke:"#536e65","stroke-opacity":compact?.11:.65,"stroke-width":compact?.65:1.5,...(!compact?{"marker-end":"url(#lex-arrow)"}:{}),...(!inBody?{"stroke-dasharray":"4 3"}:{})}));
 }
 for(const n of ns){const p=pos.get(n.id),g=svg("g",{class:"graph-node",tabindex:compact?"-1":"0",role:"button","aria-label":n.nombre});const title=svg("title");title.textContent=n.nombre+" · "+n.modulo;g.append(title);
  if(compact)g.append(svg("circle",{cx:p.x,cy:p.y,r:5,fill:color(n),stroke:n.id===active?"#172c32":"none"}));
  else {g.append(svg("rect",{x:p.x,y:p.y,width:p.w,height:p.h,rx:3,fill:color(n),stroke:n.id===active?"#172c32":"#ffffff","stroke-width":n.id===active?3:1}));
   const name=short(n), t=svg("text",{x:p.x+8,y:p.y+22,fill:"#fff","font-size":name.length>32?10:12,"font-family":"monospace"});t.textContent=name.length>45?name.slice(0,43)+"…":name;g.append(t);
   const m=svg("text",{x:p.x+8,y:p.y+42,fill:"#fff","font-size":11,"font-family":"Arial"});m.textContent=n.modulo.replace("CodigoTributario.","");g.append(m);
  }
  g.addEventListener("click",()=>{select(n.id);if(compact){mode="focus";render()}});
  g.addEventListener("keydown",e=>{if(e.key==="Enter"||e.key===" "){e.preventDefault();select(n.id)}});s.append(g);
 }
 frame.append(s);
 const picker=$("graph-pick");picker.replaceChildren(new Option("Elegir una declaración…",""));for(const n of ns)picker.append(new Option(n.nombre,n.id));picker.value=ids.has(active)?active:"";
}
function legal(){
 const kind=$("legal-mode").value,box=$("legal-graph");box.replaceChildren();
 if(kind==="catalogo"){
  const q=$("legal-search").value.toLowerCase().trim(), matches=data.catalogo.filter(r=>(fuente(r.fuente)+" "+r.categoria+" "+r.supuesto+" "+r.efecto).toLowerCase().includes(q));
  $("legal-count").textContent=matches.length+" de "+data.catalogo.length+" reglas catalogadas";
  const picker=el("select");picker.setAttribute("aria-label","Regla formalizada");matches.forEach((r,i)=>picker.append(new Option(fuente(r.fuente)+" · "+r.categoria+" · "+r.efecto.slice(0,60),i)));
  const out=el("div");box.append(picker,out);
  const draw=()=>{out.replaceChildren();const r=matches[Number(picker.value)];if(!r)return;out.append(el("p",fuente(r.fuente)+" · "+r.categoria,"graph-meta"));const chain=el("div",undefined,"graph-rule"),a=el("div"),b=el("div");a.append(el("strong","Supuesto"),el("p",r.supuesto));b.append(el("strong","Consecuencia"),el("p",r.efecto));chain.append(a,el("span","→"),b);out.append(chain);};picker.onchange=draw;draw();return;
 }
 const rs=data[kind];$("legal-count").textContent=rs.length+" implicaciones formalizadas · las premisas de cada regla deben cumplirse conjuntamente";
 // Rule nodes preserve conjunctions. Repeated atoms have the same identity.
 const atoms=[...new Set(rs.flatMap(r=>[...r.premisas,r.conclusion]))], rules=rs.map((r,i)=>({id:"r"+i,...r}));
 const levels=new Map(atoms.map(a=>[a,0]));for(let i=0;i<rules.length;i++)for(const r of rules){const depth=Math.max(0,...r.premisas.map(a=>levels.get(a)))+2;levels.set(r.conclusion,Math.max(levels.get(r.conclusion),depth));}
 const items=atoms.map(a=>({id:a,label:atom(a),level:levels.get(a)})).concat(rules.map(r=>({id:r.id,label:fuente(r.fuente),level:Math.max(0,...r.premisas.map(a=>levels.get(a)))+1,rule:true})));
 const grouped=new Map();for(const item of items){if(!grouped.has(item.level))grouped.set(item.level,[]);grouped.get(item.level).push(item);}
 const w=Math.max(520,...[...grouped.values()].map(a=>a.length*200+20)),h=(Math.max(...grouped.keys())+1)*100+20,coords=new Map();
 const s=svg("svg",{width:w,height:h,viewBox:"0 0 "+w+" "+h,role:"img","aria-label":"Implicaciones del razonamiento deductivo"});
 for(const [level,row] of grouped)row.forEach((n,i)=>coords.set(n.id,{x:(w-row.length*200)/2+i*200+100,y:level*100+20}));
 for(const r of rules)for(const [a,b] of [...r.premisas.map(p=>[p,r.id]),[r.id,r.conclusion]]){const p=coords.get(a),q=coords.get(b);s.append(svg("path",{d:"M"+p.x+" "+(p.y+48)+" L"+q.x+" "+q.y,stroke:"#536e65","stroke-width":1.5,fill:"none"}));s.append(svg("path",{d:"M"+(q.x-4)+" "+(q.y-7)+" L"+q.x+" "+q.y+" L"+(q.x+4)+" "+(q.y-7),stroke:"#536e65",fill:"none"}));}
 for(const item of items){const p=coords.get(item.id);s.append(svg("rect",{x:p.x-92,y:p.y,width:184,height:48,rx:4,fill:item.rule?"#213f58":"#d9e89d",stroke:"#536e65"}));const words=item.label.split(" "),lines=[""];for(const word of words){if((lines.at(-1)+" "+word).length>27)lines.push(word);else lines[lines.length-1]+=(lines.at(-1)?" ":"")+word;}for(let i=0;i<lines.length;i++){const t=svg("text",{x:p.x,y:p.y+24+(i-(lines.length-1)/2)*13,"text-anchor":"middle","font-size":11,fill:item.rule?"#fff":"#172c32"});t.textContent=lines[i];s.append(t);}}
 const frame=el("div",undefined,"graph-frame");frame.append(s);box.append(frame);
 const list=el("ul");for(const r of rs)list.append(el("li",fuente(r.fuente)+": "+r.premisas.map(atom).join(" Y ")+" → "+atom(r.conclusion)));box.append(list);
}
async function init(){
 const r=await fetch("grafo.json",{cache:"no-cache"});if(!r.ok)throw Error("grafo");data=await r.json();if(!/^[a-f0-9]{40}$/.test(data.sha)||!Array.isArray(data.declaraciones))throw Error("datos");
 nodes=new Map(data.declaraciones.map(n=>[n.id,n]));incoming=new Map();
 for(const n of nodes.values())for(const dep of new Set([...n.tipo,...n.cuerpo]))if(dep!==n.id){if(!incoming.has(dep))incoming.set(dep,[]);incoming.get(dep).push(n.id);}
 const count=[...nodes.values()].filter(n=>n.principal&&n.clase==="teorema").length;
 $("graph-status").textContent=count+" teoremas explícitos · "+nodes.size.toLocaleString("es-SV")+" declaraciones de Lean · "+data.catalogo.length+" reglas catalogadas";
 const central=$("graph-central");central.append(el("span","Teoremas con más referencias directas:","graph-meta"));
 const ranked=[...nodes.values()].filter(n=>n.principal&&n.clase==="teorema").sort((a,b)=>(incoming.get(b.id)||[]).length-(incoming.get(a.id)||[]).length||a.nombre.localeCompare(b.nombre)).slice(0,5);
 for(const n of ranked){const b=el("button",short(n)+" ("+(incoming.get(n.id)||[]).length+")");b.type="button";b.onclick=()=>{mode="focus";select(n.id)};central.append(b);}
 const mod=$("graph-module");for(const m of data.modulos)mod.append(new Option(m.replace("CodigoTributario.",""),m));
 for(const b of document.querySelectorAll("[data-graph-mode]"))b.onclick=()=>{mode=b.dataset.graphMode;if(mode==="focus"&&!active)active=current()[0]?.id;render();details();};
 for(const id of ["graph-search","graph-module"])$(id).addEventListener(id==="graph-search"?"input":"change",()=>{if(mode==="focus")mode="all";render()});
 $("graph-pick").onchange=e=>{if(e.target.value)select(e.target.value)};
 $("legal-mode").onchange=()=>{ $("legal-search").disabled=$("legal-mode").value!=="catalogo";legal();};
 $("legal-search").oninput=legal;
 render();details();legal();
}
init().catch(e=>{$("graph-status").textContent="No se pudo cargar la red. Consulte los datos JSON y el código fuente.";console.error(e);});
})();
