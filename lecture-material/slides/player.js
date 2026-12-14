"use strict";

// SQL and the T-SQL and PostgreSQL syntax used in the lecture.
const sqlKeywords = new Set(`
  ADD AFTER ALL ALTER ALWAYS AND ANY AS ASC ASSERTION AUTHORIZATION BEFORE BEGIN BETWEEN BIGINT BINARY BIT BOOLEAN BREAK
  BY CALL CASCADE CASE CAST CHAR CHARACTER CHECK CLOSE COLLATE COLUMN COMMENT COMMIT COMMITTED COMPUTE
  CONSTRAINT CONTINUE CREATE CROSS CURRENT CURRENT_DATE CURRENT_TIME CURRENT_TIMESTAMP CURRENT_USER CURSOR
  DATABASE DATE DATETIME DATETIME2 DATETIMEOFFSET DEALLOCATE DEC DECIMAL DECLARE DEFAULT DEFERRABLE DELETE
  DENY DESC DISABLE DISTINCT DOMAIN DOUBLE DROP ELSE ENABLE END ESCAPE EXCEPT EXEC EXECUTE EXISTS FETCH
  FIRST FLOAT FOLLOWING FOR FOREIGN FROM FULL FUNCTION GENERATED GLOBAL GO GRANT GROUP GROUPING HAVING
  IDENTITY IDENTITY_INSERT IF IN INDEX INNER INOUT INSERT INSTEAD INT INTEGER INTERSECT INTERVAL INTO IS
  ISNULL ISOLATION JOIN KEY LANGUAGE LAST LEFT LEVEL LIKE LIMIT LOCAL LOCK LOGIN MATCH MERGE MONEY NATIONAL
  NATURAL NCHAR NEXT NO NOCHECK NOCOUNT NONE NOT NULL NULLS NUMERIC NVARCHAR OF OFF OFFSET ON ONLY OPEN
  OPTION OR ORDER OUT OUTER OUTPUT OVER PARTITION PERCENT PIVOT PRECEDING PRECISION PRIMARY PRINT PRIOR
  PRIVILEGES PROC PROCEDURE PUBLIC RANGE READ READ_COMMITTED_SNAPSHOT REAL RECURSIVE REFERENCES RENAME
  REPEATABLE REPLACE RESTRICT RETURN RETURNS REVOKE RIGHT ROLE ROLLBACK ROLLUP ROW ROWS ROWCOUNT ROW_NUMBER
  SAVE SAVEPOINT SCHEMA SCHEMABINDING SELECT SERIAL SERIALIZABLE SESSION_USER SET SETS SMALLDATETIME SMALLINT
  SNAPSHOT SOME START SYSNAME SYSTEM_USER TABLE TEMP TEMPORARY TEXT THEN THROW TIES TIME TIMESTAMP TINYINT
  TO TOP TRAN TRANSACTION TRIGGER TRIM TRUNCATE TRY TRY_CAST TRY_CONVERT UNION UNIQUE UNIQUEIDENTIFIER
  UNBOUNDED UNCOMMITTED UNPIVOT UPDATE USE USER USING VALUE VALUES VARBINARY VARCHAR VIEW WHEN WHERE WHILE
  WINDOW WITH WITHIN WORK WRITE XML TRUE FALSE FILTER LATERAL APPLY OVERLAPS MATERIALIZED MEMBER OBJECT RETURNING
  PARTIAL SIMPLE STRICT RAISE NOTICE EXCEPTION CHECKPOINT CORRESPONDING OPTIMIZE MAXRECURSION
  FAST_FORWARD FORWARD_ONLY SCROLL STATIC DYNAMIC KEYSET READ_ONLY OPTIMISTIC SCROLL_LOCKS CONVERT
  RECONFIGURE TABLESAMPLE WAITFOR NULLIF CUBE COALESCE EXTRACT SUBSTRING POSITION
`.trim().split(/\s+/));
const sqlFunctions = new Set(`
  ABS AVG CEILING CHARINDEX CONCAT COUNT COUNT_BIG CUME_DIST DATEADD DATEDIFF DENSE_RANK FLOOR FORMAT
  FIRST_VALUE GETDATE LAG LAST_VALUE LEAD LEN LENGTH LOWER LTRIM MAX MIN NEWID NTILE PERCENT_RANK RAND
  RANK ROUND RTRIM STRING_AGG SUM UPPER YEAR MONTH DAY
`.trim().split(/\s+/));

