(() => {
  "use strict";
  const byId = id => document.getElementById(id);
  const en = document.documentElement.lang.startsWith("en");
  const t = (zh, english) => en ? english : zh;
  const index = JSON.parse(byId("formalization-cross-index").textContent);
  const catalogue = JSON.parse(byId("cross-data").textContent);
  const names = new Map(catalogue.batches.map(batch => [batch.id, batch.displayName]));
  const host = document.createElement("section");
  host.id = "formalization-review";
  // This is an evidence mount, not a second application shell.
  host.innerHTML = '<p id="review-scope" hidden></p><select id="provision" hidden></select>' +
    '<div id="question-list" hidden></div><section id="article-panel"><div id="article-heading"></div>' +
    '<div id="article-status"></div><div id="statute"></div></section><div id="model"></div>';
  host.hidden = true;
  document.body.append(host);
  const center = byId("cr-content");
  const drawer = byId("cr-list");
  const editor = byId("cr-editor");
  const nativeForm = byId("comments");
  if (nativeForm) nativeForm.classList.add("fr-native-review");
  const right = document.createElement("section");
  right.id = "formalization-editor";
  editor?.append(right);
  const reminder = () => t("请选择一个对象进行复核。","Select an object to review.");
  right.textContent = reminder();
  let last = null;
  const selectedKey = () => {
    const id = center.confirmedQuestion?.();
    return id && Object.hasOwn(index, id) ? String(index[id]) : null;
  };
  host.canReview = () => last !== null && last === selectedKey() &&
    last === byId("provision").value && center.contains(host) && !host.hidden;
  function update() {
    const key = selectedKey();
    const quote = Array.from(center.children).find(n => n.tagName === "BLOCKQUOTE");
    if (key !== null && quote && !host.contains(quote)) quote.replaceWith(host);
    else if (key !== null && !center.contains(host) && byId("cr-title")) byId("cr-title").after(host);
    if (!host.isConnected) document.body.append(host);
    host.hidden = right.hidden = host.inert = right.inert = key === null;
    byId("cr-open-editor").disabled = key === null;
    if (key !== null && key !== last && byId("provision").options.length) {
      last = key;
      right.textContent=reminder();
      byId("provision").value = key;
      byId("provision").dispatchEvent(new Event("change"));
    }
    const chip = center.querySelector(".cr-demo");
    const draft = t("形式化复核草稿", "Formalization review draft");
    if (chip && chip.textContent !== draft) chip.textContent = draft;
    const oldCitation = center.querySelector(".cr-citation a");
    if (oldCitation) oldCitation.hidden = true;
    const refresh = byId("cr-refresh");
    if (refresh) refresh.hidden = true;
    for (const opt of byId("cr-batch").options) {
      const label = names.get(opt.value);
      if (label && opt.textContent !== label) opt.textContent = label;
    }
  }
  const watcher = new MutationObserver(update);
  // Track original question navigation without watching our own evidence controls.
  watcher.observe(center, {childList:true});
  if (drawer) watcher.observe(byId("cr-batch"), {childList:true});
  document.addEventListener("DOMContentLoaded", update, {once:true});
  addEventListener("hashchange",update);
  update();
})();
