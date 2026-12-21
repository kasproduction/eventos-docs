const fs=require("fs");
const costos={};
for (const g of ["app","web","panel","mc","escrituras"]) for (const r of require(`./${process.argv[2]||"."}/costo-${g}.json`).resultados) costos[(r.ruta)]=r;
const sinQ=p=>p.split("?")[0];
const porSinQ={}; for (const [k,v] of Object.entries(costos)) (porSinQ[sinQ(k)] ??= []).push(v);
function costo(ruta){ const c=costos[ruta]; if(c&&c.estado<400) return c; const l=(porSinQ[sinQ(ruta)]||[]).filter(x=>x.estado<400); if(!l.length) return null;
  return {consultas:l.reduce((s,x)=>s+x.consultas,0)/l.length,cpuMs:l.reduce((s,x)=>s+x.cpuMs,0)/l.length,msBase:l.reduce((s,x)=>s+x.msBase,0)/l.length,detalle:l[0].detalle}; }
// identidad y puertas: lo que se repite en cada pedido
const FIJO=[/FROM `personal_access_tokens`|`p` \. `abilities`/, /`u` \. `is_active` AS `IsActive`/, /model_has_roles/, /`registration_approved_at` , `a2`/, /SELECT EXISTS \( SELECT \? FROM `events`/, /SELECT EXISTS \( SELECT \? FROM `attendees`/, /FROM `modules` AS `m` WH|`m` \. `enabled` AS `Enabled`/, /`a` \. `role` AS `Role` , `a` \. `checked_in_at`/, /SELECT `a` \. `id` FROM `attendees` AS `a` WHERE \( `a` \. `event_id`/];
function fijo(c){ if(!c?.detalle) return 0; let n=0; for(const d of c.detalle) if(FIJO.some(r=>r.test(d.sql))) n+=d.veces; return n; }
const filas=[];
function sumar(nombre, grupo, rutas, nota=""){ let q=0,cpu=0,db=0,f=0,falta=[]; for(const r of rutas){ const c=costo(r); if(!c){falta.push(r);continue;} q+=c.consultas; cpu+=c.cpuMs; db+=c.msBase; f+=fijo(c);} filas.push({nombre,grupo,pedidos:rutas.length,q:Math.round(q),fijo:Math.round(f),cpu:Math.round(cpu),db:Math.round(db),nota,falta}); }
// webapp
for (const x of require(`./${process.argv[2]||"."}/pantallas-asistente.json`)) { const rutas=[]; for(const [k,n] of Object.entries(x.porRuta)){ const r=k.split(" ")[1]; for(let i=0;i<n;i++) rutas.push(r);} sumar(x.ruta,"webapp",rutas); }
for (const x of require(`./${process.argv[2]||"."}/pantallas-publico.json`)) { const rutas=[]; for(const [k,n] of Object.entries(x.porRuta)){ const r=k.split(" ")[1]; for(let i=0;i<n;i++) rutas.push(r);} sumar(x.ruta,"webapp publica",rutas); }
for (const x of require(`./${process.argv[2]||"."}/pantallas-panel.json`)) { const rutas=[]; for(const [k,n] of Object.entries(x.porRuta)){ const r=k.split(" ")[1]; for(let i=0;i<n;i++) rutas.push(r);} sumar(x.ruta,"panel",rutas); }
{ const x=require(`./${process.argv[2]||"."}/pantallas-mc.json`); const rutas=[]; for(const [k,n] of Object.entries(x.por)){ const r=k.split(" ")[1]; if(!r.startsWith("/api/")) continue; for(let i=0;i<n;i++) rutas.push(r);} sumar("Mission Control (abrir)","mission control",rutas); }
// app (rutas del mapa del codigo)
const A="/api/v1/", e="events/1/";
const app={
 "Arranque de la app (en frio)":["auth/me","events/1/branding","me/pending-invitations?event_id=1","me/contact-requests?event_id=1","events/1/modules","events/1/announcements","events/1/agenda","events/1/leaderboard","me/points?event_id=1","events/1/my-passport","events/1/highlights","events/1/post-event-survey","auth/me"],
 "Volver la app al frente (lo que vencio)":["me/points?event_id=1","events/1/my-passport","events/1/highlights","events/1/announcements","events/1/leaderboard","events/attendance-checks/pending?event_id=1","me/contact-requests?event_id=1","me/pending-invitations?event_id=1"],
 "Reconexion del tiempo real":["events/1/agenda","events/1/announcements","events/1/branding","events/1/modules"],
 "Mi agenda (cada vez que se enfoca)":["events/1/agenda?favorites=true","events/1/my-ratings"],
 "Mi QR (abrir)":["me/qr?event_id=1","me/profile","events/1/badge"],
 "Mi QR (cada 50 s, montada aunque no se vea)":["me/qr?event_id=1"],
 "Networking":["events/1/attendees?page=1&q=","events/1/suggested-contacts","me/contacts?event_id=1","me/contact-requests?event_id=1","me/blocked?event_id=1"],
 "Perfil":["events/1/pages","events/1/modules","me/points?event_id=1","me/profile","events/1/my-interests"],
 "Sesion en vivo":["events/1/sessions/240/live-config","events/1/my-ratings","sessions/240/chat/messages","events/1/sessions/240/questions"],
 "Social (cada vez que se enfoca)":["events/1/wall","events/1/photos","events/1/photos/contest","events/1/stories"],
 "Desafio / ranking":["events/1/leaderboard","me/points?event_id=1","events/1/my-passport","events/1/rewards","me/redemptions?event_id=1","me/prizes?event_id=1"],
 "Speaker":["events/1/speakers/19","events/1/my-speaker-ratings"],
 "Speakers":["events/1/speakers"], "Sponsors":["events/1/sponsors"], "Documentos":["events/1/documents"],
 "FAQ":["events/1/faqs","events/support/mine?event_id=1"], "Encuestas":["events/1/surveys"], "Perfil de otra persona":["attendees/1/profile"],
 "Onboarding (antes de entrar)":["events/1/onboarding","events/1/registration-fields"],
};
for (const [n,l] of Object.entries(app)) sumar(n,"app",l.map(x=>A+x));
sumar("Votar una encuesta","escritura",["/api/v1/events/polls/8/vote"]);
sumar("Registrarse en la landing","escritura",["/api/v1/public/events/summit-empresarial-2026/register"]);
filas.sort((a,b)=>b.q-a.q);
const total=filas.filter(f=>f.grupo!=="escritura").reduce((s,f)=>s+f.q,0);
fs.writeFileSync("tabla.json",JSON.stringify({total,filas},null,1));
let md="| # | Pantalla | Donde | Pedidos a la API | Consultas a la base | De esas, identidad y permisos | Procesador de la Api (ms) | Tiempo de la base (ms) | Del total |\n|---|---|---|---|---|---|---|---|---|\n";
filas.forEach((f,i)=>{ md+=`| ${i+1} | ${f.nombre} | ${f.grupo} | ${f.pedidos} | ${f.q} | ${f.fijo} (${f.q?Math.round(100*f.fijo/f.q):0} %) | ${f.cpu} | ${f.db} | ${f.grupo==="escritura"?"aparte":(100*f.q/total).toFixed(1)+" %"} |\n`; if(f.falta.length) md+=`|  | falta costo: ${f.falta.join(", ")} |||||||\n`;});
fs.writeFileSync("tabla.md",md); console.log("total",total); console.log(md);
// por pedido: cuantas veces aparece en todas las pantallas de la webapp
