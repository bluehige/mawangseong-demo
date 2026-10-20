"""Scene-based Gemini dialogue pilot. Artifacts and credentials never share a file.

inventory -> measure -> rewrite -> validate -> apply -> report
Only `apply` writes game data; `rewrite` always starts from the frozen inventory.
The full-project rewrite is deliberately not exposed by this pilot command.
"""
from __future__ import annotations

import argparse
from collections import Counter, defaultdict
import csv
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import time
import urllib.request
import urllib.error

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "tmp/v131_text"
DOC = ROOT / "docs/handoff"
MODEL = "models/gemini-4-argon"
LANGS = ("ko", "en", "zh_CN")
GLOSSARY = ROOT / "docs/design/v131/dialogue_glossary.json"
SNAPSHOT = DOC / "V131_DIALOGUE_PILOT_ORIGINALS_2026-10-20.json"
GAG_PATH = DOC / "V131_DIALOGUE_GAG_CANDIDATES_2026-10-20.json"
GAG_CHECKS = DOC / "V131_DIALOGUE_GAG_CHECKS_2026-10-20.json"
COMEDY = ROOT / "docs/design/v131/character_comedy.md"
FIRST_PASS = "82364ab461d4ef2129da323fd7de1a454c711518"
GAG_SELECTION = {
    "STORY_D01_MANAGEMENT_ENTRY": tuple(range(1, 9)),
    "STORY_D02_MANAGEMENT_ENTRY": tuple(range(3, 9)),
    "V130R_JOIN_RIVER_FROG": (1, 4, 5, 6, 7, 8),
}
GAG_LOCALIZED = {
    "STORY_D01_MANAGEMENT_ENTRY_002", "STORY_D01_MANAGEMENT_ENTRY_005",
    "STORY_D02_MANAGEMENT_ENTRY_006", "V130R_JOIN_RIVER_FROG_004",
    "V130R_JOIN_RIVER_FROG_008",
}
TOKENS = re.compile(r"\{\{[^{}]+\}\}|\{[^{}]+\}|%(?:\d+\$)?[-+0 #]*(?:\d+|\*)?(?:\.(?:\d+|\*))?[hlL]?[diuoxXfFeEgGcs%]|\[[^\]\n]+\]|<[^>\n]+>|\\[ntr]")
PILOT_SCENES = {
    "STORY_D01_MANAGEMENT_ENTRY", "STORY_D01_PRECOMBAT",
    "STORY_D01_RESULT_WIN", "STORY_D01_RESULT_LOSS",
    "STORY_D02_MANAGEMENT_ENTRY", "V130R_JOIN_RIVER_FROG",
    "START_PROLOGUE", "START_NAME_TALK", "START_NAME_CONFIRM",
}
RULES = """You are a native Korean, English and Simplified Chinese game dialogue editor.
Rewrite only the requested keys and output one JSON object: key -> string.
Use easy everyday words, natural spoken language, and the supplied character voices.
Avoid translationese, AI-sounding exposition, excessive modifiers, English-shaped Korean,
and Korean explanatory endings like '~하는 것이다'. Keep speech levels and forms of address.
Keep ALL meaning, story facts, amounts, instructions, choices and their consequences.
Keep character/facility/monster names EXACTLY as in each language's immutable glossary.
Preserve every placeholder, variable, printf token, BBCode/HTML tag, escape and newline.
Each language must satisfy BOTH codepoint count <= its own original and actual font
display width <= its own original. Do not add manual newlines, padding, or font tricks.
Each supplied width is shaped with the actual bundled game font, not estimated by letters.
Aim for a little spare width; English W is wider than i. Never omit a fact just to fit.
English and Chinese are independent native-language rewrites of THEIR originals, NOT
translations of the new Korean. Meanings must stay aligned across all three languages.
Keep existing jokes. Add a small joke only if it fits the character and preserves facts;
do not force jokes, memes, extra lore or new names. Context lines are read-only.
Return the original when no safe improvement fits. No commentary or markdown fences.
"""


def read(path):
    return json.loads(Path(path).read_text(encoding="utf-8-sig"))


def write(path, value):
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def pointer_get(value, pointer):
    for part in pointer.strip("/").split("/"):
        part = part.replace("~1", "/").replace("~0", "~")
        value = value[int(part)] if isinstance(value, list) else value[part]
    return value


def pointer_set(value, pointer, text):
    parent, _, key = pointer.rpartition("/")
    target = pointer_get(value, parent) if parent else value
    key = key.replace("~1", "/").replace("~0", "~")
    target[int(key) if isinstance(target, list) else key] = text


def replace_json_strings(raw, replacements):
    """Keep authored whitespace; reject ambiguous literal matches instead of guessing."""
    spans=[]
    for old,new in replacements:
        if old==new:continue
        literal=json.dumps(old,ensure_ascii=False)
        assert raw.count(literal)==1, "Ambiguous JSON string replacement"
        start=raw.index(literal)
        spans.append((start,start+len(literal),json.dumps(new,ensure_ascii=False)))
    for start,end,new in sorted(spans,reverse=True):raw=raw[:start]+new+raw[end:]
    return raw


def escaped(key):
    return str(key).replace("~", "~0").replace("/", "~1")


def identity(row):
    return row["source"] + "|" + row["pointer"] + "|" + row["locale"]


