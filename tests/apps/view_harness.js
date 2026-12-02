#!/usr/bin/env node
/* no-dependency View harness and stdio host adapter */
const fs=require('fs');
const args=process.argv.slice(2);
const checkIndex=args.indexOf('--check');
const probe=args.includes('--probe');
const stdio=args.includes('--stdio');

function main(html){
 const listeners={};
 let refreshClicks=0, outbound=[], events=[];
 global.window={
  parent:{postMessage:m=>{outbound.push(m);events.push(m.method||m)}},
  addEventListener:(n,f)=>{listeners[n]=f},
 };
 global.document={
  documentElement:{dataset:{}},
  getElementById:id=>({addEventListener:(n,f)=>{if(id==='refresh'&&n==='click') listeners.refresh=f}}),
  querySelector:()=>({innerHTML:'',appendChild(){}}),
  createElementNS:()=>({setAttribute(){}})
 };
 const script=html.match(/<script(?:[^>]*)>([\s\S]*?)<\/script>/i);
 eval(script?script[1]:html);
 const sent=outbound;
 if(!sent.some(m=>m.method==='ui/initialize')) throw new Error('missing ui/initialize');
 if(listeners.message) listeners.message({data:{jsonrpc:'2.0',id:100,method:'ui/initialize',result:{hostContext:{}}}});
 listeners.message?.({data:{jsonrpc:'2.0',method:'ui/notifications/tool-input',params:{points:5}}});
 listeners.message?.({data:{jsonrpc:'2.0',method:'ui/notifications/tool-result',params:{structuredContent:{points:[1,4,9]}}}});
 if(listeners.refresh) listeners.refresh();
 if(!outbound.some(m=>m.method==='tools/call')) throw new Error('refresh did not call tools/call');
 listeners.message?.({data:{jsonrpc:'2.0',id:101,method:'ui/resource-teardown',params:{}}});
 if(!outbound.some(m=>m.id===101&&m.result)) throw new Error('missing teardown acknowledgment');
}

if(checkIndex>=0){
 try{main(fs.readFileSync(args[checkIndex+1],'utf8'));console.log('VIEW_OK');process.exit(0)}
 catch(e){console.error(e.message);process.exit(1)}
} else if(stdio){
 let initialized=false,seq=1;
 // Initiate the View side of the ui/initialize handshake.
 console.log(JSON.stringify({jsonrpc:'2.0',id:1,method:'ui/initialize',params:{protocolVersion:'2026-01-26',clientCapabilities:{}}}));
 process.stdin.setEncoding('utf8');
 let buffer='';
 process.stdin.on('data',chunk=>{
  buffer+=chunk; let nl;
  while((nl=buffer.indexOf('\n'))>=0){
   const line=buffer.slice(0,nl).trim();buffer=buffer.slice(nl+1);if(!line)continue;
   let m;try{m=JSON.parse(line)}catch(e){continue}
   if(m.id&&m.result&&m.result.protocolVersion){
    console.log(JSON.stringify({jsonrpc:'2.0',method:'ui/notifications/initialized',params:{}}));
   }else if(m.method==='ui/notifications/tool-input'){
    // no view DOM needed in stdio mode
   }else if(m.method==='ui/notifications/tool-result'){
    console.log(JSON.stringify({jsonrpc:'2.0',id:seq++,method:'tools/call',params:{name:'chart_refresh',arguments:{points:5}}}));
    if(probe){
     console.log(JSON.stringify({jsonrpc:'2.0',id:seq++,method:'tools/call',params:{name:'model_only',arguments:{}}}));
     console.log(JSON.stringify({jsonrpc:'2.0',id:seq++,method:'ui/open-link',params:{url:'javascript:alert(1)'}}));
     console.log(JSON.stringify({jsonrpc:'2.0',id:seq++,method:'resources/read',params:{uri:'https://example.com/data'}}));
    }
   }else if(m.method==='ui/resource-teardown'){
    console.log(JSON.stringify({jsonrpc:'2.0',id:m.id,result:{}}));
   }
  }
 });
} else {
 console.error('usage: --check FILE.html | --stdio [--probe]');
 process.exit(2);
}
