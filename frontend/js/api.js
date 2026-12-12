// AutoForge - shared API and UI helpers
const API = '/backend';

async function request(script, params = {}, options = {}) {
  const query = new URLSearchParams(params).toString();
  const res = await fetch(`${API}/${script}${query ? '?' + query : ''}`, options);
  const data = await res.json().catch(() => ({}));
  if (!res.ok) throw new Error(data.error || `Request failed (${res.status})`);
  return data;
}

const get = (script, params) => request(script, params);
const send = (script, payload = {}, params = {}) =>
  request(script, params, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(payload),
  });

const esc = (value) =>
  String(value ?? '').replace(/[&<>"']/g, (c) => `&#${c.charCodeAt(0)};`);
const money = (n) => '$' + Number(n || 0).toFixed(2);

const NAV = [
  ['Home', 'index.html'],
  ['Build', [
    ['vehicles.html', 'Vehicles'],
    ['parts.html', 'Parts'],
    ['build.html', 'Configurator'],
    ['blueprints.html', 'Blueprints'],
  ]],
  ['Services', [
    ['shops.html', 'Shops'],
    ['rentals.html', 'Rentals'],
    ['drivers.html', 'Drivers'],
  ]],
  ['Account', [
    ['orders.html', 'Orders'],
    ['dashboard.html', 'Dashboard'],
    ['admin.html', 'CSV import'],
    ['login.html', 'Profile'],
  ]],
];

async function nav(active) {
  const header = document.querySelector('header');
  header.innerHTML =
    `<a class="brand" href="index.html">Auto<span>Forge</span></a>` +
    `<nav>${NAV.map(([label, value]) => {
      if (typeof value === 'string') {
        return `<a href="${value}" class="${value === active ? 'on' : ''}">${label}</a>`;
      }
      const on = value.some(([href]) => href === active);
      return `<details class="menu">
        <summary class="${on ? 'on' : ''}">${label}</summary>
        <div class="menu-panel">${value.map(([href, text]) =>
          `<a href="${href}" class="${href === active ? 'on' : ''}">${text}</a>`).join('')}</div>
      </details>`;
    }).join('')}</nav>` +
    `<div class="who" id="who"></div>`;

  // One dropdown at a time, and close them when clicking elsewhere.
  header.querySelectorAll('details.menu').forEach((menu) => {
    menu.addEventListener('toggle', () => {
      if (!menu.open) return;
      header.querySelectorAll('details.menu[open]').forEach((other) => {
        if (other !== menu) other.open = false;
      });
    });
  });
  document.addEventListener('click', (e) => {
    if (!e.target.closest('details.menu')) {
      header.querySelectorAll('details.menu[open]').forEach((menu) => (menu.open = false));
    }
  });

  const who = header.querySelector('#who');
  try {
    const me = await get('auth.php', { action: 'me' });
    who.innerHTML = `<a href="login.html">${esc(me.username)} · ${me.reward_points} pts</a>`;
  } catch {
    who.innerHTML = `<a href="login.html" class="${active === 'login.html' ? 'on' : ''}">Sign in</a>`;
  }
}

function toast(message, isError = false) {
  let el = document.getElementById('toast');
  if (!el) {
    el = document.createElement('div');
    el.id = 'toast';
    document.body.appendChild(el);
  }
  el.textContent = message;
  el.className = isError ? 'show error' : 'show';
  clearTimeout(el.timer);
  el.timer = setTimeout(() => (el.className = ''), 3500);
}

function fail(err) {
  toast(err.message || String(err), true);
}

function table(rows, columns, empty = 'Nothing here yet.') {
  if (!rows.length) return `<p class="muted">${empty}</p>`;
  return `<div class="scroll"><table><thead><tr>${columns
    .map((c) => `<th>${c.label}</th>`)
    .join('')}</tr></thead><tbody>${rows
    .map(
      (row) =>
        `<tr>${columns
          .map((c) => `<td>${c.render ? c.render(row) : esc(row[c.key])}</td>`)
          .join('')}</tr>`,
    )
    .join('')}</tbody></table></div>`;
}

const formValues = (form) => Object.fromEntries(new FormData(form).entries());

const badge = (text, kind = '') =>
  `<span class="badge ${kind}">${esc(text)}</span>`;

async function requireLogin() {
  try {
    return await get('auth.php', { action: 'me' });
  } catch {
    localStorage.setItem('afterLogin', location.pathname + location.search);
    location.href = 'login.html';
    throw new Error('redirecting');
  }
}