def inventory():
    # Reuse 0121b's source walker, and add explicit translation catalogs/book records
    # that its runtime-resolving walker intentionally does not enumerate separately.
    from run_dialogue_overflow import prepare, OUT as LEGACY_OUT
    OUT.mkdir(parents=True, exist_ok=True)
    prepare()
    rows = read(LEGACY_OUT / "corpus.json")
    normalized = []
    for row in rows:
        row = dict(row)
        row["locale"] = row.get("locale") or "ko"
        row["locale"] = "zh_CN" if row["locale"].lower() == "zh_cn" else row["locale"]
        row.update(scene="", speaker="", kind="runtime_candidate")
        if row["key"] == "text_key":
            row["kind"] = "localization_reference"
        normalized.append(row)
    rows = normalized
    catalogs=[p for p in (ROOT/"data").rglob("*.json") if "localization" in p.as_posix()]
    for path in sorted(catalogs):
        data = read(path)
        inferred = "zh_CN" if "zh_cn" in path.name else "en" if "_en" in path.name else "ko"

        def walk(value, pointer="", locale=inferred, inherited_id=""):
            if isinstance(value, dict):
                inherited_id=str(value.get("id",inherited_id))
                for k, v in value.items():
                    if k in ("schema_version", "locale"): continue
                    walk(v, pointer + "/" + escaped(k), k if k in LANGS else locale,inherited_id)
            elif isinstance(value, list):
                for i, v in enumerate(value): walk(v, pointer + "/" + str(i), locale,inherited_id)
            elif isinstance(value, str) and value.strip() and not value.startswith("res://"):
                key=pointer.rsplit("/",1)[-1]
                technical=key in {"id","speaker_id","portrait_emotion","seed_scene_id","monster_id","kind","scope","status","trigger","repeat_policy","name_table_ref","portrait_key","emotion_direction"}
                rows.append(dict(source=path.relative_to(ROOT).as_posix(), pointer=pointer,
                    text=value, key=key, id=inherited_id or key,
                    locale=locale, scene="", speaker="", kind="metadata" if technical else "transcript_mirror" if key=="line" else "localization"))
        walk(data)
    # Inline UI translations use the Korean source itself as their lookup key.
    for row in list(rows):
        if row["source"].startswith("data/localization/ui_") or (
                "localization_" in row["source"] and row["pointer"].startswith(("/messages/","/supplemental_messages/"))):
            key = row["pointer"].split("/", 2)[-1].replace("~1", "/").replace("~0", "~")
            rows.append(dict(row, text=key, locale="ko", kind="source_lookup_key"))
    for path in sorted((ROOT / "data/story/source").glob("*.md")):
        for number, line in enumerate(path.read_text(encoding="utf-8-sig").splitlines(), 1):
            if line.strip() and not line.startswith(("#", "---", "```")):
                rows.append(dict(source=path.relative_to(ROOT).as_posix(), pointer="line:"+str(number),
                    text=line, key="book", id="", locale="ko", scene="", speaker="", kind="historical_book"))
    # Attach true scene/speaker context to all authored cue records, including
    # nested translated V130R documents. Never infer a speaker from prose.
    contexts = {}
    for path in sorted((ROOT / "data").rglob("*.json")):
        if not ("story" in path.as_posix() or path.name == "onboarding_flow_dialogue_v0.4.json"): continue
        def cues(value, scene=""):
            if isinstance(value, dict):
                current = value.get("id", scene) if "cues" in value else scene
                if "speaker_id" in value and "id" in value:
                    contexts[value["id"]] = (current, value.get("speaker_id", ""))
                for child in value.values(): cues(child, current)
            elif isinstance(value, list):
                for child in value: cues(child, scene)
        cues(read(path))
    dedup = {}
    for row in rows:
        row["scene"], row["speaker"] = contexts.get(row["id"], ("", ""))
        row["chars"] = len(row["text"])
        row["uid"] = identity(row)
        dedup[row["uid"]] = row
    rows = list(dedup.values())
    # Explicit, reviewable pilot; all remaining inventory records are read-only.
    pilot = []
    for day in (1, 2):
        source = f"data/story/v122_main/day_{day:02d}.json"
        for si, scene in enumerate(read(ROOT / source)["scenes"]):
            if scene["id"] not in PILOT_SCENES: continue
            for ci, cue in enumerate(scene["cues"]):
                for lang in LANGS:
                    langfile = "en" if lang == "en" else "zh_cn"
                    path = source if lang == "ko" else f"data/localization/story_{langfile}.json"
                    pointer = f"/scenes/{si}/cues/{ci}/text_ko" if lang == "ko" else "/cues/"+cue["id"]
                    pilot.append(dict(source=path, pointer=pointer, text=pointer_get(read(ROOT/path),pointer),
                        key="text_ko" if lang == "ko" else "text", id=cue["id"], locale=lang,
                        scene=scene["id"], speaker=cue["speaker_id"], kind="pilot"))
    doc = read(ROOT / "data/v130r/story/join_scenes.json")
    si = next(i for i,s in enumerate(doc["scenes"]) if s["id"] == "V130R_JOIN_RIVER_FROG")
    for ci, cue in enumerate(doc["scenes"][si]["cues"]):
        for lang in LANGS:
            langfile = "en" if lang == "en" else "zh_cn"
            path = "data/v130r/story/join_scenes.json" if lang == "ko" else f"data/v130r/story/localization_story_{langfile}.json"
            pointer = ("" if lang == "ko" else "/documents/join_scenes.json")+f"/scenes/{si}/cues/{ci}/text"
            pilot.append(dict(source=path, pointer=pointer,text=pointer_get(read(ROOT/path),pointer),
                key="text",id=cue["id"],locale=lang,scene="V130R_JOIN_RIVER_FROG",speaker=cue["speaker_id"],kind="pilot"))
    start = read(ROOT / "data/v130r/start_flow.json")
    for lang in LANGS:
        for key in ("prologue", "name_talk", "name_confirm"):
            values = start[lang][key] if isinstance(start[lang][key], list) else [start[lang][key]]
            for i, value in enumerate(values):
                pointer=f"/{lang}/{key}"+(f"/{i}" if isinstance(start[lang][key],list) else "")
                pilot.append(dict(source="data/v130r/start_flow.json",pointer=pointer,text=value,
                    key=key,id=f"START_{key.upper()}_{i:03d}",locale=lang,scene="START_"+key.upper(),
                    speaker="NARRATOR" if key=="prologue" else "CHR_BATI",kind="pilot"))
    for row in pilot:
        row["uid"] = identity(row); row["chars"] = len(row["text"])
        row["output_key"] = row["id"]+"::"+row["locale"]
        dedup[row["uid"]] = row
    rows = list(dedup.values())
    write(OUT / "inventory.json", rows)
    write(OUT / "pilot.json", pilot)
    if SNAPSHOT.exists():
        assert read(SNAPSHOT) == pilot, "Frozen originals differ; restore or use a new pilot"
    else: write(SNAPSHOT, pilot)
    terms = {lang:set() for lang in LANGS}
    for path in (ROOT/"data").rglob("*.json"):
        if not any(s in path.name for s in ("character", "monster", "building", "facilit", "room", "speaker_registry")): continue
        def names(value):
            if isinstance(value,dict):
                for key,v in value.items():
                    if key in ("display_name", "label", "name_ko") and isinstance(v,str) and 1<len(v)<42:
                        terms["ko"].add(v)
                    for lang,suffix in (("en","en"),("zh_CN","zh_cn")):
                        if key in ("name_"+suffix,"display_name_"+suffix) and isinstance(v,str): terms[lang].add(v)
                    names(v)
            elif isinstance(value,list):
                for child in value: names(child)
        names(read(path))
    for lang, suffix in (("en","en"),("zh_CN","zh_cn")):
        cat=read(ROOT/f"data/localization/story_{suffix}.json")
        terms["ko"].update(cat.get("speaker_labels",{}))
        terms[lang].update(cat.get("speaker_labels",{}).values())
        for p in (ROOT/"data/v130r").glob("localization_*.json"):
            if suffix not in p.name: continue
            cat2=read(p)
            def pairs(v):
                if isinstance(v,dict):
                    for k,w in v.items():
                        if k in terms["ko"] and isinstance(w,str):terms[lang].add(w)
                        else:pairs(w)
            pairs(cat2)
        ui=read(ROOT/f"data/localization/ui_{suffix}.json")
        for section in ("messages","supplemental_messages"):
            for k,v in ui.get(section,{}).items():
                if k in terms["ko"] and isinstance(v,str): terms[lang].add(v)
    # Shared facilities used in the pilot and tutorial, with existing catalog names.
    for lang in LANGS:
        for key in ("throne","entrance","vault","bati"):
            terms[lang].add(start[lang][key])
    registry=read(ROOT/"data/v130r/story/speaker_registry.json")
    for speaker in registry["speakers"].values():
        for lang,name in speaker.get("localized_labels",{}).items():
            if lang in terms:terms[lang].add(name)
    voices = {
        "CHR_DARKLORD_PLAYER":"허세를 부리지만 쉽게 당황하는 신입. 짧은 반말·명령형. 부하에게 위엄을 지키려 애쓴다.",
        "CHR_BATI":"마왕님 존칭과 정중한 존댓말. 사실을 건조하게 짚는 짧은 받아치기. 허세 없이 실무적.",
        "CHR_GOLDIN":"마왕님 존칭·존댓말. 예산/돈/장부로 모든 일을 계산하는 해골 회계 담당.",
        "CHR_THIEF_NIA":"장난스럽고 능청스러운 도둑. 짧은 반말. 도둑질을 점검·업무처럼 포장한다.",
        "CHR_PONGDANG":"차분하고 고집 센 개구리. ~인데요/~하죠 존댓말. 연못 소유권과 세입자 농담.",
        "NARRATOR":"쉽고 짧은 서술. 등장인물을 놀리되 새 설정이나 정보를 추가하지 않는다.",
        "CHR_PUDDING":"푸딩이라고 자신을 부르는 단순하고 짧은 말. 식욕·말랑한 몸 개그. 기존 존댓말 유지.",
        "CHR_GOB":"행동부터 튀는 짧고 성급한 말. 손버릇·실수 개그. 원문의 존대·반말 수준 유지.",
        "CHR_PYNN":"자신감 있는 공연자 같은 말투. 불·연출 자랑. 원문의 존대·반말 수준 유지.",
    }
    for row in pilot:
        voices.setdefault(row["speaker"],"기존 장면의 어미·존대·호칭과 성격을 그대로 따른다.")
    write(GLOSSARY, {"immutable_terms":{l:sorted(v) for l,v in terms.items()},"voices":voices,
        "sources":["data/characters.json","data/v130r/characters_new.json","data/v130r/story/speaker_registry.json","data/localization/story_*.json","data/localization/ui_*.json","data/v130r/start_flow.json","참고자료/01_story_character_sheets_v0.3.md:143,228,394,440,522"],
        "policy":"Names, facilities and monster names are immutable. Preserve occurrences per original; no new proper names.",
        "address":"마왕님 / My lord / 魔王大人 등 각 원문의 호칭·존대 수준 유지; 플레이어 이름 변수 불변"})
    print(json.dumps({"inventory":len(rows),"pilot":len(pilot),"pilot_scenes":len(PILOT_SCENES)},ensure_ascii=False))


