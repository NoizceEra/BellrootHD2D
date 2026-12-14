/* Bellroot's browser-only illustrated travel atlas. No game-resource imports. */
(() => {
  "use strict";
  const cards = Object.freeze({
    chimecross: {name:"Chimecross", epithet:"Where the first bell rings", lore:"Beneath familiar boughs, the village keeps its bells, gardens and humble traditions alive. Every Bellkeeper's journey begins with a small act of courage.", tip:"Speak with the villagers and learn the ways of your calling before wandering farther."},
    cloudgrove: {name:"Cloudgrove", epithet:"Sails above the canopy", lore:"Bridges and windborne routes bind the settlements high among the branches. Their bells carry stories from the world below.", tip:"The ferry connects the skyward settlements to the roads beneath the canopy."},
    lebellia: {name:"Lebellia", epithet:"The Crown of the Inner Realms", lore:"Around the living Heartroot, merchants, archivists, wardens and pilgrims meet beneath the boughs of the capital. Twelve wards preserve the stories of the inner realms.", tip:"Visit the capital's stewards, council and archive to discover the city's charter testimonies."},
    willowmere: {name:"Willowmere", epithet:"Lanterns on still water", lore:"Reed roofs, quiet waterways and lantern-lit paths shelter the turtlefolk. The fen remembers what the waters have carried away.", tip:"Follow the waterways and seek local testimony before venturing into the deeper fen."},
    underroot: {name:"Underroot", epithet:"Beneath the ancient roots", lore:"Among shadowed roots and luminous caverns lie remnants of a forgotten age. Ancient mechanisms and the stories of its inhabitants await discovery.", tip:"Prepare your equipment and supplies before exploring the deeper passages."},
    "great-plains": {name:"Great Plains", epithet:"Beyond the sheltering boughs", lore:"Where the roots give way to open horizons, distant camps and winding roads mark the frontier. A wider world waits beyond the tree.", tip:"Seek out frontier routes as the story unfolds, and replenish your supplies along the way."}
  });
  const keys=Object.keys(cards);
  function mount(status, {lowSpec=()=>false}={}) {
    const art=status.querySelector("#lore-art");
    const section=status.querySelector("#loading-lore");
    const name=status.querySelector("#lore-name");
    const subtitle=status.querySelector("#lore-epithet");
    const lore=status.querySelector("#lore-copy");
    const tip=status.querySelector("#lore-tip");
    let region="",timer=null,phase="";
    function stop() { if(timer!==null) clearInterval(timer); timer=null; }
    function show(key, mode="travel") {
      if(!Object.hasOwn(cards,key)) return false;
      const card=cards[key];
      phase=mode;
      status.classList.add("has-lore");
      status.classList.toggle("lore-static",lowSpec() || matchMedia("(prefers-reduced-motion: reduce)").matches);
      if(region!==key || !art.hasAttribute("src")) {
        region=key;
        art.src="loading-lore/"+key+".svg";
        name.textContent=card.name;
        subtitle.textContent=card.epithet;
        lore.textContent=card.lore;
        tip.textContent=card.tip;
      }
      section.hidden=false;
      return true;
    }
    function hide() {
      stop();phase="";region="";
      status.classList.remove("has-lore","lore-static");
      section.hidden=true;
      art.removeAttribute("src");
    }
    function beginJourney() {
      stop();
      let i=0;
      show(keys[i],"boot");
      // Rotate only during an actual startup wait, never delay the game.
      // On constrained devices show one still to minimize image decoding.
      if(!lowSpec() && !matchMedia("(prefers-reduced-motion: reduce)").matches)
        timer=setInterval(()=>{if(status.hidden || phase!=="boot"){stop();return;}show(keys[(++i)%keys.length],"boot");},7000);
    }
    function travel(key) {stop();return show(key,"travel");}
    art.addEventListener("error",()=>{art.removeAttribute("src");});
    return Object.freeze({beginJourney,travel,hide,show,keys});
  }
  window.BellrootLoadingAtlas=Object.freeze({cards,keys,mount});
})();
