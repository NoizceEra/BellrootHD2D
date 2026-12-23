/* One original landscape at a time. No actors, lore panels, timers or video. */
(() => {
  "use strict";
  const names=Object.freeze({chimecross:"Chimecross",cloudgrove:"Cloudgrove",lebellia:"Lebellia",willowmere:"Willowmere",underroot:"Underroot","great-plains":"Great Plains"});
  const keys=Object.keys(names);
  function mount(status) {
    const art=status.querySelector("#atlas-art"),title=status.querySelector("#atlas-name");
    let active="",lite=false;
    function show(key,performance=false) {
      if(!Object.hasOwn(names,key))return false;
      const src="loading-lore/"+key+(performance?"-lite":"")+".webp";
      active=key;lite=performance;
      title.textContent=names[key];
      status.classList.add("landscape-loading");
      if(art.getAttribute("src")!==src)art.src=src;
      return true;
    }
    function hide() {
      active="";
      status.classList.remove("landscape-loading");
      art.removeAttribute("src");
      title.textContent="";
    }
    art.addEventListener("error",()=>{if(active)hide();});
    return Object.freeze({show,hide,keys});
  }
  window.BellrootLandscapeAtlas=Object.freeze({mount,keys,names});
})();