def api(path, payload=None):
    key = os.environ.get("GEMINI_API_KEY")
    if not key: raise SystemExit("GEMINI_키_등록.bat 실행 필요")
    request = urllib.request.Request("https://generativelanguage.googleapis.com/v1beta/"+path,
        data=None if payload is None else json.dumps(payload,ensure_ascii=False).encode("utf-8"),
        headers={"x-goog-api-key":key,"Content-Type":"application/json"})
    try:
        with urllib.request.urlopen(request,timeout=1200) as response:return json.load(response)
    except urllib.error.HTTPError as error:
        # Record only allowlisted error fields. Never persist headers or raw bodies.
        try:
            detail=json.loads(error.read()).get("error",{})
        except (ValueError,TypeError):
            detail={}
        message=str(detail.get("message","No JSON error.message returned"))
        message=message.replace(key,"[REDACTED]")
        message=re.sub(r"AIza[\w-]+", "[REDACTED]", message)
        record={"http_status":error.code,"status":str(detail.get("status","")),"message":message}
        records=read(OUT/"api_errors.json") if (OUT/"api_errors.json").exists() else []
        records.append(record);write(OUT/"api_errors.json",records)
        label="키 재등록 필요" if error.code in (401,403) else "API 요청 실패"
        raise SystemExit(label+"; "+json.dumps(record,ensure_ascii=False)) from None
    except Exception as error:
        # Do not stringify an exception: URLs, headers and proxy bodies may contain secrets.
        raise SystemExit("API 연결 실패; "+type(error).__name__) from None


