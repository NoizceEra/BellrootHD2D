"""End-to-end Studio 2 smoke. Use a disposable draft and local port."""
from pathlib import Path
from playwright.sync_api import sync_playwright
import argparse
p=argparse.ArgumentParser()
p.add_argument("--url",default="http://127.0.0.1:4180")
p.add_argument("--out",default="build/qa/studio2")
a=p.parse_args()
out=Path(a.out);out.mkdir(parents=True,exist_ok=True)
with sync_playwright() as pw:
    browser=pw.chromium.launch(executable_path=r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe",headless=True)
    page=browser.new_page(viewport={"width":1440,"height":900})
    errors=[]
    page.on("pageerror",lambda e:errors.append(str(e)))
    page.goto(a.url)
    page.get_by_text("Local content loaded. Edit a record to begin.").wait_for()
    page.get_by_role("button",name="World builder").click()
    page.locator(".world-map").wait_for()
    page.screenshot(path=str(out/"world-builder.png"))
    assert page.locator(".world-map circle[role=button]").count()==5
    original=page.get_by_label("Position X").input_value()
    # Chimecross origin (safe ground), via numerical input in the placement inspector.
    page.get_by_label("Position X").fill("1.5")
    page.get_by_label("Position X").press("Tab")
    assert page.get_by_label("Position X").input_value()=="1.5"
    page.get_by_role("button",name="Undo",exact=True).click()
    assert page.get_by_label("Position X").input_value()==original
    page.get_by_role("button",name="Redo",exact=True).click()
    assert page.get_by_label("Position X").input_value()=="1.5"
    page.get_by_role("button",name="Shared abilities").click()
    page.get_by_label("Max energy").fill("105")
    page.get_by_label("Max energy").press("Tab")
    page.screenshot(path=str(out/"shared-abilities.png"))
    page.get_by_role("button",name="Validate",exact=True).click()
    page.locator("#status.success").wait_for()
    assert "2 changed records" in page.locator("#status").inner_text()
    page.get_by_role("button",name="Review & apply").click()
    page.locator("dialog[open]").wait_for()
    assert "energy: 100 -> 105" in page.locator("#review-list").inner_text()
    page.get_by_role("button",name="Cancel",exact=True).click()
    page.get_by_role("button",name="Crafting").click()
    page.locator(".structured-row").first.wait_for()
    assert page.get_by_role("button",name="Add ingredient").count()==1
    page.get_by_role("button",name="Quests").click()
    page.locator(".objective-card").first.wait_for()
    page.get_by_role("button",name="Solo ability library").click()
    page.locator(".ability-entry").first.wait_for()
    assert page.locator(".ability-entry").count()==44
    page.screenshot(path=str(out/"solo-abilities.png"))
    page.get_by_role("button",name="Asset library").click()
    page.locator(".asset-card").first.wait_for()
    page.locator(".asset-card img").first.evaluate("(img) => img.decode()")
    page.screenshot(path=str(out/"asset-library.png"))
    page.get_by_role("button",name="Regions & events").click()
    assert page.get_by_label("Event active duration (ms)").input_value()=="180000"
    assert page.get_by_label("guide",exact=True).input_value()
    page.get_by_role("button",name="Economy lab").click()
    page.get_by_text("Crafting cost & resource planner").wait_for()
    page.get_by_text("Crafting fee:",exact=False).wait_for()
    page.screenshot(path=str(out/"economy-lab.png"))
    page.get_by_role("button",name="Performance lab").click()
    page.get_by_text("Regional streaming and release readiness").wait_for()
    page.get_by_text("Local QA snapshots; not live telemetry").wait_for()
    page.get_by_text("Active scenery patches:",exact=False).wait_for()
    page.get_by_text("Interior scene streaming").wait_for()
    page.get_by_text("Initial rooms: 0 / 26").wait_for()
    page.get_by_text("Kingdom and dungeon streaming").wait_for()
    page.get_by_text("Initial destinations: 0 / 8").wait_for()
    page.get_by_text("Downloadable content",exact=True).wait_for()
    page.get_by_text("Minimal Web runtime delivery test: Passed",exact=False).wait_for()
    page.get_by_text("Destination registry",exact=True).wait_for()
    page.get_by_text("Cloudgrove | kingdom | v1 | on_demand",exact=False).wait_for()
    page.screenshot(path=str(out/"performance-lab.png"))
    page.on("dialog",lambda d:d.accept())
    page.get_by_role("button",name="Reset draft").click()
    page.get_by_text("Draft reset.").wait_for()
    assert not errors,errors
    browser.close()
    print("STUDIO2_BROWSER_PASS map, undo/redo, combat draft, field diff, recipes, objectives, solo export, assets, events, reset")