// Quoted strings, quoted names, comments and parameters are consumed before keyword matching.
const sqlTokens = /--[^\r\n]*|\/\*[\s\S]*?(?:\*\/|$)|(\$(?:[a-z_]\w*)?\$)[\s\S]*?\1|(?:[neu]|u&)?'(?:''|\\.|[^'])*(?:'|$)|"(?:""|[^"])*(?:"|$)|\[(?:\]\]|[^\]])*(?:\]|$)|(?:@@?|##?|:)\w+|\$\d+|[\p{L}_][\p{L}\p{N}_$]*/giu;

function highlightSqlCode(element, source = element.textContent) {
  const fragment = document.createDocumentFragment();
  let end = 0;
  for (const token of source.matchAll(sqlTokens)) {
    const value = token[0];
    const word = value.toUpperCase();
    const next = token.index + value.length;
    const qualified = source[token.index - 1] === "." || source[next] === ".";
    if (qualified || !(sqlKeywords.has(word) || sqlFunctions.has(word) && /^\s*\(/.test(source.slice(next)))) continue;
    if (token.index > end) fragment.append(source.slice(end, token.index));
    const span = document.createElement("span");
    span.className = "sql-keyword";
    span.textContent = value;
    fragment.append(span);
    end = next;
  }
  fragment.append(source.slice(end));
  element.replaceChildren(fragment);
}

function highlightSlideSql(root) {
  for (const element of root.querySelectorAll("pre.ra-code, pre.lecture-demo__printed-query, code, [data-sql]")) {
    if (element.matches("[data-sql]")) {
      highlightSqlCode(element);
    } else if (!element.closest("[data-non-sql]") && !element.querySelector("code, [data-sql]")) {
      highlightSqlCode(element);
    }
  }
}

function highlightSqlEditor(editor) {
  const wrapper = document.createElement("div");
  wrapper.className = "sql-editor";
  const mirror = document.createElement("div");
  mirror.className = "sql-editor__mirror";
  mirror.setAttribute("aria-hidden", "true");
  editor.before(wrapper);
  wrapper.append(mirror, editor);

  function syncScroll() {
    mirror.scrollTop = editor.scrollTop;
    mirror.scrollLeft = editor.scrollLeft;
  }
  function refresh() {
    // Preserve the last empty line so both surfaces scroll the same distance.
    highlightSqlCode(mirror, editor.value + "\n");
    syncScroll();
  }
  editor.addEventListener("input", refresh);
  editor.addEventListener("scroll", syncScroll, { passive: true });
  editor.form?.addEventListener("reset", () => requestAnimationFrame(refresh));
  refresh();
}

const embedded = document.getElementById("slide-data");
const slideEntries = embedded ? JSON.parse(embedded.textContent) : [];
for (const template of document.querySelectorAll("template[data-slide]")) {
  const position = Number(template.dataset.slide);
  const index = Number.isInteger(position) && position > 0 ? position - 1 : slideEntries.length;
  const previous = slideEntries[index];
  const content = template.content;
  slideEntries[index] = {
    ...previous,
    title: template.dataset.title || content.querySelector("h2")?.textContent.trim() || "Folie " + (index + 1),
    text: [...content.querySelectorAll("h2, h3, p, li, th, td, dt, dd, pre, .slide-callout")]
      .map((element) => element.textContent.trim()).join("\n"),
    group: template.dataset.group || previous?.group,
    printGroup: template.dataset.printGroup,
    skipInPresentation: template.hasAttribute("data-source-hidden"),
    revealSteps: Math.max(0, ...[...content.querySelectorAll("[data-reveal-step]")]
      .map((element) => Number(element.dataset.revealStep))),
    template,
  };
}
const slides = slideEntries.filter(Boolean);
const byId = (id) => document.getElementById(id);
const app = byId("app");
const frame = byId("frame");
const viewport = byId("viewport");
const reader = byId("reader");
const readerInner = byId("reader-inner");
const printButton = byId("print");
const sidebar = byId("index");
const search = byId("search");
const indexToggle = byId("index-toggle");
const next = byId("next");
const previous = byId("previous");
const reducedMotion = matchMedia("(prefers-reduced-motion: reduce)");
const narrowLayout = matchMedia("(max-width: 800px)");

const number = (index) => String(index + 1).padStart(2, "0");

function adjacentPresentationSlide(index, direction) {
  for (let target = index + direction; target >= 0 && target < slides.length; target += direction) {
    if (!slides[target].skipInPresentation) return target;
  }
  return -1;
}

function indexedTitle(slide) {
  return slide.skipInPresentation ? slide.title + " · Zusatzfolie" : slide.title;
}
const fromHash = () => {
  const match = /^#folie-(\d+)$/.exec(location.hash);
  return match && Number(match[1]) >= 1 && Number(match[1]) <= slides.length ? Number(match[1]) - 1 : Math.max(0, adjacentPresentationSlide(-1, 1));
};
let current = fromHash();
let mode = "present";
let activeSlide;
let revealStep = 0;
let animationId = 0;
let printableCards = [];
let pdfFrame;
const pdf = new URL("presentation.pdf", location.href);
const openPdf = document.createElement("a");
openPdf.className = "button";
openPdf.textContent = "PDF öffnen";
openPdf.target = "_blank";
openPdf.rel = "noopener";
openPdf.href = pdf.href;
printButton.textContent = "Drucken";
printButton.before(openPdf);

function isPrintIntermediate(slide, index) {
  return Boolean(slide.printGroup && slide.printGroup === slides[index + 1]?.printGroup);
}

let printablePage = 1;
const pdfPages = slides.map((slide, index) =>
  isPrintIntermediate(slide, index) ? printablePage : printablePage++);
let indexButtons = [];
let swipeStart;

function makeImage(slide, description, lazy = false) {
  const image = new Image(slide.width, slide.height);
  image.alt = description;
  image.lang = "en";
  image.decoding = "async";
  if (lazy) image.loading = "lazy";
  image.src = slide.src;
  return image;
}

function makeSlide(slide, reading = false) {
  if (!slide.template) {
    return makeImage(slide, reading ? "" : [slide.title, slide.text].filter(Boolean).join(". "), reading);
  }
  const element = document.createElement("div");
  element.className = "native-slide";
  element.lang = slide.template.lang || document.documentElement.lang;
  element.append(slide.template.content.cloneNode(true));
  highlightSlideSql(element);
  if (!reading) {
    for (const editor of element.querySelectorAll('textarea[name="sql"]')) highlightSqlEditor(editor);
  }
  if (!reading && slide.revealSteps) {
    const controls = element.querySelector("[data-reveal-controls]");
    if (controls) {
      controls.hidden = false;
      controls.querySelector("[data-reveal-previous]").addEventListener("click", () => advanceReveal(-1));
      controls.querySelector("[data-reveal-next]").addEventListener("click", () => advanceReveal(1));
    }
    showRevealStep(element, slide.revealSteps);
  }
  return element;
}

function showRevealStep(element, total, animate = false) {
  for (const section of element.querySelectorAll("[data-reveal-step]")) {
    const hidden = Number(section.dataset.revealStep) > revealStep;
    const wasHidden = section.hasAttribute("data-reveal-hidden");
    section.toggleAttribute("data-reveal-hidden", hidden);
    section.inert = hidden;
    if (hidden) section.getAnimations().forEach((animation) => animation.cancel());
    if (animate && wasHidden && !hidden && !reducedMotion.matches) {
      section.animate(
        [{ opacity: 0, transform: "translateY(4%)" }, { opacity: 1, transform: "translateY(0)" }],
        { duration: 230, easing: "ease-out" }
      );
    }
  }

  const controls = element.querySelector("[data-reveal-controls]");
  if (!controls) return;
  const label = revealStep ? revealStep + " / " + total : "Overview · 0 / " + total;
  controls.querySelector("[data-reveal-status]").textContent = label;
  controls.querySelector("[data-reveal-previous]").disabled = revealStep === 0;
  controls.querySelector("[data-reveal-next]").disabled = revealStep === total;
}

function advanceReveal(direction) {
  const total = slides[current].revealSteps || 0;
  const target = revealStep + direction;
  if (mode !== "present" || target < 0 || target > total) return false;
  revealStep = target;
  showRevealStep(activeSlide, total, true);
  updateChrome();
  return true;
}

function moveSlide(direction) {
  if (advanceReveal(direction)) return;
  const target = adjacentPresentationSlide(current, direction);
  if (target >= 0) navigate(target, { revealAtEnd: direction < 0 });
}

function fitSlide() {
  const style = getComputedStyle(viewport);
  const width = viewport.clientWidth - parseFloat(style.paddingLeft) - parseFloat(style.paddingRight);
  const height = viewport.clientHeight - parseFloat(style.paddingTop) - parseFloat(style.paddingBottom);
  const theme = getComputedStyle(document.documentElement);
  const ratio = Number(theme.getPropertyValue("--slide-width")) / Number(theme.getPropertyValue("--slide-height"));
  if (width > 0 && height > 0 && Number.isFinite(ratio)) frame.style.width = Math.min(width, height * ratio) + "px";
}

function showSlide(direction, prior = current) {
  const slide = slides[current];
  const element = makeSlide(slide);
  const outgoing = activeSlide?.style.visibility === "hidden" ? frame.firstElementChild : activeSlide;
  const token = ++animationId;
  frame.replaceChildren(...(outgoing ? [outgoing, element] : [element]));
  activeSlide = element;
  if (outgoing) {
    outgoing.getAnimations().forEach((animation) => animation.cancel());
    outgoing.setAttribute("aria-hidden", "true");
  }
  if (!outgoing || !direction || reducedMotion.matches || typeof element.animate !== "function") {
    if (outgoing) outgoing.remove();
    return;
  }
  element.style.visibility = "hidden";
  const ready = element instanceof HTMLImageElement ? element.decode().catch(() => {}) : Promise.resolve();
  ready.then(() => {
    if (token !== animationId) return;
    element.style.visibility = "";
    const diagramStep = slide.transitionGroup && slide.transitionGroup === slides[prior].transitionGroup &&
      Math.abs(current - prior) === 1;
    const shift = diagramStep ? 0 : direction * 2.1;
    element.animate(
      [{ opacity: 0, transform: "translateX(" + shift + "%)" }, { opacity: 1, transform: "translateX(0)" }],
      { duration: 300, easing: "cubic-bezier(.22,.72,.24,1)" }
    ).finished.then(() => outgoing.remove(), () => outgoing.remove());
  });
}

function updateChrome(announce = false) {
  const slide = slides[current];
  const caption = byId("caption");
  caption.lang = slide.template?.lang || "en";
  caption.textContent = slide.title;
  caption.dataset.number = number(current);
  byId("counter").textContent = (current + 1) + " / " + slides.length;
  byId("progress").style.transform = "scaleX(" + (current + 1) / slides.length + ")";
  if (announce) byId("announcement").textContent = "Folie " + (current + 1) + " von " + slides.length;
  previous.disabled = revealStep === 0 && adjacentPresentationSlide(current, -1) < 0;
  next.disabled = revealStep === (slide.revealSteps || 0) && adjacentPresentationSlide(current, 1) < 0;
  for (const [index, button] of indexButtons.entries()) {
    if (!button) continue;
    if (index === current) button.setAttribute("aria-current", "true");
    else button.removeAttribute("aria-current");
  }
}

function renderIndex() {
  const terms = search.value.toLocaleLowerCase().trim().split(/\s+/).filter(Boolean);
  const items = document.createDocumentFragment();
  let section = "";
  let shownSection = "";
  indexButtons = [];
  for (const [index, slide] of slides.entries()) {
    if (slide.group) section = slide.group;
    const searchable = (slide.title + " " + slide.text).toLocaleLowerCase();
    if (!terms.every((term) => searchable.includes(term))) continue;
    if (section !== shownSection) {
      const title = document.createElement("h3");
      title.className = "group";
      title.textContent = section;
      items.append(title);
      shownSection = section;
    }
    const button = document.createElement("button");
    button.type = "button";
    const label = document.createElement("span");
    label.textContent = indexedTitle(slide);
    label.lang = slide.template?.lang || "en";
    const order = document.createElement("span");
    order.textContent = number(index);
    button.append(order, label);
    button.addEventListener("click", () => {
      navigate(index, { scroll: true });
      if (narrowLayout.matches) {
        setIndexOpen(false);
        indexToggle.focus();
      }
    });
    indexButtons[index] = button;
    items.append(button);
  }
  sidebar.replaceChildren(items);
  byId("empty").hidden = indexButtons.length > 0;
  updateChrome();
}

function buildPrintDeck() {
  if (printableCards.length) return;
  const fragment = document.createDocumentFragment();
  printableCards = slides.map((slide, index) => {
    const card = document.createElement("article");
    card.className = "script-slide";
    if (isPrintIntermediate(slide, index)) {
      card.dataset.printIntermediate = "";
    }
    const heading = document.createElement(slide.template ? "div" : "h2");
    heading.className = "script-title";
    heading.lang = slide.template?.lang || "en";
    const order = document.createElement("span");
    order.textContent = number(index);
    heading.append(order, indexedTitle(slide));
    card.append(heading, makeSlide(slide, true));
    if (slide.template) {
      for (const editor of card.querySelectorAll(".sql-demo textarea")) {
        const panel = editor.closest("form");
        if (panel.querySelector(".lecture-demo__printed-query")) continue;
        const query = document.createElement("pre");
        query.className = "lecture-demo__printed-query";
        const code = document.createElement("code");
        highlightSqlCode(code, editor.defaultValue);
        query.append(code);
        editor.closest("label").after(query);
      }
      fragment.append(card);
      return card;
    }
    const details = document.createElement("details");
    const summary = document.createElement("summary");
    summary.textContent = "Folientext anzeigen";
    const text = document.createElement("div");
    text.className = "transcript";
    text.lang = "en";
    text.textContent = slide.text;
    details.append(summary, text);
    if (slide.links.length) {
      const links = document.createElement("ul");
      for (const link of slide.links) {
        const item = document.createElement("li");
        const anchor = document.createElement("a");
        anchor.href = link.url;
        anchor.textContent = link.label;
        anchor.target = "_blank";
        anchor.rel = "noopener noreferrer";
        item.append(anchor);
        links.append(item);
      }
      details.append(links);
    }
    card.append(details);
    fragment.append(card);
    return card;
  });
  const printDeck = document.createElement("div");
  printDeck.className = "print-deck";
  printDeck.append(fragment);
  readerInner.append(printDeck);
}

function showPdfPage(index) {
  pdf.hash = "page=" + pdfPages[index];
  openPdf.href = pdf.href;

  if (navigator.pdfViewerEnabled === false) {
    if (!readerInner.querySelector(".reader-pdf-unavailable")) {
      const message = document.createElement("p");
      message.className = "reader-pdf-unavailable";
      message.textContent = "Öffne das Skript über „PDF öffnen“. Dieser Browser zeigt eingebettete PDFs nicht an.";
      readerInner.append(message);
    }
    return;
  }
  if (!pdfFrame) {
    pdfFrame = document.createElement("iframe");
    pdfFrame.className = "reader-pdf";
    pdfFrame.title = "Folienskript als PDF";
    pdfFrame.src = pdf.href;
    readerInner.append(pdfFrame);
  } else if (pdfFrame.src !== pdf.href) {
    pdfFrame.src = pdf.href;
  }
}

function updateAddress() {
  const hash = "#folie-" + (current + 1);
  if (location.hash !== hash) history.replaceState(null, "", hash);
}

function revealIndexEntry() {
  const button = indexButtons[current];
  if (!button || !button.getClientRects().length) return;
  const listRect = sidebar.getBoundingClientRect();
  const entryRect = button.getBoundingClientRect();
  if (entryRect.top < listRect.top) sidebar.scrollTop -= listRect.top - entryRect.top + 6;
  if (entryRect.bottom > listRect.bottom) sidebar.scrollTop += entryRect.bottom - listRect.bottom + 6;
}

function navigate(index, { scroll = false, reuseHash = false, reveal = true, revealAtEnd = false } = {}) {
  const target = Math.max(0, Math.min(slides.length - 1, index));
  const prior = current;
  const direction = Math.sign(target - prior);
  current = target;
  if (direction) revealStep = revealAtEnd ? slides[current].revealSteps || 0 : 0;
  if (!reuseHash) updateAddress();
  if (mode === "present" && direction) showSlide(direction, prior);
  if (mode === "read" && scroll) showPdfPage(current);
  updateChrome(direction !== 0 && mode === "present");
  if (reveal) revealIndexEntry();
}

function setMode(target) {
  if (mode === target) return;
  mode = target;
  const reading = mode === "read";
  byId("present-mode").setAttribute("aria-pressed", String(!reading));
  byId("read-mode").setAttribute("aria-pressed", String(reading));
  byId("player").hidden = reading;
  reader.hidden = !reading;
  if (reading) {
    showPdfPage(current);
  } else {
    showSlide(0);
    fitSlide();
  }
}

function setIndexOpen(open) {
  app.dataset.indexOpen = String(open);
  indexToggle.setAttribute("aria-expanded", String(open));
  if (open) revealIndexEntry();
}

async function toggleFullscreen() {
  if (document.fullscreenElement) {
    await document.exitFullscreen();
    return;
  }
  setMode("present");
  setIndexOpen(false);
  await app.requestFullscreen();
}

function fullscreenAction() {
  toggleFullscreen().catch(() => {
    byId("announcement").textContent = "Vollbild ist in diesem Browserfenster nicht verfügbar.";
  });
}

function loadPrintImages() {
  buildPrintDeck();
  const images = printableCards.flatMap((card) => [...card.querySelectorAll("img")]);
  for (const image of images) image.loading = "eager";
  return images;
}

renderIndex();
showSlide(0);
fitSlide();
revealIndexEntry();
new ResizeObserver(fitSlide).observe(viewport);
search.addEventListener("input", renderIndex);
byId("present-mode").addEventListener("click", () => setMode("present"));
byId("read-mode").addEventListener("click", () => setMode("read"));
byId("fullscreen").hidden = !document.fullscreenEnabled;
byId("fullscreen").addEventListener("click", fullscreenAction);
byId("exit-fullscreen").addEventListener("click", fullscreenAction);
indexToggle.addEventListener("click", () => setIndexOpen(app.dataset.indexOpen !== "true"));
byId("shade").addEventListener("click", () => {
  setIndexOpen(false);
  indexToggle.focus();
});
previous.addEventListener("click", () => moveSlide(-1));
next.addEventListener("click", () => moveSlide(1));
window.addEventListener("hashchange", () => navigate(fromHash(), { scroll: true, reuseHash: true }));
window.addEventListener("beforeprint", loadPrintImages);
printButton.addEventListener("click", async () => {
  const images = loadPrintImages();
  await Promise.allSettled(images.map((image) => image.decode()));
  window.print();
});
document.addEventListener("keydown", (event) => {
  if (event.altKey || event.ctrlKey || event.metaKey || event.defaultPrevented) return;
  if (event.key === "Escape" && app.dataset.indexOpen === "true") {
    setIndexOpen(false);
    indexToggle.focus();
    return;
  }
  if (event.target.closest("input, textarea, select, [contenteditable]")) return;
  if (event.key.toLowerCase() === "f" && document.fullscreenEnabled) {
    event.preventDefault();
    fullscreenAction();
    return;
  }
  if (mode !== "present") return;
  if (event.key === " " && event.target.closest("button, a, summary")) return;
  const directions = {
    ArrowRight: 1, ArrowDown: 1, PageDown: 1,
    ArrowLeft: -1, ArrowUp: -1, PageUp: -1,
    " ": event.shiftKey ? -1 : 1,
  };
  if (Object.hasOwn(directions, event.key)) {
    event.preventDefault();
    moveSlide(directions[event.key]);
  } else if (event.key === "Home" || event.key === "End") {
    event.preventDefault();
    const target = event.key === "Home" ? adjacentPresentationSlide(-1, 1) :
      adjacentPresentationSlide(slides.length, -1);
    if (target >= 0) navigate(target);
  }
});

viewport.addEventListener("touchstart", (event) => {
  if (event.touches.length !== 1) {
    swipeStart = null;
    return;
  }
  const point = event.touches[0];
  swipeStart = { x: point.clientX, y: point.clientY };
}, { passive: true });
viewport.addEventListener("touchend", (event) => {
  if (!swipeStart) return;
  const point = event.changedTouches[0];
  const dx = point.clientX - swipeStart.x;
  const dy = point.clientY - swipeStart.y;
  swipeStart = null;
  if (Math.abs(dx) >= 48 && Math.abs(dx) > Math.abs(dy) * 1.4) moveSlide(-Math.sign(dx));
}, { passive: true });
viewport.addEventListener("touchcancel", () => { swipeStart = null; });