def discover():
    models=[]; page=""
    while True:
        result=api("models?pageSize=1000"+("&pageToken="+page if page else ""))
        models.extend(result.get("models",[]));page=result.get("nextPageToken","")
        if not page:break
    selected=next((m for m in models if m["name"]==MODEL and "generateContent" in m.get("supportedGenerationMethods",[])),None)
    if selected is None:raise SystemExit("Requested Gemini 4 Argon model unavailable; no substitute model used")
    write(OUT/"model.json",{k:selected.get(k) for k in ("name","version","displayName","supportedGenerationMethods")})
    return selected


def static_errors(row, text, glossary):
    old=row["text"]; errors=[]
    if not isinstance(text,str) or not text.strip():return ["missing/non-string/blank"]
    if len(text)>len(old):errors.append(f"chars {len(text)}>{len(old)}")
    if TOKENS.findall(text)!=TOKENS.findall(old):errors.append("placeholders/tags/escapes changed")
    if text.count("\n")!=old.count("\n") or "\r" in text or "\t" in text:errors.append("newline/control rule")
    if text!=text.strip() and old==old.strip():errors.append("edge whitespace")
    if Counter(re.findall(r"\d+",text))!=Counter(re.findall(r"\d+",old)):errors.append("numbers changed")
    for term in glossary["immutable_terms"][row["locale"]]:
        if old.count(term)!=text.count(term):errors.append("immutable term: "+term)
    return errors


def measure(mode="inventory"):
    from run_v131_ui_feedback import engine
    probe=ROOT/"tools/tests/DialogueRewriteMeasure.tscn"
    env=os.environ.copy()
    for key in ("APPDATA","LOCALAPPDATA"):
        env[key]=str(OUT/"profiles"/"measure"/key);Path(env[key]).mkdir(parents=True,exist_ok=True)
    env["MAWANG_DISABLE_STEAM"]="1"
    with (OUT/("measure-"+mode+".log")).open("w",encoding="utf-8") as log:
        result=subprocess.run([engine(),"--headless","--path",str(ROOT),"--audio-driver","Dummy",str(probe),"--","--rewrite-mode="+mode],cwd=ROOT,env=env,stdout=log,stderr=subprocess.STDOUT)
    content=(OUT/("measure-"+mode+".log")).read_text(encoding="utf-8",errors="replace")
    if result.returncode or any(t in content for t in ("SCRIPT ERROR","Parse Error","ERROR:")):
        raise SystemExit("Font measurement failed; see isolated log")
    print(content.splitlines()[-1],flush=True)


def rewrite():
    model=discover();pilot=read(OUT/"pilot.json");glossary=read(GLOSSARY)
    widths=read(OUT/"inventory_metrics.json")
    by_scene=defaultdict(list)
    for row in pilot:by_scene[row["scene"]].append(row)
    candidates={}; usage=[]; history=[]
    for scene,rows in by_scene.items():
        pending=list(rows)
        previous={}
        for attempt in range(3):
            if not pending:break
            keys=[r["output_key"] for r in pending]
            context={"scene":scene,"rules":RULES,"glossary":glossary,"full_scene":rows,
                "before_after_context":neighbor_context(scene),
                "requested":[dict(r,char_limit=len(r["text"]),width_limits=widths[r["uid"]]) for r in pending],
                "retry_feedback":previous}
            schema={"type":"object","properties":{k:{"type":"string"} for k in keys},"required":keys,"additionalProperties":False}
            payload={"contents":[{"role":"user","parts":[{"text":json.dumps(context,ensure_ascii=False)}]}],
                "generationConfig":{"responseMimeType":"application/json","responseJsonSchema":schema,
                    "maxOutputTokens":32768,"thinkingConfig":{"thinkingLevel":"medium"}}}
            started=time.monotonic();response=api(MODEL+":generateContent",payload)
            usage.append(dict(scene=scene,attempt=attempt,seconds=round(time.monotonic()-started,3),
                modelVersion=response.get("modelVersion"),usage=response.get("usageMetadata",{})))
            write(OUT/"usage.json",usage)
            parts=response.get("candidates",[{}])[0].get("content",{}).get("parts",[])
            raw="".join(p.get("text","") for p in parts if not p.get("thought",False))
            try:result=json.loads(raw)
            except (ValueError,TypeError):
                raise SystemExit("API returned invalid JSON; stopped") from None
            if not isinstance(result,dict) or set(result)!=set(keys):
                raise SystemExit("API JSON keys differ; stopped")
            candidates.update(result)
            write(OUT/"candidates.json",candidates)
            measure("candidates")
            metrics=read(OUT/"candidate_metrics.json");remaining=[];previous={}
            for row in pending:
                key=row["output_key"];text=result[key];errors=static_errors(row,text,glossary)
                for route,m in metrics[row["uid"]].items():
                    limit=widths[row["uid"]][route]["width"]
                    if m["width"]>limit+0.001:errors.append(f"{route} width {m['width']}>{limit}")
                history.append(dict(key=key,attempt=attempt,errors=errors,candidate=text))
                if errors:
                    remaining.append(row);previous[key]={"rejected":text,"errors":errors}
            pending=remaining
            write(OUT/"attempts.json",history)
            print(f"SCENE {scene} attempt={attempt} requested={len(keys)} rejected={len(pending)}",flush=True)
        for row in pending:candidates[row["output_key"]]=row["text"]
        write(OUT/"candidates.json",candidates)
    measure("candidates")
    write(OUT/"rewrite_result.json",{"model":model,"fallbacks":[r["key"] for r in history if r["attempt"]==2 and r["errors"]],"requests":len(usage)})


