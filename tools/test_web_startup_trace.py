"""Deterministic tests for the opt-in startup diagnostic, not browser proof."""
import json
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

import web_startup_trace as trace


class StartupTraceTests(unittest.TestCase):
    def fixture(self):
        return ('before\r\n'+'\r\n'.join(a for a,_ in trace.ANCHORS)+'\r\nafter').encode()

    def test_exact_anchors_preserve_other_bytes(self):
        expected=('before\r\n'+'\r\n'.join(b for _,b in trace.ANCHORS)+'\r\nafter').encode()
        self.assertEqual(trace.instrument(self.fixture()),expected)

    def test_reject_missing_anchor(self):
        first=trace.ANCHORS[0][0].encode()
        with self.assertRaisesRegex(ValueError,'got 0'):
            trace.instrument(self.fixture().replace(first,b'other'))

    def test_reject_duplicate_anchor(self):
        with self.assertRaisesRegex(ValueError,'got 2'):
            trace.instrument(self.fixture()+trace.ANCHORS[0][0].encode())

    def test_hash_check_fails_closed(self):
        with tempfile.TemporaryDirectory() as d:
            p=Path(d)/'index.js';p.write_bytes(b'abc')
            self.assertEqual(trace.verify_sha(p,trace.sha(b'abc')),trace.sha(b'abc'))
            with self.assertRaisesRegex(ValueError,'Mismatched SHA256'):
                trace.verify_sha(p,trace.sha(b'abcd'))

    def test_validate_order_and_missing(self):
        names=["shell:play:click","engine:startGame:begin","module:factory:begin","wasm:create:begin","wasm:browser_streaming:begin","wasm:browser_api:resolved","wasm:create:end","runtime:run:begin","runtime:init:begin","runtime:init:end","module:factory:resolved","vfs:init:begin","vfs:init:resolved","vfs:preload:begin","vfs:preload:end","engine:callMain:begin","gl:context:begin","gl:context:returned","engine:callMain:returned","shell:overlay_hidden:observed","gl:first_draw:begin","gl:first_draw:returned"]
        events=[{"name":n,"t_ms":i} for i,n in enumerate(names)]
        trace.validate_trace({"events":events})
        with self.assertRaisesRegex(ValueError,'Missing startup boundary'):
            trace.validate_trace({"events":events[1:]})
        bad=[dict(e) for e in events];bad[0]['t_ms']=1000
        with self.assertRaisesRegex(ValueError,'out of order'):
            trace.validate_trace({"events":bad})
        missing=[e for e in events if e['name']!='wasm:browser_api:resolved']
        with self.assertRaisesRegex(ValueError,'WASM API boundaries'):
            trace.validate_trace({"events":missing})
        missing=[e for e in events if e['name']!='gl:first_draw:returned']
        with self.assertRaisesRegex(ValueError,'GL boundary'):
            trace.validate_trace({"events":missing})

    @unittest.skipUnless(shutil.which('node'),'Node required for actual JS helper test')
    def test_actual_js_init_helpers(self):
        js=r'''
const assert=require('node:assert/strict');
let t=0,callbacks=[],logs=[];
globalThis.performance={now:()=>++t};
globalThis.document={addEventListener(){}};
globalThis.MutationObserver=class{observe(){}};
globalThis.PerformanceObserver=class{observe(){}};
globalThis.requestAnimationFrame=f=>callbacks.push(f);
console.log=(...args)=>{logs.push(args);return 42;};
''' + trace.INIT + r''';
const q=globalThis.__bellrootStartupTrace, err=new Error('same'), obj={ok:true};
assert.equal(q.timed('compileShader',()=>obj),obj);
assert.throws(()=>q.timed('compileShader',()=>{throw err}),e=>e===err);
assert.equal(q.totals.compileShader.count,2);
assert.equal(q.phaseTotals.before_callMain.compileShader.count,2);
q.mark('engine:callMain:begin');
const shader={},program={},other={};
assert.equal(q.shaderCreated(0x8b31,()=>shader),shader);
assert.equal(q.source(shader,'private source example',()=>obj),obj);
assert.equal(q.attach(program,shader,()=>obj),obj);
assert.equal(q.link(program,()=>obj),obj);
const l=q.programLinks[0];
assert.equal(l.shaders[0].shader_type,0x8b31);
assert.equal(l.shaders[0].source_length,22);
assert.match(l.shaders[0].fingerprint,/^[0-9a-f]{8}$/);
assert.equal(JSON.stringify(q.programLinks).includes('private source'),false);
q.shaderCreated(0x8b31,()=>other);q.source(other,'private source example',()=>obj);
q.attach(program,other,()=>obj);q.link(program,()=>obj);
assert.equal(q.programLinks[1].shaders[1].fingerprint,l.shaders[0].fingerprint);
assert.equal(q.programLinks[1].program_id,l.program_id);
assert.equal(l.link_returned,true);
assert.throws(()=>q.link(program,()=>{throw err}),e=>e===err);
assert.equal(q.programLinks[2].link_returned,false);
assert.equal(q.timed('getProgramParameter',()=>{t+=30;return obj;},0x8b82,program),obj);
assert.equal(q.phaseTotals.callMain_before_first_draw_before_setup_log['getProgramParameter:0x8b82'].count,1);
assert.equal(q.slowCalls.length,1);
assert.equal(q.slowCalls[0].pname,0x8b82);
assert.equal(q.slowCalls[0].subject_id,l.program_id);
assert.equal(q.slowCalls[0].phase,'callMain_before_first_draw_before_setup_log');
assert.equal(q.slowCalls[0].end_ms-q.slowCalls[0].start_ms,q.slowCalls[0].duration_ms);
assert.equal(q.draw(()=>obj),obj);
assert.throws(()=>q.draw(()=>{throw err}),e=>e===err);
assert.equal(q.events.filter(e=>e.name==='gl:first_draw:begin').length,1);
assert.equal(callbacks.length,1);callbacks[0]();
assert.equal(q.events.filter(e=>e.name==='browser:raf_after_first_draw').length,1);
assert.equal(console.log('Startup stages (ms): {"game_setup":8}',obj),42);
assert.equal(logs[0][1],obj);
assert.equal(q.events.at(-1).name,'godot:startup_stages:log');
assert.throws(()=>q.timed('getShaderParameter',()=>{throw err;},0x8b81),e=>e===err);
assert.equal(q.phaseTotals.callMain_after_first_draw_after_setup_log['getShaderParameter:0x8b81'].count,1);
q.mark('engine:callMain:returned');
for(let i=0;i<70;i++)q.timed('getProgramParameter',()=>{t+=100+i;return true;},0x8b82);
assert.equal(q.phaseTotals.after_callMain['getProgramParameter:0x8b82'].count,70);
assert.equal(q.slowCalls.length,64);
assert.equal(Math.max(...q.slowCalls.map(e=>e.duration_ms)),170);
q.stop();const n=q.events.length;q.mark('ignored');q.timed('compileShader',()=>obj);
assert.equal(q.events.length,n);assert.equal(q.totals.compileShader.count,2);
'''
        subprocess.run(['node','-e',js],check=True,capture_output=True,text=True)

if __name__=='__main__':unittest.main()
