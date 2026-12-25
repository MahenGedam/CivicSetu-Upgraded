(()=> {
 const $=id=>document.getElementById(id);
 const DRAFT_KEY='civicsetu_nanded_offline_drafts_v1';
 const categories=['Water Supply & Sanitation','Roads & Potholes','Electricity','Garbage Collection & Waste Management','Drainage & Sewage','Street Lights','Public Health & Hospitals','Education & Schools','Agriculture & Farmer Issues','Public Transport','Police & Public Safety','Housing & Property','Environment & Pollution','Women & Child Welfare','Government Services & Certificates'];
 function readDrafts(){try{return JSON.parse(localStorage.getItem(DRAFT_KEY)||'[]')}catch(_){return[]}}
 function writeDrafts(x){localStorage.setItem(DRAFT_KEY,JSON.stringify(x))}
 function renderDrafts(){
   const host=$('civic-offline-drafts');if(!host)return;
   const list=readDrafts();
   host.innerHTML='<h3 class="font-bold mb-2">Offline complaint drafts ('+list.length+')</h3>'+(list.length?list.map((d,i)=>`<div class="border rounded-xl p-3 mb-2 flex flex-wrap justify-between gap-2"><div><b>${d.summary||'Untitled complaint'}</b><p class="text-xs text-slate-500">${new Date(d.savedAt).toLocaleString()} · ${d.ward||'Ward not selected'}</p></div><div class="flex gap-2"><button data-draft-load="${i}" class="text-sm font-semibold text-blue-700">Open</button><button data-draft-delete="${i}" class="text-sm font-semibold text-red-600">Delete</button></div></div>`).join(''):'<p class="text-sm text-slate-500">No saved drafts on this device.</p>');
 }
 function init(){
   const submit=$('btn-submit');
   if(submit&&!$('btn-save-draft')){
     const b=document.createElement('button');b.id='btn-save-draft';b.type='button';b.className='px-4 py-3 rounded-xl border border-orange-300 text-orange-700 font-semibold';b.textContent='Save offline draft';
     submit.parentNode.insertBefore(b,submit);
     const host=document.createElement('section');host.id='civic-offline-drafts';host.className='card p-4 mt-4';const parent=submit.closest('.card')||submit.parentNode.parentNode;parent.appendChild(host);renderDrafts();
     b.addEventListener('click',()=>{
       const text=($('in-text')?.value||'').trim();if(!text){alert('Enter your complaint before saving a draft.');return}
       const drafts=readDrafts();drafts.unshift({id:(crypto.randomUUID?crypto.randomUUID():String(Date.now())),summary:text.slice(0,100),text,ward:$('in-ward')?.value||'',lang:$('in-lang')?.value||'en-IN',category:$('in-category')?.value||categories[0],savedAt:new Date().toISOString()});
       writeDrafts(drafts.slice(0,30));renderDrafts();if(typeof toast==='function')toast('Draft saved on this device','It will remain here until you submit or delete it.','emer');
     });
     host.addEventListener('click',e=>{
       const load=e.target.closest('[data-draft-load]'),del=e.target.closest('[data-draft-delete]');
       if(load){const d=readDrafts()[Number(load.dataset.draftLoad)];if(d){$('in-text').value=d.text;$('in-ward').value=d.ward;$('in-lang').value=d.lang;if($('in-category'))$('in-category').value=d.category;if(typeof toast==='function')toast('Draft opened','Review it, add any evidence, then submit.','emer')}}
       if(del){const a=readDrafts();a.splice(Number(del.dataset.draftDelete),1);writeDrafts(a);renderDrafts()}
     });
   }
 }
 document.addEventListener('click',e=>{
   const b=e.target.closest('#btn-submit,[data-act],[data-cmd-action],[data-upvote],[data-verify]');
   if(!b)return;
   if(b.dataset.civicBusy==='1'){e.preventDefault();e.stopImmediatePropagation();return}
   b.dataset.civicBusy='1';if(b.id==='btn-submit'){b.disabled=true;const old=b.innerHTML;setTimeout(()=>{b.disabled=false;b.innerHTML=old;b.dataset.civicBusy='0'},4500)}
   else setTimeout(()=>{b.dataset.civicBusy='0'},1800);
 },true);
 window.addEventListener('online',()=>{if(typeof toast==='function')toast('You are online','Your saved drafts are ready to submit when you choose.','emer')});
 if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',init);else init();
})();