def neighbor_context(scene):
    result=[]
    sources=list((ROOT/"data/story/v122_main").glob("day_*.json"))
    sources.extend(ROOT/"data/v130r/story"/name for name in ("join_scenes.json","bond_scenes.json","duo_scenes.json","day_overlays.json"))
    for p in sorted(sources):
        scenes=read(p).get("scenes",[])
        for i,s in enumerate(scenes):
            if s["id"]==scene:
                for other in scenes[max(0,i-1):i+2]:
                    result.append(other)
    if scene.startswith("START_"):result.append(read(ROOT/"data/v130r/start_flow.json"))
    return result


def validate():
    glossary=read(GLOSSARY);candidates=read(OUT/"candidates.json")
    before=read(OUT/"inventory_metrics.json");after=read(OUT/"candidate_metrics.json")
    errors=[];changed=0
    pilot=read(OUT/"pilot.json")
    expected={r["output_key"] for r in pilot}
    if set(candidates)!=expected:errors.append({"keys":"candidate key set differs"})
    for row in pilot:
        text=candidates.get(row["output_key"]);issues=static_errors(row,text,glossary)
        if isinstance(text,str):
            changed+=int(text!=row["text"])
            for route,m in after[row["uid"]].items():
                if m["width"]>before[row["uid"]][route]["width"]+0.001:issues.append("display width: "+route)
        if issues:errors.append({"key":row["output_key"],"errors":issues})
    result={"total":len(pilot),"changed":changed,"errors":errors}
    write(OUT/"validation.json",result);print(json.dumps(result,ensure_ascii=False))
    if errors:raise SystemExit(1)


def review():
    """Independent semantic/joke pass by the same requested Gemini model.

    Model review is supporting evidence, not proof of native-reader preference.
    A semantic rejection falls back to the original; it never expands retries.
    """
    pilot=read(OUT/"pilot.json");candidates=read(OUT/"candidates.json")
    item_schema={"type":"object","properties":{
        "key":{"type":"string"},
        "meaning_preserved":{"type":"boolean"},"joke_added":{"type":"boolean"},
        "reason":{"type":"string"}},"required":["key","meaning_preserved","joke_added","reason"],"additionalProperties":False}
    expected={r["output_key"] for r in pilot}
    prompt={"task":"Review these game dialogue rewrites against originals, in scene order. Do not rewrite. Check every fact, intent, instruction, choice outcome, character voice, honorific level and native phrasing. Allow removal of broken redundant wording (e.g. 더 지금), but reject omitted actual information. Judge each language against its own original, while checking cross-language story alignment. Set meaning_preserved=false for a changed line with a real loss or new fact. joke_added=true only for a NEW comic beat, not an existing joke made smoother. Give a short Korean reason, max 25 characters. Natural unchanged originals are acceptable. Return an object with a lines array: exactly one item per output_key, using that output_key as key.",
        "glossary":read(GLOSSARY),"scene_context":{s:neighbor_context(s) for s in sorted({r["scene"] for r in pilot})},
        "lines":[dict(r,revised=candidates[r["output_key"]]) for r in pilot]}
    payload={"contents":[{"role":"user","parts":[{"text":json.dumps(prompt,ensure_ascii=False)}]}],
        "generationConfig":{"responseMimeType":"application/json","responseJsonSchema":{"type":"object","properties":{"lines":{"type":"array","items":item_schema}},"required":["lines"],"additionalProperties":False},"maxOutputTokens":32768,"thinkingConfig":{"thinkingLevel":"medium"}}}
    started=time.monotonic();response=api(MODEL+":generateContent",payload)
    usage=read(OUT/"usage.json")
    usage.append({"scene":"SEMANTIC_REVIEW","attempt":0,"seconds":round(time.monotonic()-started,3),"modelVersion":response.get("modelVersion"),"usage":response.get("usageMetadata",{})})
    write(OUT/"usage.json",usage)
    try:
        parts=response["candidates"][0]["content"]["parts"]
        entries=json.loads("".join(p.get("text","") for p in parts if not p.get("thought",False)))["lines"]
        result={entry["key"]:{k:v for k,v in entry.items() if k!="key"} for entry in entries}
        assert len(entries)==len(expected) and set(result)==expected
        assert all(type(v["meaning_preserved"]) is bool and type(v["joke_added"]) is bool and isinstance(v["reason"],str) for v in result.values())
    except (KeyError,IndexError,ValueError,AssertionError,TypeError):
        raise SystemExit("Semantic review response invalid; candidates were not applied") from None
    fallback=[]
    for row in pilot:
        key=row["output_key"]
        if result[key]["meaning_preserved"] is not True:
            candidates[key]=row["text"];fallback.append(key)
    write(OUT/"semantic_review.json",result)
    write(OUT/"candidates.json",candidates)
    write(OUT/"semantic_fallbacks.json",fallback)
    measure("candidates");validate()
    write(OUT/"reviewed_candidates.json",candidates)
    print("SEMANTIC_REVIEW fallbacks="+str(len(fallback)),flush=True)


