"use strict";

const triggerSnapshots = new WeakMap();
const productColumns = ["Product ID", "Product name", "Price"];
const snapshotColumns = { products: productColumns, audit: ["Product ID"],
  inserted: productColumns, deleted: productColumns };

function resetTriggerDemo(demo) {
  const example = document.querySelector("template[data-trigger-demo='" + demo.dataset.triggerDemo + "']");
  demo.replaceChildren(example.content.querySelector("[data-trigger-demo]").cloneNode(true).children[0]);
}

function showTriggerSnapshot(demo, snapshots) {
  for (const output of demo.querySelectorAll("[data-trigger-output]")) {
    const key = output.dataset.triggerOutput;
    showSqlLabResult(output, { columns: snapshotColumns[key], rows: snapshots[key] });
    output.closest("section").querySelector("[data-row-count]").textContent =
      snapshots[key].length + (snapshots[key].length === 1 ? " row" : " rows");
  }
}

document.addEventListener("click", async event => {
  const button = event.target.closest("button[data-trigger-action]");
  if (!button) return;
  const demo = button.closest("[data-trigger-demo]");
  const feedback = demo.querySelector("[data-trigger-feedback]");
  const read = demo.querySelector("[data-trigger-action='select']");
  const action = button.dataset.triggerAction;

  feedback.removeAttribute("data-error");
  if (action === "reset") {
    triggerSnapshots.delete(demo);
    resetTriggerDemo(demo);
    return;
  }
  if (action === "select") {
    const snapshot = triggerSnapshots.get(demo);
    if (!snapshot) return;
    showTriggerSnapshot(demo, snapshot.results);
    feedback.textContent = snapshot.enabled
      ? "SELECT returned the new product and its audit row."
      : "SELECT returned the new product. The audit table is empty.";
    return;
  }

  const mode = demo.querySelector("[data-trigger-mode]");
  const enabled = !mode || mode.value === "enabled";
  const controls = [...demo.querySelectorAll("button, select")];
  const disabled = controls.map(control => control.disabled);
  for (const control of controls) control.disabled = true;
  feedback.textContent = "Running in SQL Lab…";
  try {
    const result = await sendSqlLabRequest({ dataset: "advanced-sql-trigger",
      action: demo.dataset.triggerDemo, enabled });
    for (const [key, columns] of Object.entries(snapshotColumns)) {
      if (!Array.isArray(result?.[key]) || result[key].some(row =>
        !Array.isArray(row) || row.length !== columns.length ||
        row.some(value => !["string", "number"].includes(typeof value)))) {
        throw new SqlLabError("SQL Lab returned an unexpected trigger result.");
      }
    }
    triggerSnapshots.set(demo, { results: result, enabled });
    if (read) {
      feedback.textContent = "INSERT ran with the trigger " + mode.value + ". Run SELECT to see its effect.";
    } else {
      showTriggerSnapshot(demo, result);
      feedback.textContent = "Live result from SQL Server. The demo has been rolled back.";
    }
  } catch (error) {
    triggerSnapshots.delete(demo);
    feedback.dataset.error = "";
    feedback.textContent = error instanceof SqlLabError ? error.message : "SQL Lab could not run the trigger example.";
  } finally {
    controls.forEach((control, index) => { control.disabled = disabled[index]; });
    if (read) read.disabled = !triggerSnapshots.has(demo);
  }
});

document.addEventListener("change", event => {
  const mode = event.target.closest("[data-trigger-mode]");
  if (!mode) return;
  const demo = mode.closest("[data-trigger-demo]");
  const statement = demo.querySelector("[data-trigger-statement]");
  highlightSqlCode(statement, mode.value === "enabled"
    ? "ALTER TABLE trigger_products ENABLE TRIGGER audit_new_product;"
    : "ALTER TABLE trigger_products DISABLE TRIGGER audit_new_product;");
});

document.addEventListener("submit", event => {
  const exercise = event.target.closest("[data-abc-match]");
  if (!exercise) return;
  event.preventDefault();
  const selectors = [...exercise.querySelectorAll("select")];
  for (const select of selectors) {
    if (select.value === select.name) select.dataset.correct = "";
    else select.removeAttribute("data-correct");
  }
  const score = selectors.filter(select => select.hasAttribute("data-correct")).length;
  exercise.querySelector("output").textContent = score === selectors.length
    ? "All roles match. Run the helper calls on the next slides."
    : score + " of " + selectors.length + " roles match. Try again.";
});

document.addEventListener("reset", event => {
  const exercise = event.target.closest("[data-abc-match]");
  if (!exercise) return;
  for (const select of exercise.querySelectorAll("[data-correct]")) select.removeAttribute("data-correct");
  exercise.querySelector("output").textContent = "";
});

// Match the example's calendar-year calculation before the player clones the template.
const year = new Date().getFullYear();
for (const template of document.querySelectorAll("template[data-sql-example]")) {
  for (const cell of template.content.querySelectorAll("[data-model-year]")) {
    cell.textContent = String(year - Number(cell.dataset.modelYear));
  }
}
