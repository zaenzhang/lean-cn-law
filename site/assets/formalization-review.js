(() => {
  "use strict";
  const data = JSON.parse(document.getElementById("formalization-data").textContent);
  const zh = document.documentElement.lang === "zh-CN";
  const t = (cn, en) => zh ? cn : en;
  const $ = id => document.getElementById(id);
  const el = (tag, text, parent) => {
    const out = document.createElement(tag);
    if (text != null) out.textContent = text;
    if (parent) parent.append(out);
    return out;
  };
  const allowed = node => {
    const mount = $("formalization-review");
    return !$("formalization-editor") || (node.isConnected && mount?.canReview?.());
  };
  const button = (label, parent, click) => {
    const out = el("button", label, parent);
    out.type = "button";
    out.addEventListener("click", event => { if (allowed(out)) click(event); });
    return out;
  };
  const blob = "https://github.com/lean-cn-law/lean-cn-law/blob/";
  const link = (text, path, parent) => {
    const out = el("a", text, parent);
    out.href = blob + data.sourceRef + "/" + path.split("/").map(encodeURIComponent).join("/");
    return out;
  };
  const models = $("model"), statute = $("statute"), select = $("provision");
  let objectView = "semantics";
  let selectedReview = null;
  const headerReview = $("cr-open-editor");
  const setReviewTarget = open => {
    selectedReview = open;
    if (headerReview) headerReview.setAttribute("aria-disabled", String(!open));
  };
  if (headerReview) {
    headerReview.querySelector("span").textContent = t("我的复核", "My review");
    headerReview.onclick = () => { if (allowed(headerReview)) selectedReview?.(); };
    $("cr-editor").setAttribute("aria-label", t("我的复核", "My review"));
  }
  function fields(parent) {
    const list = el("dl", null, parent);
    list.className = "cr-model-fields";
    return list;
  }
  function aiMark(parent, provenance = null) {
    const badge=el(provenance ? "a" : "span","AI",parent);
    badge.className="fr-ai-mark";
    badge.title=provenance
      ? t("此表达式由 AI 形式化，查看来源提交","This expression was formalized by AI; view the source commit")
      : t("Semantics 的 AI 形式化说明，不是法条原文","AI formalization commentary from Semantics, not statutory text");
    badge.setAttribute("aria-label",badge.title);
    if (provenance) badge.href="https://github.com/lean-cn-law/lean-cn-law/commit/"+provenance.commit;
  }
  function pair(parent, key, val = null, interpretation = false) {
    if (val === "") return;
    const row = el("div", null, parent);
    const label=el("dt", key, row);
    if (interpretation) aiMark(label);
    return el("dd", val, row);
  }
  function codeBlock(parent, text) {
    const pre=el("pre",null,parent);
    pre.className="fr-lean-code";
    el("code",text,pre);
  }
  function leanCaption(parent, label) {
    const caption=el("div",label,parent);
    caption.className="fr-lean-caption";
    return caption;
  }
  const displayUnknown=t("未登记","Not recorded");
  const fmtDay = day => day ? String(day).replace(/^(\d{4})(\d{2})(\d{2})$/, "$1-$2-$3") : displayUnknown;
  function validityStatus(row, retained) {
    const now=Number(new Intl.DateTimeFormat("en-CA",{timeZone:"Asia/Shanghai",year:"numeric",month:"2-digit",day:"2-digit"})
      .formatToParts(new Date()).filter(p=>p.type!=="literal").sort((a,b)=>
        ["year","month","day"].indexOf(a.type)-["year","month","day"].indexOf(b.type)).map(p=>p.value).join(""));
    const reasons={superseded:t("已被替代","Superseded"),repealed:t("已废止","Repealed"),expired:t("已到期","Expired")};
    const windows=retained ? retained.windows : (row ? [row] : []);
    const active=windows.filter(w=>w.scope!=="commencement" && w.firstDay<=now && (!w.endDay || now<w.endDay))
      .sort((a,b)=>b.firstDay-a.firstDay)[0];
    const last=retained ? windows.find(w=>w.edition===retained.editions.at(-1)) : row;
    const ending=last?.endReason==="repealed" || last?.endReason==="expired" ||
      (last?.scope==="provision" && last.endReason==="superseded") ? last : null;
    const earliest=retained?.firstDay || (row?.scope==="provision" ? row.firstDay : null);
    const notBefore=retained?.firstDay || (!retained ? row?.firstDay : null);
    const status=active ? t("有效","In force") :
      ending?.endDay && now>=ending.endDay ? reasons[ending.endReason] :
      notBefore && now<notBefore ? t("尚未生效","Not yet in force") :
      t("当前效力未核实","Current validity unverified");
    return {status, earliest, ending:ending?.endDay, source:(active || ending ||
      (retained ? windows.at(-1) : row))?.source, asOf:fmtDay(now)};
  }
  function compactValidity(parent, row, {edition,retained,provision=false,path}={}) {
    const line=el("div",null,parent);
    line.className="fr-inline-validity";
    line.tabIndex=0;
    const add=(label,value,key) => {
      const field=el("span",null,line);
      field.dataset.field=key;
      el("span",label+t("：",": "),field);
      el("strong",value,field);
    };
    const outcome=validityStatus(row,retained);
    if (edition) add(t("版别","Edition"),edition,"edition");
    if (path) add(t("条文位置","Provision path"),path,"path");
    add(provision ? t("条文状态","Provision status") : t("效力","Validity"),outcome.status,"status");
    line.querySelector('[data-field="status"]').title=t("截至 ","As of ")+outcome.asOf+t("（中国时间）"," (China time)");
    add(t("生效日期","Effective date"),fmtDay(outcome.earliest),"effective");
    if (retained) add(t("最早保留版","Earliest retained edition"),retained.edition,"retained-edition");
    add(t("终止","Ends"),fmtDay(outcome.ending),"ending");
    if (outcome.source) link(t("效力依据","Validity source"),outcome.source,line);
    return line;
  }
  function leanField(dl, reading, spans) {
    const section=pair(dl,"Lean");
    const mappings=(reading.mappings||[]).filter(m=>m.target===reading.declaration);
    const selected=new Map(spans.map(s=>[s.mapping,s.registeredTerm || s.term]));
    for (const mapping of mappings) {
      if (selected.size && !selected.has(mapping.declaration) && !selected.has(reading.declaration)) continue;
      leanCaption(section,t("映射声明","Mapping declaration"));
      codeBlock(section,mapping.declaration);
      const entries=(mapping.entries||[]).filter(e=>!selected.has(mapping.declaration)||selected.get(mapping.declaration)===e.term);
      if (entries.length) {
        leanCaption(section,t("映射值","Mapped values"));
        for (const e of entries) {
          el("span",e.term,section).className="fr-lean-caption";
          codeBlock(section,e.values.join("\n"));
        }
      }
    }
    leanCaption(section,t("声明与类型","Declaration and type"));
    codeBlock(section,[reading.declaration,reading.type].filter(Boolean).join(" : "));
    if (reading.expectedExpression) {
      const caption=leanCaption(section,t("期望值","Expected value"));
      const origin=reading.fieldProvenance?.expectedExpression;
      if (origin?.kind==="ai") aiMark(caption,origin);
      codeBlock(section,reading.expectedExpression);
    }
    link(t("完整 Lean 源码", "Full Lean source"), reading.module.replaceAll(".", "/")+".lean",section);
  }
  function readingCard(r, parent, spans, editionValidity) {
    if (r.norm) {
      const n=r.norm, f=n.fields;
      el("h3",t("Norm 抽取记录","Stored Norm record"),parent);
      compactValidity(parent,editionValidity,{edition:n.edition});
      const dl=fields(parent);
      pair(dl,t("抽取位置","Extraction location"),n.law+" · "+n.location.article+" · "+n.location.paragraph);
      pair(dl,t("读取状态","Read status"),n.read?t("已读","Read"):t("未读：不能当成已核实","Unread: not verified"));
      for(const [key,label] of Object.entries({kind:t("模态","Modality"),who:t("主体","Actor"),
        what:t("规范内容","Rule text"),cond:t("前提","Conditions"),exc:t("例外","Exceptions"),
        when:t("时间","Time"),amt:t("数量","Quantity"),scope:t("范围","Scope"),quote:t("抽取时保存的引句","Stored quotation")})){
        const v=f[key];
        if (Array.isArray(v) && v.length) {
          const list=el("ul",null,pair(dl,label));
          for (const item of v) el("li",item,list);
        } else if (v) pair(dl,label,v);
      }
      pair(dl,t("引用","References"),f.refs.map(x=>[x.law,x.article,x.paragraph].join(" / ")).join("；"));
      const lean=pair(dl,"Lean");
      link(t("Norm 源码","Norm source"),r.module.replaceAll(".","/")+".lean",lean);
      return;
    }
    compactValidity(parent,editionValidity,{edition:r.source?.edition,retained:r.retainedStart});
    const dl = fields(parent);
    pair(dl, t("法律含义", "Legal meaning"), r.conclusion || "",true);
    pair(dl, t("适用范围", "Scope"), r.scopeNote || "",true);
    const source = r.source;
    if (r.modelReview?.category==="unverified-quotation") {
      el("blockquote",source?.quotation,pair(dl,t("模型自带引文（未核独立原文）","Compiled quotation (not independently checked)")));
    }
    const methods={literal:t("文义","Textual"),systematic:t("体系","Systematic"),
      purposive:t("目的","Purposive"),historical:t("历史","Historical"),constitutional:t("宪法","Constitutional")};
    const roles={relatedProvision:t("关联条文","Related provision"),companionNorm:t("配套规范","Companion norm"),
      authoritativeInterpretation:t("有权解释","Authoritative interpretation"),historicalText:t("历史文本","Historical text")};
    if (r.methods?.length || r.assumptions?.length || r.externalFacts?.length || r.supportingDetails?.length) {
      pair(dl,t("解释方法","Methods"),(r.methods||[]).map(x=>methods[x]||x).join(" · "),true);
      for (const [name,list] of [[t("建模假设","Model assumptions"),r.assumptions],
          [t("须另认定的事实","Facts requiring separate determination"),r.externalFacts]]) {
        if (!list?.length) continue;
        const ul=el("ul",null,pair(dl,name,null,true));
        for (const fact of list) el("li",fact,ul);
      }
      for (const basis of r.supportingDetails||[]) {
        const b=basis.source;
        const dd=pair(dl,roles[basis.role]||t("补充法源","Supporting source"));
        el("p",[b.law,b.edition,b.article,b.paragraph].filter(Boolean).join(" · "),dd);
        if (basis.scopeNote) {
          const note=el("p",basis.scopeNote,dd);
          aiMark(note);
        }
        if (b.quotation) el("blockquote",b.quotation,dd);
      }
    }
    leanField(dl,r,spans);
  }
  const localRecords = new Map();
  // These are reviewer judgments, not an automated NormVerify result.
  const decisions = {
    matched: [t("模型与原文相符","Model matches source"),"yes"],
    mismatch: [t("模型与原文不符","Model differs from source"),"no"],
    interpretationNeeded: [t("需要解释复核","Interpretation needs review"),"depends"],
    evidenceInsufficient: [t("证据不足","Insufficient evidence"),"unknown"],
  };
  const labels=Object.fromEntries(Object.values(decisions).map(([label, t01])=>[t01,label]));
  const issueLabels={
    "semantics.definite-omission":t("Semantics 遗漏法条成分","Statutory component omitted by Semantics"),
    "source.heading-in-article-body":t("原文解析：外部标题进入正文","Source parsing: heading entered article body"),
    "norm.record-diagnostic":t("Norm 抽取差异","Norm extraction difference"),
    "alignment.unresolved-mapping":t("模型与原文关联待核","Source-to-model binding requires review"),
    "alignment.model-without-coverage-row":t("模型没有对应 Norm 覆盖行","No Norm coverage row for model"),
    "coverage.evidence-not-established":t("覆盖证据未建立","Coverage evidence not established"),
    "coverage.unchecked-norm-record":t("Norm 记录未经对照","Unchecked Norm record"),
    "coverage.unmapped-source":t("原文片段未映射","Source span without a mapping"),
    "coverage.unverified-span":t("选区证据未核实","Unverified span"),
    "alignment.ambiguous-source":t("原文选区不唯一","Ambiguous source span"),
    "review.approved-deferral":t("已有批准的暂缓记录","Existing approved deferral"),
  };
  const toT01=({decision, issueType, layer, reportField, modelDeclaration, objectKind, selectedAnchor, selectedPointId, ...r})=>r;
  const toNative=({schema, assessment, ...r})=>({...r,schema:"cnlaw-formalization-review/1"});
  function download(name, value, mime) {
    const url = URL.createObjectURL(new Blob([value], {type:mime}));
    const a = el("a", null, document.body); a.href = url; a.download = name;
    a.click(); a.remove(); setTimeout(() => URL.revokeObjectURL(url), 1000);
  }
  function exportPacket(group, only=null) {
    const questions = (group.reviewQuestions || []).filter(q => !only || q.manifest.id === only.q);
    const packets = questions.map(q => {
      const points = q.manifest.points.filter(p => !only || p.id === only.point);
      const ids = new Set(points.map(p => p.id));
      return {
        question: {...q.question, group:"premises", choices:labels},
        data: {edition:q.manifest.edition, groups:[[q.question],[],[],[]]},
        sourceKind:q.sourceKind,
        manifest: {...q.manifest, points},
        records: (localRecords.get(q.manifest.id)||[]).filter(r=>ids.has(r.point_id)).map(toT01),
        formalizationReviews:(localRecords.get(q.manifest.id)||[]).filter(r=>ids.has(r.point_id)).map(toNative),
      };
    });
    const name = only ? "point-"+only.point : ["article",group.location.article,group.location.edition].join("-");
    download(name+".json",JSON.stringify({schema:"formalization-review-export/1",demo:true,
      source:group.location,
      status:packets.some(p=>p.sourceKind==="independently-pinned") ? "source-anchored" :
        packets.length ? "compiled-quotation-only" : "missing-verified-anchored-question",
      formalizations:group.readings.filter(r=>!only ||
        r.modelReview?.pointId===only.point || r.anchors.some(a=>a.pointId===only.point)),
      normObjects:(group.norms||[]).filter(r=>!only || r.modelReview?.pointId===only.point).map(r=>r.norm),
      readingsWithoutQuestion:group.readings.filter(r=>!r.modelReview && !r.anchors.length)
        .map(r=>({declaration:r.declaration,source:r.source,conclusion:r.conclusion})),
      packets},null,2),"application/json");
  }
  function reviewPoint(group, span, reading) {
    const target=reading?.modelReview || span;
    if (!target) return null;
    const q = (group.reviewQuestions || []).find(x => x.paragraph === target.paragraph);
    const point = q?.manifest.points.find(p => p.id === target.pointId);
    return point ? {q, target, point} : null;
  }
  function reviewEditor(group, span, card, reading, onSelect) {
    const match = reviewPoint(group, span, reading);
    if (!match) return;
    const {q, target, point} = match;
    const right=$("formalization-editor");
    const buildReview = () => {
      // Reuse the pinned Zhang form's DOM, including its controls and native CSS.
      const pane=$("comments");
      const panel=el("section",null);
      if (pane?.querySelector(".review-comment-form")) panel.append(...Array.from(pane.children,n=>n.cloneNode(true)));
      else panel.innerHTML='<h2 class="review-comment-header">'+t("我的复核","My review")+'</h2>'+
        '<form class="review-comment-form" id="review-comment-form">'+
        '<div id="review-comment-scope"><div id="review-comment-context"><strong id="review-comment-heading"></strong>'+
        '<span id="review-comment-model"></span></div></div>'+
        '<fieldset class="review-comment-field" id="review-comment-verdict"><legend></legend><div class="review-choices"></div></fieldset>'+
        '<label class="review-comment-field"><textarea id="review-comment-reason" required></textarea></label>'+
        '<fieldset class="review-comment-field"><legend></legend><div class="review-comment-tags"></div></fieldset>'+
        '<label class="review-comment-field"><textarea id="review-comment-evidence"></textarea></label>'+
        '<div class="review-comment-actions"><button id="review-comment-save" type="submit"></button></div>'+
        '<p id="review-comment-status" class="review-comment-status" role="status"></p></form>';
      const byOriginalId=name=>panel.querySelector("#review-comment-"+name);
      const controls=byOriginalId("form");
      const scope=byOriginalId("scope");
      scope.hidden=false;
      byOriginalId("heading").textContent=reading?.norm?t("Norm 记录","Norm record"):t("法律模型","Legal model");
      byOriginalId("model").textContent=reading?.declaration || "";
      for (const name of ["return","copy","source","copy-fallback"]) byOriginalId(name)?.remove();
      const description=panel.querySelector(".review-comment-intro") || el("p",null);
      description.className="review-comment-intro";
      description.textContent=t("意见仅保存在本页，可导出。","Assessments stay in this page and can be exported.");
      if (q.sourceKind==="compiled-quotation") description.textContent+=" "+t(
        "仅有库内编译引文，请另核独立原文。","Only the compiled quotation is available; check an independent source.");
      controls.before(description);
      const prompt=el("p",point.prompt);
      prompt.className="review-comment-intro";
      scope.after(prompt);
      if (target !== span) el("p",t("选区：","Selected text: ")+span.term,scope);
      const verdict=byOriginalId("verdict");
      verdict.querySelector("legend").textContent=t("对照判断","Formalization assessment");
      const choices=verdict.querySelector(".review-choices");
      choices.replaceChildren();
      for (const [key,[label]] of Object.entries(decisions)) {
        const option=el("label",null,choices);
        const input=el("input",null,option);
        input.type="radio"; input.name="decision"; input.value=key; input.required=true;
        option.append(document.createTextNode(label));
      }
      const tags=controls.querySelector(".review-comment-tags");
      tags.previousElementSibling.textContent=t("问题类型（可不选）","Issue type (optional)");
      tags.replaceChildren();
      for (const [key,label] of [["",t("不指定","Unspecified")],...(data.reviewIssueTypes||[]).map(x=>[x.kind,issueLabels[x.kind]||x.kind])]) {
        const tag=el("label",null,tags); tag.className="review-comment-tag";
        const input=el("input",null,tag);
        input.type="radio"; input.name="issueType"; input.value=key; input.checked=key==="";
        el("span",label,tag);
      }
      const reason=byOriginalId("reason"), sources=byOriginalId("evidence");
      function relabel(input,label,placeholder) {
        input.parentElement.replaceChildren(document.createTextNode(label),input);
        input.placeholder=placeholder;
        input.value="";
      }
      relabel(reason,t("复核理由","Reasoning"),t("哪段原文或哪个模型字段支持你的判断？","Which passage or model field supports your assessment?"));
      relabel(sources,t("依据（每行一项）","Sources (one per line)"),t("可填写法源、条文或链接。","Add sources, provisions or links."));
      const actions=controls.querySelector(".review-comment-actions");
      const actor=el("label",t("复核人标识","Reviewer ID"),null);
      actor.className="review-comment-field";
      const user=el("input",null,actor);
      user.required=true; user.pattern="[A-Za-z0-9][A-Za-z0-9._\\-]{0,63}"; user.maxLength=64;
      actions.before(actor);
      byOriginalId("save").textContent=t("保存本轮意见","Save assessment");
      const note=byOriginalId("status");
      note.textContent="";
      for (const node of panel.querySelectorAll("[id]")) node.id="fr-"+node.id;
      for (const node of panel.querySelectorAll("[for]")) node.htmlFor="fr-"+node.htmlFor;
      const history=el("details",null,panel);
      history.className="cr-model";
      el("summary",t("本对象的复核记录","Review history for this object"),history);
      const past=el("ol",null,history);
      const renderHistory=()=>{
        past.replaceChildren();
        const revisions=(localRecords.get(q.manifest.id)||[]).filter(r=>r.point_id===point.id);
        if (!revisions.length) el("li",t("暂无已保存意见。","No saved reviews."),past);
        for (const row of revisions) {
          const item=el("li",row.actor+" · "+t("修订 ","Revision ")+row.revision+" · "+
            (decisions[row.decision]?.[0]||row.decision),past);
          el("p",row.reason,item);
          if (row.issueType) el("small",issueLabels[row.issueType]||row.issueType,item);
          if (row.selectedAnchor?.quote) el("p",t("选区：","Selected text: ")+row.selectedAnchor.quote,item);
        }
      };
      renderHistory();
      controls.addEventListener("submit", e => {
        e.preventDefault();
        if (!allowed(controls)) return;
        const choice=choices.querySelector("input:checked")?.value;
        const issue=tags.querySelector("input:checked")?.value;
        const refs=sources.value.split(/\n/).map(x=>x.trim()).filter(Boolean);
        if (!choice || !reason.value.trim() || (!refs.length && choice!=="evidenceInsufficient")) {
          note.textContent=t("请填写理由；不是「材料不足」时还须填写依据。","Enter a reason; assessments other than insufficient evidence also need sources."); return;
        }
        const m=q.manifest, rows=localRecords.get(m.id)||[];
        const pkey=q.pointKeys[point.id];
        const revision=1+rows.filter(r=>r.actor===user.value && r.point_key===pkey).length;
        const problem=(data.reviewIssueTypes||[]).find(x=>x.kind===issue);
        rows.push({schema:"review-point-record/1",demo:true,id:m.id,key:m.key,edition:m.edition,
          point_id:point.id,point_key:pkey,actor:user.value,kind:"human",round:1,revision,
          decision:choice,assessment:decisions[choice][1],issueType:problem?.kind||null,
          layer:problem?.layer||null,reportField:problem?.reportField||null,
          modelDeclaration:reading?.declaration||span.mapping,objectKind:reading?.norm?"norm":"semantics",selectedPointId:span.pointId,
          selectedAnchor:{field:"quote",start:span.start,quote:span.term},
          reason:reason.value.trim(),sources:refs});
        localRecords.set(m.id, rows);
        markLocalDisagreements(group);
        renderHistory();
        onSelect();
        note.textContent=t("已暂存在本页，可导出；没有发送。","Saved in this page. You can export it; nothing was sent.");
      });
      button(t("导出这一争点","Export this point"),actions,()=>exportPacket(group,{q:q.manifest.id,point:point.id}));
      const downloads=el("details",null,panel);
      downloads.className="cr-model-meta";
      el("summary",t("题包与校验材料","Question and validation files"),downloads);
      button(t("下载争点清单","Download points"),downloads,()=>download("points.json",JSON.stringify(q.manifest,null,2),"application/json"));
      button(t("下载题目","Download question"),downloads,()=>
        download("questions.jsonl",JSON.stringify({ ...q.question, group:"premises", choices:labels })+"\n","application/x-ndjson"));
      button(t("下载校验材料","Download validation data"),downloads,()=>
        download("review-data.json",JSON.stringify({edition:q.manifest.edition, groups:[[q.question],[],[],[]]},null,2),"application/json"));
      button(t("导出本题意见","Export assessment"),downloads,()=>{
        const rows=localRecords.get(q.manifest.id)||[];
        download("records.jsonl",rows.map(r=>JSON.stringify(toT01(r))).join("\n")+"\n","application/x-ndjson");
      });
      return panel;
    };
    const label=reading?.norm?t("复核此 Norm","Review this Norm"):t("复核此模型","Review this model");
    let panel = null;
    const showPanel = (focus) => {
      if (!panel || (!right && !panel.isConnected)) panel=buildReview();
      if (!right) { panel.classList.add("fr-inline-review"); card.append(panel); return; }
      if (!panel.isConnected) right.replaceChildren(panel);
      const dialog=$("cr-editor");
      if (!dialog.open) {
        if (matchMedia("(min-width: 1200px)").matches) dialog.open=true;
        else dialog.showModal();
      }
      if (focus) (right.querySelector(".review-choices input:checked") || right.querySelector(".review-choices input"))?.focus();
    };
    const open = () => {
      setReviewTarget(open);
      onSelect();
      showPanel(true);
    };
    const selectCard = () => {
      setReviewTarget(open);
      onSelect();
      if (right && matchMedia("(min-width: 1200px)").matches && $("cr-editor").open) showPanel(false);
    };
    const actions=el("div",null,card);
    actions.className="cr-model-actions";
    button(label,actions,open).className="cr-comment-opinion";
    return selectCard;
  }
  function markLocalDisagreements(group) {
    const disputed = new Set();
    for (const q of group.reviewQuestions || []) {
      const latest = new Map();
      for (const row of localRecords.get(q.manifest.id) || [])
        latest.set(row.actor + ":" + row.point_id, row);
      for (const row of latest.values()) if (row.decision==="mismatch") disputed.add(row.selectedPointId || row.point_id);
    }
    for (const node of statute.querySelectorAll("[data-points]")) {
      const flag=(node.dataset.points||"").split(" ").some(p=>disputed.has(p));
      node.classList.toggle("fr-disputed",flag);
      const message=t("本页有异议，未提交","Unsubmitted objection in this page");
      const label=node.dataset.baseLabel;
      if (flag || label) {
        node.title=[label,flag?message:null].filter(Boolean).join(" · ");
        node.setAttribute("aria-label",flag && !label ? node.textContent+" · "+message : node.title);
      } else {node.removeAttribute("title"); node.removeAttribute("aria-label");}
    }
  }
  function resetReview() {
    setReviewTarget(null);
    const editor = $("formalization-editor");
    if (editor) editor.textContent = t("请选择一个对象进行复核。", "Select an object to review.");
  }
  function distribution(root, group, entries) {
    root.replaceChildren();
    const unique = new Map();
    for (const [reading, spans] of entries) {
      const found = reviewPoint(group, spans[0] || reading.anchors[0], reading);
      if (found) unique.set(found.q.manifest.id + ":" + found.point.id, found);
    }
    const head=el("div",null,root);
    head.className="cr-stats-head";
    el("h3",t("判断分布","Assessment breakdown"),head).id="fr-stats-title";
    const sample=[];
    for (const {q,point} of unique.values()) {
      const latest = new Map();
      for (const r of localRecords.get(q.manifest.id) || []) if (r.point_id===point.id) latest.set(r.actor,r);
      sample.push(...latest.values());
    }
    el("span",t("人工复核 ","Human reviews ")+sample.length,head).className="cr-summary";
    const chart=el("div",null,root);
    chart.id="fr-stats-chart";
    const groups=el("div",null,chart);
    groups.id="fr-stats-groups";
    const reasons=el("div",null,root);
    reasons.id="fr-stats-reasons";
    reasons.hidden=true;
    const counts=new Map();
    for (const row of sample) counts.set(row.decision,(counts.get(row.decision)||0)+1);
    if (!counts.size) groups.textContent=t("本页尚无已保存的复核判断。","No saved assessments in this page.");
    for (const [key,count] of counts) {
      const control=button("",groups,()=>{
        const expand=control.getAttribute("aria-expanded")!=="true";
        for (const item of groups.querySelectorAll("button")) item.setAttribute("aria-expanded",String(expand && item===control));
        reasons.hidden=!expand;
        reasons.replaceChildren();
        if (expand) for (const row of sample.filter(r=>r.decision===key)) {
          const article=el("article",null,reasons);
          el("strong",t("本页已保存","Saved here"),article);
          el("p",row.reason,article);
          if (row.sources?.length) el("p",row.sources.join("\n"),article);
        }
      });
      control.className="cr-distribution-row";
      control.setAttribute("aria-controls","fr-stats-reasons");
      control.setAttribute("aria-expanded","false");
      el("span",decisions[key][0],control);
      const bar=el("span",null,control);
      bar.className="cr-bar";
      bar.setAttribute("aria-hidden","true");
      const ratio=100*count/sample.length;
      el("i",null,bar).style.width=ratio+"%";
      el("span",count+t(" 份"," / "+sample.length),control).className="cr-stats-count";
      el("strong",Number(ratio.toFixed(1))+"%",control);
      control.insertAdjacentHTML("beforeend",chevronSvg);
    }
    root.hidden=false;
  }
  const chevronSvg='<svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m5 9 7 7 7-7"/></svg>';
  function show(group, entries, pressed, move = false) {
    for (const node of statute.querySelectorAll(".fr-term")) node.setAttribute("aria-pressed", String(node === pressed));
    models.replaceChildren();
    resetReview();
    const isNorm = objectView === "norm";
    const available = isNorm ? (group.norms || []) : group.readings;
    const grouped = new Map();
    if (pressed) {
      for (const {span,reading} of entries) {
        if (!grouped.has(reading)) grouped.set(reading,[]);
        grouped.get(reading).push(span);
      }
    } else for (const r of available) grouped.set(r,[]);
    const title=el("div",null,models);
    title.className="fr-section-head";
    if (pressed) button(isNorm ? t("显示全部 Norm","Show all Norm records") :
      t("显示全部模型","Show all models"),title,()=>show(group,[],null));
    else el("h2",(isNorm ? t("Norm 记录","Norm records") : t("法律模型","Legal models"))+" ("+grouped.size+")",title);
    const summary=el("section",null,models);
    summary.className="fr-distribution";
    summary.id="fr-stats";
    summary.hidden=true;
    summary.setAttribute("aria-labelledby","fr-stats-title");
    summary.setAttribute("aria-live","polite");
    if (pressed) distribution(summary,group,grouped);
    if (!available.length) el("p",isNorm ?
      t("没有载入该版登记的 Norm；不能从模型推补。","No registered Norm for this edition was loaded; none was inferred from models.") :
      t("本条没有已登记的法律模型。","No registered legal models for this article."),models);
    for (const [reading, spans] of grouped) {
      // Match the original Zhang modelCard structure; the form uses our own object.
      const card = el("details", null, models);
      card.className="cr-model fr-object-card";
      card.open=Boolean(pressed);
      card.dataset.objectKind=isNorm?"norm":"semantics";
      card.dataset.declaration=reading.declaration;
      const header=el("summary",null,card);
      el("strong",isNorm ? "Norm" : t("法律模型","Legal model"),header);
      const title=isNorm ? (reading.norm.fields.quote || reading.source?.quotation || "") :
        (spans[0]?.term || reading.source?.quotation || "");
      const sourceTitle=el("span",title,header);
      sourceTitle.className="cr-model-role";
      sourceTitle.title=title;
      const chevron=el("span",null,header);
      chevron.className="cr-chevron";
      chevron.setAttribute("aria-hidden","true");
      chevron.innerHTML=chevronSvg;
      const exact=group.provisionValidityDetails?.filter(r=>r.path.join(".")===reading.source?.paragraph);
      readingCard(reading, card, spans, exact?.length===1 ? exact[0] : group.provisionValidity || group.editionValidity);
      const selection = spans[0] || reading.modelReview || reading.anchors[0];
      if (selection) {
        const showDistribution=()=>distribution(summary,group,[[reading,spans]]);
        const selectCard = reviewEditor(group, selection, card, reading,showDistribution);
        if (selectCard && pressed) selectCard();
        card.addEventListener("toggle", event => {
          // Opening a card queues toggle. Navigation may replace its model first.
          if (event.target !== card || !card.open || !models.contains(card) ||
              group !== data.groups[Number(select.value)] || !allowed(card)) return;
          if (selectCard) selectCard();
          else {
            resetReview();
            showDistribution();
          }
        });
      }
    }
    if (move && matchMedia("(max-width: 780px)").matches) models.scrollIntoView({block:"nearest"});
  }
  function render() {
    const g = data.groups[Number(select.value || 0)];
    statute.replaceChildren();
    const articleHeading=$("article-heading"), articleStatus=$("article-status");
    articleHeading.replaceChildren();
    articleStatus.replaceChildren();
    for (const b of $("question-list").querySelectorAll("button")) b.setAttribute("aria-current",String(b.dataset.index===select.value));
    if (!g) { models.replaceChildren(); return; }
    const l = g.location;
    const heading = el("div",null,articleHeading);
    heading.className="fr-section-head";
    el("h2", t("第", "Article ") + l.article + t("条", ""), heading);
    const actions = el("div", null, heading);
    actions.className = "fr-article-actions";
    const choices = el("div", null, actions);
    choices.className = "fr-object-views";
    choices.setAttribute("role", "group");
    choices.setAttribute("aria-label", t("条文视图", "Article view"));
    for (const [view, label] of [["semantics", t("法律模型", "Legal models")], ["norm", t("Norm 形式", "Norm")]]) {
      const toggle = button(label, choices, () => {
        if (objectView === view) return;
        objectView = view;
        render();
        statute.querySelector('[data-object-view="' + view + '"]')?.focus({preventScroll:true});
      });
      toggle.dataset.objectView = view;
      toggle.setAttribute("aria-pressed", String(objectView === view));
    }
    button(t("导出本条","Export this article"),actions,()=>exportPacket(g));
    const statusLine=compactValidity(articleStatus,g.provisionValidity || g.editionValidity,
      {provision:true,retained:g.provisionValidity ? null : g.provisionRetention});
    if (g.source?.url || g.source?.file) {
      const original=g.source.url ? el("a",t("固定版原文","Pinned text"),statusLine) :
        link(t("固定版原文","Pinned text"),g.source.file,statusLine);
      if (g.source.url) original.href=g.source.url;
      original.title=t("核对引文所用版本，不是效力依据","Text used for quotation checking, not evidence of legal validity");
    }
    for (const v of g.provisionValidityDetails||[]) {
      compactValidity(articleStatus,v,{provision:true,path:v.path.join(".")});
    }
    const isNorm = objectView === "norm";
    el("p", isNorm ? t("浅灰为 Norm 的原文引文，橙色为尚未提交的异议。点击可查看抽取字段。",
      "Light gray marks Norm quotations; orange marks unsent objections. Select a highlight to view the extracted fields.") :
      t("彩色为词项映射，浅灰为整句绑定，橙色为尚未提交的异议。点击可查看对应模型。",
        "Colored terms have specific mappings; light gray marks whole-quotation links; orange marks unsent objections. Select a highlight to see its models."),statute).className="fr-legend";
    if (!g.source) {
      el("p", t("该版本暂无经校验原文。", "No verified source text for this edition."), statute);
    } else {
      for (const p of g.source.paragraphs) {
        const chars = [...p.text], line = el("p", null, statute);
        line.className = "fr-text fr-paragraph";
        line.dataset.number=t("第","¶ ")+p.number+t("款","");
        const terms = [];
        for (const reading of (isNorm ? (g.norms || []) : g.readings)) {
          for (const span of [...reading.anchors, ...(reading.modelReview ? [reading.modelReview] : [])]) {
            if (span.paragraph !== p.number || chars.slice(span.start, span.end).join("") !== span.term) continue;
            terms.push({span,reading});
          }
        }
        const cuts=[...new Set([0,chars.length,...terms.flatMap(e=>[e.span.start,e.span.end])])].sort((a,b)=>a-b);
        const shownAlternatives=new Set();
        const putMarker = (text, entry, fragment, alternate) => {
          const {span,reading}=entry;
          const marker=button(text,line,()=>show(g,[entry],marker,true));
          marker.className="fr-term";
          marker.dataset.points=span.pointId||"";
          marker.dataset.declaration=reading.declaration;
          marker.dataset.kind=["whole-model","norm-record"].includes(span.category)?"whole-model":span.category;
          marker.setAttribute("aria-pressed","false");
          if (alternate) {
            marker.classList.add("fr-overlap");
            marker.dataset.badge=alternate;
            marker.dataset.baseLabel=t("定位重叠，待复核","Overlapping source anchor; review needed")+" · "+fragment+" · "+reading.declaration;
          }
        };
        for(let i=0;i+1<cuts.length;i++){
          const start=cuts[i],end=cuts[i+1],term=chars.slice(start,end).join("");
          const entries=terms.filter(e=>e.span.start<=start && e.span.end>=end).sort((a,b)=>
            Number(["whole-model","norm-record"].includes(a.span.category))-Number(["whole-model","norm-record"].includes(b.span.category)) ||
            (a.span.end-a.span.start)-(b.span.end-b.span.start));
          if (!entries.length) {line.append(document.createTextNode(term)); continue;}
          const primary=entries[0];
          putMarker(term,primary,term);
          for (const entry of entries.slice(1)) {
            if (entry.reading===primary.reading || shownAlternatives.has(entry.reading)) continue;
            shownAlternatives.add(entry.reading);
            const objectIndex=(isNorm?(g.norms||[]):g.readings).indexOf(entry.reading)+1;
            putMarker("",entry,entry.span.term,(isNorm?"N":"M")+objectIndex);
          }
        }
        for (const item of p.items || []) el("p",item,statute).className="fr-text fr-list-item";
      }
    }
    markLocalDisagreements(g);
    show(g, [], null);
  }
  function clearSelection(event) {
    if (event.target !== models && event.target !== statute && !event.target.classList.contains("fr-text")) return;
    if (!statute.querySelector('.fr-term[aria-pressed="true"]') || window.getSelection()?.toString()) return;
    const group = data.groups[Number(select.value || 0)];
    if (group) show(group, [], null);
  }
  statute.addEventListener("click", clearSelection);
  models.addEventListener("click", clearSelection);
  const hasNorm = data.conclusionsStatus === "verified-artifact";
  $("review-scope").textContent = hasNorm ? t("含生成的 NormVerify 证据。", "Includes generated NormVerify evidence.") :
    t("本页只标记有模型证据的词项；未标记不等于未建模。复核题包是草稿，意见不会提交到正式队列。", "Only terms linked to model evidence are marked; unmarked text may still be modeled. Draft reviews are not sent to the official queue.");
  const indexLaws=new Map();
  for (const [i,g] of data.groups.entries()) {
    const l = g.location;
    const name = l.law === "cn_01_001" ? t("宪法", "Constitution") : (g.lawTitle||l.law);
    const label=name + " · " + l.article + (l.suffix ? "-" + l.suffix : "") + " · " + l.edition;
    el("option",label,select).value=String(i);
    if (!indexLaws.has(l.law)) {
      const law=el("details",null,$("question-list")); law.open=true; el("summary",name,law);
      indexLaws.set(l.law,{law,editions:new Map()});
    }
    const {law,editions}=indexLaws.get(l.law);
    if (!editions.has(l.edition)) {
      const ed=el("details",null,law); el("summary",l.edition,ed); editions.set(l.edition,ed);
    }
    const article=t("第","Article ") + l.article + (l.suffix ? "-" + l.suffix : "") + t("条","");
    button(article,editions.get(l.edition),()=>{select.value=String(i);render();}).dataset.index=String(i);
  }
  select.addEventListener("change", render);
  const first = data.groups.findIndex(g => g.readings.some(r => r.anchors.length));
  if (first >= 0) {
    select.value=String(first);
    const button=$("question-list").querySelector('[data-index="'+first+'"]');
    if (button) button.parentElement.open=true;
  }
  render();
})();