def apply(restore=False):
    if not restore:
        validate()
        reviewed=read(OUT/"semantic_review.json")
        current=read(OUT/"candidates.json")
        assert current==read(OUT/"reviewed_candidates.json"), "Candidates changed after semantic review"
        for row in read(SNAPSHOT):
            if current[row["output_key"]]!=row["text"]:
                assert reviewed[row["output_key"]]["meaning_preserved"] is True, "Unreviewed rewrite cannot be applied"
    pilot=read(SNAPSHOT);candidates={} if restore else read(OUT/"candidates.json")
    files={};originals={};replacements=defaultdict(list)
    for row in pilot:
        path=ROOT/row["source"]
        if path not in files:
            originals[path]=path.read_text(encoding="utf-8-sig")
            files[path]=read(path)
        old=pointer_get(files[path],row["pointer"])
        new=row["text"] if restore else candidates[row["output_key"]]
        assert old in (row["text"],candidates.get(row["output_key"],old)), "Source changed since inventory"
        pointer_set(files[path],row["pointer"],new)
        replacements[path].append((old,new))
        # V130R has an authored transcript mirror. Keep its speaker/emotion prefix.
        if row["source"].startswith("data/v130r/story/"):
            parent=row["pointer"].rsplit("/",1)[0];cue=pointer_get(files[path],parent)
            if "line" in cue:
                old_line=cue["line"];cue["line"]=old_line.split(": ",1)[0]+": "+new
                replacements[path].append((old_line,cue["line"]))
    for path,value in files.items():
        raw=replace_json_strings(originals[path],replacements[path])
        assert json.loads(raw)==value, "Literal edit differs from requested JSON pointers"
        path.write_text(raw,encoding="utf-8")
    print("RESTORED" if restore else "APPLIED",len(files),"files")


def export_inventory():
    rows=read(OUT/"inventory.json");metrics=read(OUT/"inventory_metrics.json")
    path=DOC/"V131_DIALOGUE_INVENTORY_2026-10-20.csv"
    columns=["uid","source","pointer","id","scene","speaker","locale","kind","chars","text","profile_widths_px"]
    profiles={}
    with path.open("w",encoding="utf-8-sig",newline="") as stream:
        writer=csv.DictWriter(stream,fieldnames=columns);writer.writeheader()
        for row in rows:
            widths={}
            for route,values in metrics[row["uid"]].items():
                profile_id=row["locale"]+"|"+route
                profiles[profile_id]={k:v for k,v in values.items() if k!="width"}
                widths[profile_id]=values["width"]
            writer.writerow({**{k:row.get(k,"") for k in columns[:-1]},"profile_widths_px":json.dumps(widths,ensure_ascii=False,separators=(",",":"))})
    write(DOC/"V131_DIALOGUE_BOXES_2026-10-20.json",profiles)
    print("EXPORTED",len(rows),"inventory rows")


def verify():
    candidates=read(OUT/"candidates.json")
    for row in read(SNAPSHOT):
        assert pointer_get(read(ROOT/row["source"]),row["pointer"])==candidates[row["output_key"]], "Applied source differs: "+row["output_key"]
    measure("final")


def gag_rows():
    """Read the committed originals and first pass; never re-inventory applied text."""
    rows = []
    sources = {}
    for row in read(SNAPSHOT):
        numbers = GAG_SELECTION.get(row["scene"], ())
        if int(row["id"].rsplit("_", 1)[-1]) not in numbers:
            continue
        if row["locale"] != "ko" and row["id"] not in GAG_LOCALIZED:
            continue
        source = row["source"]
        if source not in sources:
            sources[source] = json.loads(subprocess.check_output(
                ["git", "show", FIRST_PASS+":"+source], cwd=ROOT).decode("utf-8-sig"))
        rows.append(dict(row, first_pass=pointer_get(sources[source], row["pointer"])))
    assert Counter(r["locale"] for r in rows) == {"ko": 20, "en": 5, "zh_CN": 5}
    return rows


def gag_widths(text, locale):
    """Offline font comparison, deliberately separate from Godot/UI measurement.

    BASIC FreeType layout is available without RAQM. Test both its string width
    and the sum of individual hinted advances, at every integer size 18..46.
    Neither is claimed to reproduce Godot shaping or wrapping.
    """
    from functools import lru_cache
    from PIL import ImageFont

    # Keep the font cache between calls without making Pillow a legacy dependency.
    if not hasattr(gag_widths, "fonts"):
        gag_widths.fonts = lru_cache(maxsize=58)(
            lambda filename, size: ImageFont.truetype(str(ROOT/"assets/fonts"/filename), size,
                layout_engine=ImageFont.Layout.BASIC))
    filename = "NotoSansCJKkr-Regular.otf" if locale == "zh_CN" else "NEXON_Maplestory_Light.otf"
    values = {}
    for size in range(18, 47):
        font = gag_widths.fonts(filename, size)
        lines = text.split("\n")
        values[size] = max(max(font.getlength(line), sum(font.getlength(c) for c in line)) for line in lines)
    return values


