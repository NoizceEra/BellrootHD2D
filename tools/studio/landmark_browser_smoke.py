"""W24 real browser landmark validation/apply/rollback on a disposable source copy."""
import json
import os
import shutil
import subprocess
import tempfile
from pathlib import Path
from playwright.sync_api import sync_playwright

ROOT = Path(__file__).resolve().parents[2]
with tempfile.TemporaryDirectory(prefix="bellroot-w24-") as temp:
    dest = Path(temp)
    (dest / "package.json").write_text('{"type":"commonjs"}', encoding="utf-8")
    for rel in ["tools/studio", "tools/fixtures", "multiplayer/server/content", "content/regions", "content/narrative"]:
        shutil.copytree(ROOT / rel, dest / rel)
    for rel in ["tools/bellroot_content.js", "scripts/world_content_ids.gd"]:
        file = dest / rel
        file.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(ROOT / rel, file)
    for name in ["world_content.js", "world_movement.js"]:
        shutil.copy2(ROOT / "multiplayer/server" / name, dest / "multiplayer/server" / name)
    for file in (ROOT / "multiplayer/server").glob("*collision.json"):
        shutil.copy2(file, dest / "multiplayer/server" / file.name)
    env = os.environ.copy()
    env.pop("BELLROOT_STUDIO_READONLY_DB", None)
    env["BELLROOT_STUDIO_PORT"] = "0"
    server = subprocess.Popen(["node", "tools/studio/server.js"], cwd=dest, env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
    try:
        line = server.stdout.readline().strip()
        assert line.startswith("BELLROOT_STUDIO_READY "), line
        url = line.split()[-1]
        with sync_playwright() as pw:
            browser = pw.chromium.launch(executable_path=r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe", headless=True)
            page = browser.new_page(viewport={"width":1280,"height":800})
            page.set_default_timeout(15000)
            errors = []
            page.on("pageerror", lambda error: errors.append(str(error)))
            page.on("dialog", lambda dialog: dialog.accept())
            page.goto(url)
            page.get_by_text("Local content loaded. Edit a record to begin.").wait_for()
            page.get_by_role("button",name="Performance lab").click()
            for region in ["willowmere_reedgate", "willowmere_lilyglass"]:
                panel = page.locator(".fields").filter(has=page.get_by_role("heading",name=region.replace("_"," ")+" - landmark editor"))
                label = panel.get_by_label("Landmark text")
                label.wait_for()
                original = label.input_value()
                source = dest / "content/regions" / (region+".json")
                before = json.loads(source.read_text(encoding="utf-8"))
                label.fill(original+" QA")
                panel.get_by_role("button",name="Update label").click()
                panel.get_by_role("button",name="Validate",exact=True).click()
                preview = panel.get_by_label("Validated landmark changes")
                preview.get_by_text(original+" QA",exact=False).wait_for()
                assert original in preview.inner_text()
                panel.get_by_role("button",name="Apply locally",exact=True).click()
                panel.get_by_text("Applied to local source.",exact=False).wait_for()
                assert json.loads(source.read_text(encoding="utf-8")) != before
                panel.get_by_role("button",name="Rollback last apply").click()
                panel.get_by_text("Previous layout restored.").wait_for()
                assert json.loads(source.read_text(encoding="utf-8")) == before
                assert label.input_value() == original
            greeting = page.get_by_label("Greeting: lantern-keeper")
            greeting.wait_for()
            old = greeting.input_value()
            story = dest / "content/narrative/renaissance.json"
            before = json.loads(story.read_text(encoding="utf-8"))
            greeting.fill(old+" QA")
            page.get_by_role("button",name="Validate narrative",exact=True).click()
            page.get_by_label("Validated narrative changes").get_by_text(old+" QA",exact=False).wait_for()
            page.get_by_role("button",name="Apply narrative locally",exact=True).click()
            page.get_by_text("Narrative applied locally.",exact=True).wait_for()
            assert json.loads(story.read_text(encoding="utf-8"))["npcs"]["lantern-keeper"] == old+" QA"
            page.get_by_role("button",name="Rollback narrative",exact=True).click()
            page.get_by_text("Previous narrative restored.",exact=True).wait_for()
            assert json.loads(story.read_text(encoding="utf-8")) == before
            assert greeting.input_value() == old
            assert not errors,errors
            browser.close()
        print("W24_LANDMARK_BROWSER_PASS: both live module copies validated, applied and restored; W24_NARRATIVE_BROWSER_PASS")
    finally:
        server.terminate()
        server.wait(timeout=10)
