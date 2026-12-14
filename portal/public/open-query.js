'use strict';

async function openExercise() {
  const status = document.querySelector('#query-status');
  const download = document.querySelector('#download');
  const material = location.pathname.slice('/open-in-dbgate/'.length);
  download.href = '/materials/' + material;
  download.hidden = false;

  try {
    const response = await fetch('/api/materials/' + material);
    if (!response.ok) throw new Error('Exercise unavailable');
    const { dbgatePort, database, title, sql } = await response.json();
    const destination = new URL(location.origin);
    destination.port = dbgatePort;
    // DbGate's shared-tab format restores editor text and its connection on startup.
    const tab = {
      title,
      icon: 'img sql-file',
      tabComponent: 'QueryTab',
      props: { conid: 'course', database },
      tabdata: { editor: sql }
    };
    destination.hash = 'tabdata=' + encodeURIComponent(JSON.stringify(tab));
    location.replace(destination.href);
  } catch {
    status.textContent = 'Could not open this exercise. Try downloading the SQL file.';
  }
}

openExercise();
