#!/usr/bin/env python3
"""Real two-browser Bellroot production smoke. Read-only public guest sessions."""
import json,time
from pathlib import Path
from playwright.sync_api import sync_playwright

SITE="https://www.bellroot.fun"
OUT=Path(__file__).resolve().parents[1]/"build"/"qa"/"m26"
OUT.mkdir(parents=True,exist_ok=True)
results=[]
with sync_playwright() as playwright:
    browser=playwright.chromium.launch(headless=True, executable_path=r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe", args=["--use-gl=angle","--use-angle=swiftshader","--enable-webgl"])
    contexts=[]
    try:
        pages=[]
        for i in range(2):
            context=browser.new_context(viewport={"width":1180,"height":750})
            contexts.append(context)
            page=context.new_page()
            entry={"name":f"M26_GroveQA_{i+1}","packets":[],"sockets":[],"errors":[]}
            results.append(entry)
            page.on("pageerror",lambda err,entry=entry:entry["errors"].append(str(err)[:250]))
            def on_socket(ws,entry=entry):
                entry["sockets"].append(ws.url)
                def message(payload):
                    try:
                        data=json.loads(payload)
                        if data.get("type") in ("welcome","player_join","player_move","player_leave","position_ack","error"):
                            entry["packets"].append({"type":data.get("type"),"id":data.get("id"),"code":data.get("code"),"name":data.get("player",{}).get("name")})
                    except Exception: pass
                ws.on("framereceived",message)
            page.on("websocket",on_socket)
            page.goto(SITE,wait_until="domcontentloaded",timeout=45000)
            page.locator("#player-name").fill(entry["name"])
            page.locator("#play").click()
            pages.append(page)
        deadline=time.monotonic()+130
        while time.monotonic()<deadline:
            if all(any(p["type"]=="welcome" for p in x["packets"]) for x in results):break
            time.sleep(1)
        for i,page in enumerate(pages):
            results[i]["canvas"] = page.locator("#canvas").evaluate("(el)=>({width:el.width,height:el.height,hidden:el.hidden})")
            results[i]["status_hidden"]=page.locator("#status").is_hidden()
            results[i]["message_count"]=len(results[i]["packets"])
            page.screenshot(path=str(OUT/f"browser_{i+1}.png"),timeout=20000)
        print("TWO_BROWSER_GODOT_REPORT",json.dumps(results,default=str))
        joined=all(any(p["type"]=="welcome" for p in x["packets"]) for x in results)
        seen=any(any(p["type"]=="player_join" and p.get("name")!=x["name"] for p in x["packets"]) for x in results)
        if joined and seen:print("TWO_BROWSER_SHARED_WORLD_PASS")
        elif joined:print("TWO_BROWSER_WORLD_JOIN_PASS_PRESENCE_UNCONFIRMED")
        else:raise RuntimeError("Actual Godot clients did not both join the shared world")
    finally:
        for context in contexts: context.close()
        browser.close()
