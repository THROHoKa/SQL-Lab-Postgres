"use strict";

const sqlLabEndpoint = "/api/slide-sql/run";
const sqlLabOnly = "Open this slide from SQL Lab to run a query.";
const rowLimit = 100;

class SqlLabError extends Error {}

async function sendSqlLabRequest(input) {
  if (!["http:", "https:"].includes(location.protocol)) {
    throw new SqlLabError(sqlLabOnly);
  }

  let response;
  try {
    response = await fetch(sqlLabEndpoint, {
      method: "POST",
      headers: { "Content-Type": "application/json", Accept: "application/json" },
      credentials: "same-origin",
      redirect: "error",
      signal: AbortSignal.timeout(8000),
      body: JSON.stringify(input),
    });
  } catch (error) {
    throw new SqlLabError(error.name === "TimeoutError"
      ? "SQL Lab timed out. Try running a shorter query."
      : "Could not reach SQL Lab. Open the slide from the lab and try again.");
  }

  if ([404, 405, 501].includes(response.status)) throw new SqlLabError(sqlLabOnly);
  const payload = await response.json().catch(() => null);
  if (!response.ok) {
    const message = typeof payload?.message === "string" ? payload.message.trim().slice(0, 300) : "";
    throw new SqlLabError(message || "SQL Lab could not run the query.");
  }

  return payload;
}

async function runSqlLabQuery(sql, dataset = "zoo") {
  const payload = await sendSqlLabRequest({ dataset, sql });
  const scalar = (value) => value === null || ["string", "number", "boolean"].includes(typeof value);
  const { columns, rows, truncated = false } = payload ?? {};
  if (
    !Array.isArray(columns) || !columns.length || !columns.every((column) => typeof column === "string") ||
    !Array.isArray(rows) || rows.length > rowLimit ||
    rows.some((row) => !Array.isArray(row) || row.length !== columns.length || !row.every(scalar)) ||
    typeof truncated !== "boolean"
  ) {
    throw new SqlLabError("SQL Lab returned an unexpected response.");
  }

  return { columns, rows, truncated };
}

function showSqlLabResult(container, { columns, rows }) {
  const table = document.createElement("table");
  const heading = table.createTHead().insertRow();
  for (const column of columns) {
    const cell = document.createElement("th");
    cell.scope = "col";
    cell.textContent = column;
    heading.append(cell);
  }

  const body = table.createTBody();
  for (const row of rows) {
    const entry = body.insertRow();
    for (const value of row) {
      const cell = entry.insertCell();
      cell.textContent = value === null ? "NULL" : String(value);
      if (value === null) cell.classList.add("sql-demo__null");
    }
  }
  container.replaceChildren(table);
}

document.addEventListener("submit", async (event) => {
  const form = event.target.closest("[data-sql-form]");
  if (!form) return;
  event.preventDefault();

  const editor = form.elements.sql;
  const run = form.querySelector('button[type="submit"]');
  const reset = form.querySelector('button[type="reset"]');
  if (run.disabled) return;
  const demo = form.closest(".sql-demo");
  const feedback = demo.querySelector("[data-sql-feedback]");
  const output = demo.querySelector("[data-sql-output]");
  const sql = editor.value.trim();

  feedback.removeAttribute("data-error");
  output.replaceChildren();
  if (!sql) {
    feedback.dataset.error = "";
    feedback.textContent = "Enter a SQL query first.";
    return;
  }

  run.disabled = reset.disabled = editor.readOnly = true;
  feedback.textContent = "Running in SQL Lab…";
  try {
    const result = await runSqlLabQuery(sql, form.dataset.sqlDataset);
    showSqlLabResult(output, result);
    const count = result.rows.length;
    feedback.textContent = result.truncated
      ? "Showing the first " + count + " rows."
      : count === 1 ? "1 row returned." : count + " rows returned.";
  } catch (error) {
    feedback.dataset.error = "";
    feedback.textContent = error instanceof SqlLabError ? error.message : "SQL Lab could not run the query.";
  } finally {
    run.disabled = reset.disabled = editor.readOnly = false;
  }
});

document.addEventListener("reset", (event) => {
  const form = event.target.closest("[data-sql-form]");
  if (!form) return;
  const demo = form.closest(".sql-demo");
  const examples = document.querySelectorAll("template[data-sql-example]");
  const key = form.dataset.sqlExample || "";
  const example = [...examples].find((template) => template.dataset.sqlExample === key)?.content;
  if (!example) return;
  const feedback = demo.querySelector("[data-sql-feedback]");
  feedback.removeAttribute("data-error");
  feedback.textContent = example.querySelector("[data-sql-feedback]").textContent;
  const table = example.querySelector("[data-sql-output] table");
  demo.querySelector("[data-sql-output]").replaceChildren(table.cloneNode(true));
});

document.addEventListener("keydown", (event) => {
  if (event.key !== "Enter" || !(event.ctrlKey || event.metaKey)) return;
  const form = event.target.closest("[data-sql-form]");
  if (!form) return;
  event.preventDefault();
  form.requestSubmit();
});
