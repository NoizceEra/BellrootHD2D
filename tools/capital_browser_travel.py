"""Test an exported solo Web build at a fresh loopback origin with a synthetic
native QA checkpoint. Never target a production URL or a real browser profile.
Chromium mobile emulation is not physical iOS WebKit certification."""
import argparse
import base64
import functools
import http.server
import json
import threading
import time
from pathlib import Path
from urllib.parse import urlsplit

from playwright.sync_api import sync_playwright
from renaissance_browser_journey import READ_SAVE
from m25_browser_smoke import QuietHandler

SEED = """async (fixture) => {
    if(location.hostname !== '127.0.0.1') throw Error('loopback only');
    const db = await new Promise((resolve,reject) => {
      const r=indexedDB.open('/userfs',21);
      r.onupgradeneeded=()=>r.result.createObjectStore('FILE_DATA').createIndex('timestamp','timestamp',{unique:false});
      r.onsuccess=()=>resolve(r.result);r.onerror=()=>reject(r.error);
    });
    try {
      const tx=db.transaction('FILE_DATA','readwrite');
      const store=tx.objectStore('FILE_DATA');
      if(await new Promise((resolve,reject)=>{const r=store.count();r.onsuccess=()=>resolve(r.result);r.onerror=()=>reject(r.error)})) throw Error('not a fresh profile');
      store.put({timestamp:new Date(),mode:33206,contents:new TextEncoder().encode(JSON.stringify(fixture))},'/userfs/save.json');
      await new Promise((resolve,reject)=>{tx.oncomplete=resolve;tx.onerror=()=>reject(tx.error);tx.onabort=()=>reject(tx.error)});
    } finally {db.close()}
}"""
EVENTS = "()=>JSON.parse(localStorage.getItem('bellroot-stability-v2')||'[]')"
def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--web',type=Path,required=True)
    p.add_argument('--fixture',type=Path,required=True)
    p.add_argument('--out',type=Path,required=True)
    args=p.parse_args()
    args.out.mkdir(parents=True,exist_ok=True)
    fixture=json.loads(args.fixture.read_text(encoding='utf8'))
    assert fixture['level']==1 and fixture['pos']==[3.0,8.5], 'expected disposable QA origin'
    release=json.loads((args.web/'release.json').read_text())
    assert release['world_endpoint']=='', 'solo build only'
    result={'commit':release['commit'],'profile':'1280x720 Chromium mobile/touch emulation, DPR 1','checks':[],'errors':[],'events':[]}
    server=http.server.ThreadingHTTPServer(('127.0.0.1',0),functools.partial(QuietHandler,directory=str(args.web)))
    threading.Thread(target=server.serve_forever,daemon=True).start()
    origin=f'http://127.0.0.1:{server.server_port}'
    try:
        with sync_playwright() as pw:
            browser=pw.chromium.launch(executable_path=r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe",headless=True,args=['--enable-unsafe-swiftshader','--use-angle=swiftshader','--disable-extensions','--no-first-run'])
            context=browser.new_context(viewport={'width':1280,'height':720},device_scale_factor=1,is_mobile=True,has_touch=True)
            context.route('**/*',lambda route:route.continue_() if urlsplit(route.request.url).netloc==urlsplit(origin).netloc else route.abort())
            context.route_web_socket('**/*',lambda ws:ws.close())
            page=context.new_page()
            page.on('pageerror',lambda e:result['errors'].append(str(e)))
            page.on('console',lambda e:result['errors'].append(e.text[:500]) if e.type=='error' else None)
            page.on('crash',lambda _:result['errors'].append('page crashed'))
            def shot(name):
                cdp=context.new_cdp_session(page)
                png=cdp.send('Page.captureScreenshot',{'format':'png','captureBeyondViewport':False})
                (args.out/(name+'.png')).write_bytes(base64.b64decode(png['data']))
                cdp.detach()
            def passed(name):
                result['checks'].append(name);print('PASS '+name,flush=True)
            try:
                page.goto(origin+'/robots.txt',wait_until='domcontentloaded')
                page.evaluate(SEED,fixture)
                assert page.evaluate(READ_SAVE)['pos']==fixture['pos']
                passed('disposable loopback checkpoint seeded')
                page.goto(origin+'/',wait_until='domcontentloaded')
                page.locator('#quality').select_option('lite')
                page.locator('#play').click(timeout=15000)
                page.wait_for_function("""()=>document.documentElement.classList.contains('game-active')&&document.querySelector('#status').hidden&&JSON.parse(localStorage.getItem('bellroot-stability-v2')||'[]').some(e=>e.event==='boot')""",timeout=100000)
                page.wait_for_timeout(1200)
                shot('title');passed('actual Web export booted')
                page.mouse.click(320,449,delay=300)
                page.wait_for_timeout(2200);shot('origin')
                # The fixture resumes at the genuine Chimecross gate. No
                # teleport, script injection, save mutation or QA hooks after boot.
                page.keyboard.press('KeyE',delay=150)
                page.wait_for_function("""()=>JSON.parse(localStorage.getItem('bellroot-stability-v2')||'[]').some(e=>e.event==='travel:lebellia:begin')""",timeout=12000)
                passed('actual E interaction begins capital travel')
                page.wait_for_function("""()=>JSON.parse(localStorage.getItem('bellroot-stability-v2')||'[]').some(e=>e.event==='travel:lebellia:rendered')""",timeout=45000)
                page.wait_for_timeout(1200);shot('capital')
                result['events']=page.evaluate(EVENTS)
                assert not any(e['event']=='context-lost' for e in result['events'])
                assert not page.locator('#status').is_visible()
                passed('capital rendered without context loss or reload')
                deadline=time.monotonic()+10
                checkpoint=None
                while time.monotonic()<deadline:
                    checkpoint=page.evaluate(READ_SAVE)
                    if checkpoint and checkpoint.get('saved_at',0)>fixture['saved_at']:break
                    page.wait_for_timeout(300)
                assert checkpoint and checkpoint.get('saved_at',0)>fixture['saved_at'] and checkpoint['pos']==[3,8.5]
                passed('durable safe-origin IndexedDB checkpoint')
                assert not result['errors'],result['errors']
                result['pass']=True
            finally:
                try:
                    result['events']=page.evaluate(EVENTS)
                    if not result.get('pass'):shot('failure')
                except Exception:pass
                context.close();browser.close()
    finally:
        server.shutdown();server.server_close()
        (args.out/'result.json').write_text(json.dumps(result,indent=2),encoding='utf8')
    assert result.get('pass'),result
if __name__=='__main__':main()
