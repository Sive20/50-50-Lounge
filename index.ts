Deno.serve(async req=>{
 if(req.headers.get('x-secret')!==Deno.env.get('HOOK_SECRET'))return new Response('no',{status:401});
 const{record:r}=await req.json();
 const text=`Reference ${r.reference} (Pending)\n${r.name}, ${r.phone}, ${r.email}\n${r.reservation_date} ${r.reservation_time}, ${r.guests} guests, ${r.type}\n${r.notes??''}`;
 for(const to of ['info@fifftyfiffty.co.za',r.email]){
  const x=await fetch('https://api.resend.com/emails',{method:'POST',headers:{Authorization:`Bearer ${Deno.env.get('RESEND_API_KEY')}`,'Content-Type':'application/json'},
   body:JSON.stringify({from:Deno.env.get('MAIL_FROM'),to,subject:`Table request ${r.reference}`,text})});
  if(!x.ok)console.error(await x.text());}
 return new Response('ok');});