def gag_issues(row, entry, glossary):
    from fontTools.ttLib import TTFont

    # BASIC layout has no runtime fallback chain. Never accept a missing-glyph
    # box as a deceptively narrow new punctuation mark or character.
    if not hasattr(gag_issues, "coverage"):
        gag_issues.coverage = {}
    locale = row["locale"]
    if locale not in gag_issues.coverage:
        filename = "NotoSansCJKkr-Regular.otf" if locale == "zh_CN" else "NEXON_Maplestory_Light.otf"
        with TTFont(ROOT/"assets/fonts"/filename) as font:
            gag_issues.coverage[locale] = set(font.getBestCmap())
    issues = []
    variants = ("A", "B") if row["locale"] == "ko" else ("B",)
    before = gag_widths(row["text"], row["locale"])
    for variant in variants:
        text = entry.get(variant)
        errors = static_errors(row, text, glossary)
        if isinstance(text, str) and text.strip():
            if any(ord(c) not in gag_issues.coverage[locale] for c in text if c != "\n"):
                errors.append("unsupported glyph in offline font; runtime fallback not measured")
            if text in (row["text"], row["first_pass"]):
                errors.append("unchanged original/first pass is not a comedy rewrite")
            after = gag_widths(text, row["locale"])
            failures = [size for size in before if after[size] > before[size]+0.001]
            if failures:
                errors.append("offline font width exceeds original at sizes "+str(failures))
        if not isinstance(entry.get("beat_"+variant), str) or not entry["beat_"+variant].strip():
            errors.append("missing intentional comic beat")
        if errors:
            issues.append({"variant": variant, "errors": errors})
    if row["locale"] == "ko" and entry.get("A") == entry.get("B"):
        issues.append({"variant": "B", "errors": ["A/B must differ"]})
    return issues


def gag_generate():
    """Generate only a review artifact. No measure(), apply() or engine launch."""
    rows = gag_rows()
    glossary = read(GLOSSARY)
    by_scene = defaultdict(list)
    for row in rows:
        by_scene[row["scene"]].append(row)
    entries = {}
    usage = []
    item = {"type": "object", "properties": {name: {"type": "string"} for name in
        ("key", "A", "B", "beat_A", "beat_B")},
        "required": ["key", "A", "B", "beat_A", "beat_B"], "additionalProperties": False}
    schema = {"type": "object", "properties": {"lines": {"type": "array", "items": item}},
        "required": ["lines"], "additionalProperties": False}
    for scene, requested in by_scene.items():
        pending = requested
        feedback = []
        for attempt in range(4):
            if not pending:
                break
            prompt = {
                "task": "Write visibly funnier game dialogue, not a synonym polish. Return lines in requested key order. For Korean give A (moderate comedy) AND B (strong comedy), each with a short Korean description of its intentional NEW or substantially rebuilt comic beat. B must audibly land harder than A. Every scene must build a setup, a deadpan response and a payoff using at least two of: boast/reality, literal misreading, callback, last-word reversal. Preserve all story facts, speaker intent, relationships, quantities, names, choice meanings and honorific levels. Compress setup to make room for a punchline; each line must carry BOTH information and the comic turn. No report-like exposition, padding, font tricks, memes, or newly asserted lore/obligations. Mere punctuation, ending or synonym changes are unacceptable. For en/zh_CN give only B and beat_B (A/beat_A empty), using native English comic understatement/short reversals and natural Chinese conversational parallelism/retorts. Do not translate Korean puns. Keep meaning aligned. Each variant's codepoint count AND bundled-font width must not exceed ITS OWN original. Aim for 10-15 percent spare width where possible, but never delete facts. Existing originals are already comic; raise the surprise, do not recycle them unchanged.",
                "model": MODEL,
                "character_comedy": COMEDY.read_text(encoding="utf-8"),
                "glossary": glossary,
                "full_scene_originals": [r for r in read(SNAPSHOT) if r["scene"] == scene],
                "requested": [dict(r, char_limit=len(r["text"])) for r in pending],
                "accepted_scene_lines": list(entries.values()),
                "retry_feedback": feedback,
            }
            started = time.monotonic()
            response = api(MODEL+":generateContent", {
                "contents": [{"role": "user", "parts": [{"text": json.dumps(prompt, ensure_ascii=False)}]}],
                "generationConfig": {"responseMimeType": "application/json", "responseJsonSchema": schema,
                    "maxOutputTokens": 16384, "thinkingConfig": {"thinkingLevel": "medium"}}})
            usage.append({"scene": scene, "attempt": attempt, "modelVersion": response.get("modelVersion"),
                "seconds": round(time.monotonic()-started, 3), "usage": response.get("usageMetadata", {})})
            write(OUT/"gag_usage.json", usage)
            parts = response.get("candidates", [{}])[0].get("content", {}).get("parts", [])
            result = json.loads("".join(p.get("text", "") for p in parts if not p.get("thought", False)))
            values = result["lines"]
            returned = {v["key"]: v for v in values}
            assert len(values) == len(pending) and set(returned) == {r["output_key"] for r in pending}, "Gag keys differ"
            feedback = []
            remaining = []
            for row in pending:
                entry = returned[row["output_key"]]
                issues = gag_issues(row, entry, glossary)
                if issues:
                    remaining.append(row)
                    feedback.append({"key": row["output_key"], "rejected": entry, "issues": issues})
                else:
                    entries[row["output_key"]] = entry
            write(OUT/"gag_rejected.json", feedback)
            write(OUT/"gag_generated.json", entries)
            print(f"GAG {scene} attempt={attempt} requested={len(pending)} rejected={len(remaining)}", flush=True)
            pending = remaining
        if pending:
            raise SystemExit("Unresolved gag constraints; inspect tmp/v131_text/gag_rejected.json. No original fallback and no game apply.")
    write(GAG_PATH, {"model": MODEL, "first_pass_commit": FIRST_PASS,
        "originals": SNAPSHOT.relative_to(ROOT).as_posix(), "game_applied": False,
        "lines": [dict(row, **{k: v for k, v in entries[row["output_key"]].items() if k != "key"}) for row in rows]})
    gag_check()


