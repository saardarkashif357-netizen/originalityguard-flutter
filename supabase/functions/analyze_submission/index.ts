import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.46.1";

function norm(t: string){return (t||"").toLowerCase().replace(/[^\w\s.]/g," ").replace(/\s+/g," ").trim();}
function words(t: string){return norm(t).split(" ").filter(w=>w.length>2);}
function sentences(t: string){return (t||"").split(/[.!?]+/).map(s=>s.trim()).filter(s=>s.split(/\s+/).length>=6);}
function jac(a: string[], b: string[]){const A=new Set(a),B=new Set(b);const i=[...A].filter(x=>B.has(x)).length;return i/(new Set([...A,...B]).size||1);}
function plagiarism(text: string, corpus: string[]){
  const tw=words(text); let best=0; const matched:string[]=[]; const ss=sentences(text);
  for(const src of corpus){best=Math.max(best,jac(tw,words(src)));const ns=norm(src);for(const s of ss){const x=norm(s);if(x.length>35&&ns.includes(x.slice(0,Math.min(x.length,160))))matched.push(s);}}
  const unique=[...new Set(matched)];
  return {score:Math.min(100,Math.round(best*100+Math.min(unique.length*8,40))), matched:unique.slice(0,8)};
}
function ai(text: string){
  const ws=words(text), ss=sentences(text); if(ws.length<40)return {score:10,details:{short_text:1}};
  const unique=new Set(ws).size/ws.length; const avg=ss.length?ws.length/ss.length:ws.length;
  const transitions=ws.filter(w=>["moreover","furthermore","therefore","however","additionally","overall","significant","crucial","essential"].includes(w)).length;
  let score=5; if(unique>.55&&unique<.78)score+=25; if(avg>16&&avg<30)score+=25; if(transitions>4)score+=18; if(text.length>800)score+=12;
  return {score:Math.max(5,Math.min(95,Math.round(score))),details:{unique,avg,transitions}};
}
function risk(p:number,a:number){if(p>=75||(p>=55&&a>=65))return"very_high";if(p>=50||a>=75)return"high";if(p>=25||a>=45)return"medium";return"safe";}
serve(async(req)=>{
  try{
    const supabase=createClient(Deno.env.get("SUPABASE_URL")!,Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);
    const body=await req.json(); const submissionId=body.submission_id; const text=body.text||"";
    if(!submissionId)return new Response(JSON.stringify({error:"submission_id required"}),{status:400});
    const {data:docs}=await supabase.from("source_documents").select("content").limit(100);
    const {data:subs}=await supabase.from("submissions").select("extracted_text").neq("id",submissionId).limit(100);
    const corpus=[...(docs||[]).map(d=>d.content||""),...(subs||[]).map(s=>s.extracted_text||"")].filter(Boolean);
    const p=plagiarism(text,corpus); const a=ai(text); const o=Math.max(0,Math.round(100-(p.score*.75+a.score*.25))); const r=risk(p.score,a.score);
    const remarks=r==="very_high"?`Very high risk detected. Plagiarism ${p.score}% and AI probability ${a.score}%. Teacher review strongly recommended.`:r==="high"?"High risk indicators found. Review matched text and writing pattern.":r==="medium"?"Medium risk detected. Some similarity or AI-like pattern found.":"Submission appears mostly original based on current checks.";
    const recommendations=["Review matched sentences before final decision.","Ask student for clarification if high risk is shown.","Use report as decision-support, not final proof."];
    const {data,error}=await supabase.from("reports").upsert({submission_id:submissionId,plagiarism_score:p.score,ai_probability:a.score,originality_score:o,risk_level:r,remarks,matched_sentences:p.matched,recommendations,raw_details:{ai_details:a.details,method:"internal_similarity_plus_ai_likelihood"}},{onConflict:"submission_id"}).select().single();
    if(error)throw error;
    await supabase.from("submissions").update({status:"checked"}).eq("id",submissionId);
    return new Response(JSON.stringify(data),{headers:{"Content-Type":"application/json"}});
  }catch(e){return new Response(JSON.stringify({error:String(e?.message||e)}),{status:500,headers:{"Content-Type":"application/json"}});}
});