def gag_check():
    rows = gag_rows()
    doc = read(GAG_PATH)
    entries = {r["output_key"]: r for r in doc["lines"]}
    assert len(doc["lines"]) == len(rows) and set(entries) == {r["output_key"] for r in rows}, "Gag key set differs"
    glossary = read(GLOSSARY)
    errors = []
    measurements = []
    for row in rows:
        entry = entries[row["output_key"]]
        assert all(entry[k] == v for k, v in row.items()), "Gag original/first-pass metadata altered"
        issues = gag_issues(row, entry, glossary)
        if issues:
            errors.append({"key": row["output_key"], "issues": issues})
        before = gag_widths(row["text"], row["locale"])
        for variant in (("A", "B") if row["locale"] == "ko" else ("B",)):
            after = gag_widths(entry[variant], row["locale"])
            measurements.append({"key": row["output_key"], "variant": variant,
                "chars": [len(row["text"]), len(entry[variant])],
                "width_px_40": [before[40], after[40]],
                "max_width_ratio_18_to_46": round(max(after[s]/before[s] for s in before), 6)})
    result = {"model": doc["model"], "first_pass_commit": FIRST_PASS, "korean_lines": 20,
        "english_B": 5, "chinese_B": 5, "variants": len(measurements),
        "font_sizes": list(range(18, 47)), "font_width_comparisons": len(measurements)*29,
        "measurement": "Offline Pillow/FreeType BASIC, max(string advance, sum glyph advances). Bundled UIFont fonts. Godot shaping/wrapping and UI NOT_RUN.",
        "errors": errors, "measurements": measurements}
    write(GAG_CHECKS, result)
    print(json.dumps({k: v for k, v in result.items() if k != "measurements"}, ensure_ascii=False))
    if errors:
        raise SystemExit(1)


def gag_localize():
    """Adapt the edited B beats to native-language jokes, with original limits."""
    doc = read(GAG_PATH)
    pending = [r for r in doc["lines"] if r["locale"] != "ko"]
    ko = {r["id"]: r for r in doc["lines"] if r["locale"] == "ko"}
    glossary = read(GLOSSARY)
    feedback = []
    accepted = {}
    item = {"type": "object", "properties": {k: {"type": "string"} for k in ("key", "B", "beat_B")},
        "required": ["key", "B", "beat_B"], "additionalProperties": False}
    schema = {"type": "object", "properties": {"lines": {"type": "array", "items": item}},
        "required": ["lines"], "additionalProperties": False}
    usage = read(OUT/"gag_usage.json")
    for attempt in range(4):
        if not pending:
            break
        prompt = {"task": "The previous draft was too conservative: it merely rephrased existing jokes. Create a genuinely NEW punchline on EACH requested B line. Use the edited Korean as a comic concept reference, but independently write natural native English or Simplified Chinese from its OWN original. Preserve EVERY actual story fact, name, quantity, intent and polite register, and keep codepoint count AND font width <= original. No new lore, charges or obligations. Build a short setup and surprising ending in the same line. For first meeting, expose the lord's own trembling versus the kingdom; for buckets, ration cold sweat; for Nia, assign the lord the victim role; for bridge rent, make his labor/body the bank account; for cloak, finish with royal mop/service (self-contained, no missing waterproof setup). These are concepts, not required literal translations. Chinese must sound like spoken Chinese, not translated Korean. Return each key, B, and a brief Korean beat_B description. Do not fall back to the original or a synonym edit.",
            "characters": COMEDY.read_text(encoding="utf-8"), "glossary": glossary,
            "requested": [dict(r, korean_B=ko[r["id"]]["B"], char_limit=len(r["text"])) for r in pending],
            "feedback": feedback}
        started = time.monotonic()
        response = api(MODEL+":generateContent", {"contents": [{"role": "user", "parts": [{"text": json.dumps(prompt, ensure_ascii=False)}]}],
            "generationConfig": {"responseMimeType": "application/json", "responseJsonSchema": schema,
                "maxOutputTokens": 8192, "thinkingConfig": {"thinkingLevel": "medium"}}})
        usage.append({"scene": "GAG_NATIVE_B", "attempt": attempt, "modelVersion": response.get("modelVersion"),
            "seconds": round(time.monotonic()-started, 3), "usage": response.get("usageMetadata", {})})
        write(OUT/"gag_usage.json", usage)
        parts = response.get("candidates", [{}])[0].get("content", {}).get("parts", [])
        values = json.loads("".join(p.get("text", "") for p in parts if not p.get("thought", False)))["lines"]
        returned = {v["key"]: v for v in values}
        assert len(values) == len(pending) and set(returned) == {r["output_key"] for r in pending}, "Native B keys differ"
        feedback = []
        remaining = []
        for row in pending:
            entry = returned[row["output_key"]]
            issues = gag_issues(row, entry, glossary)
            if issues:
                remaining.append(row)
                feedback.append({"key": row["output_key"], "rejected": entry, "issues": issues})
            else:
                accepted[row["output_key"]] = entry
        write(OUT/"gag_native_draft.json", accepted)
        print(f"GAG_NATIVE attempt={attempt} requested={len(pending)} rejected={len(remaining)}", flush=True)
        pending = remaining
    if pending:
        write(OUT/"gag_native_rejected.json", feedback)
        raise SystemExit("Native B constraints unresolved; committed candidate artifact not overwritten")
    for row in doc["lines"]:
        if row["locale"] != "ko":
            row.update({k: v for k, v in accepted[row["output_key"]].items() if k != "key"})
            row["editorial_pass"] = "Gemini native B from edited comic concept; Codex review"
    write(GAG_PATH, doc)
    gag_check()


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("phase",choices=["inventory","measure","verify","rewrite","review","validate","apply","restore","export-inventory","models","gag-generate","gag-check","gag-localize"])
    phase=parser.parse_args().phase
    if phase=="measure":measure()
    elif phase=="verify":verify()
    elif phase=="models":print(json.dumps(discover(),ensure_ascii=False))
    elif phase=="apply":apply()
    elif phase=="restore":apply(True)
    elif phase=="export-inventory":export_inventory()
    elif phase=="gag-generate":gag_generate()
    elif phase=="gag-check":gag_check()
    elif phase=="gag-localize":gag_localize()
    else:globals()[phase]()


if __name__=="__main__":main()
