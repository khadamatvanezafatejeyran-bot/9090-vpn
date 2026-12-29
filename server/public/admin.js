(() => {
  const tokenKey = '9090-admin-token';
  const notice = document.getElementById('notice');
  const loginPanel = document.getElementById('login-panel');
  const dashboard = document.getElementById('dashboard');
  const loginForm = document.getElementById('login-form');
  const serverForm = document.getElementById('server-form');
  const list = document.getElementById('server-list');
  const engine = serverForm.elements.engine;
  const protocol = document.getElementById('protocol');
  const countryForm = document.getElementById('country-form');
  const countryList = document.getElementById('country-list');
  const countrySelect = document.getElementById('server-country');
  let token = sessionStorage.getItem(tokenKey) || '';
  let servers = [];
  let countries = [];
  let editingCountryCode = '';

  function countryFlag(code) {
    return [...String(code || '').toUpperCase()].map((char) =>
      String.fromCodePoint(127397 + char.charCodeAt(0))).join('');
  }

  function renderCountryOptions(selected = '') {
    countrySelect.replaceChildren();
    for (const country of countries) {
      const option = document.createElement('option');
      option.value = country.countryCode;
      option.textContent = `${countryFlag(country.countryCode)} ${country.name} (${country.countryCode})`;
      countrySelect.append(option);
    }
    if (selected && countries.some((country) => country.countryCode === selected)) countrySelect.value = selected;
    if (!countries.length) {
      const option = document.createElement('option');
      option.value = '';
      option.textContent = 'ابتدا کشور اضافه کنید';
      countrySelect.append(option);
    }
  }

  function resetCountryForm() {
    countryForm.reset();
    countryForm.elements.enabled.checked = true;
    editingCountryCode = '';
    countryForm.elements.countryCode.disabled = false;
    countryForm.querySelector('button[type="submit"]').textContent = 'افزودن کشور';
    document.getElementById('cancel-country-edit').classList.add('hidden');
  }

  function editCountry(country) {
    editingCountryCode = country.countryCode;
    countryForm.elements.countryCode.value = country.countryCode;
    countryForm.elements.countryCode.disabled = true;
    countryForm.elements.name.value = country.name;
    countryForm.elements.enabled.checked = country.enabled;
    countryForm.querySelector('button[type="submit"]').textContent = 'ذخیره تغییرات';
    document.getElementById('cancel-country-edit').classList.remove('hidden');
    countryForm.scrollIntoView({ behavior: 'smooth', block: 'start' });
  }

  function renderCountries() {
    countryList.replaceChildren();
    renderCountryOptions(serverForm.elements.countryCode.value);
    if (!countries.length) {
      const empty = document.createElement('p');
      empty.className = 'hint';
      empty.textContent = 'هنوز کشوری ثبت نشده است.';
      countryList.append(empty);
      return;
    }
    for (const country of countries) {
      const card = document.createElement('article');
      card.className = 'country-card';
      const info = document.createElement('div');
      info.className = 'country-info';
      const flag = document.createElement('span');
      flag.className = 'country-flag';
      flag.textContent = countryFlag(country.countryCode);
      const name = document.createElement('strong');
      name.textContent = `${country.name} · ${country.countryCode}`;
      const count = document.createElement('small');
      count.textContent = `${country.serverCount} سرور · ${country.enabled ? 'فعال' : 'غیرفعال'}`;
      info.append(flag, name, count);
      const actions = document.createElement('div');
      actions.className = 'server-actions';
      const edit = document.createElement('button');
      edit.className = 'secondary';
      edit.textContent = 'ویرایش';
      edit.addEventListener('click', () => editCountry(country));
      const remove = document.createElement('button');
      remove.className = 'danger';
      remove.textContent = 'حذف';
      remove.addEventListener('click', async () => {
        if (!window.confirm(`کشور «${country.name}» حذف شود؟`)) return;
        try {
          await request(`/api/admin/countries/${encodeURIComponent(country.countryCode)}`, { method: 'DELETE' });
          await loadCountries();
          message('کشور حذف شد.');
        } catch (error) { message(error.message, true); }
      });
      actions.append(edit, remove);
      card.append(info, actions);
      countryList.append(card);
    }
  }

  async function loadCountries() {
    countries = await request('/api/admin/countries');
    renderCountries();
  }

  function message(text, isError = false) {
    notice.textContent = text;
    notice.classList.toggle('error', isError);
  }

  function showDashboard() {
    loginPanel.classList.toggle('hidden', Boolean(token));
    dashboard.classList.toggle('hidden', !token);
  }

  async function request(url, options = {}) {
    const headers = new Headers(options.headers || {});
    if (token) headers.set('Authorization', `Bearer ${token}`);
    if (options.body) headers.set('Content-Type', 'application/json');
    const response = await fetch(url, { ...options, headers, cache: 'no-store' });
    if (response.status === 401 && url !== '/api/admin/login') {
      token = '';
      sessionStorage.removeItem(tokenKey);
      showDashboard();
    }
    const payload = response.status === 204 ? null : await response.json().catch(() => null);
    if (!response.ok) throw new Error(payload?.error || `درخواست ناموفق بود (${response.status})`);
    return payload;
  }

  function updateProtocols() {
    const options = engine.value === 'wireguard'
      ? [['wireguard', 'WireGuard']]
      : [['vless', 'VLESS'], ['vmess', 'VMess'], ['trojan', 'Trojan'],
        ['shadowsocks', 'Shadowsocks'], ['socks', 'SOCKS'], ['hysteria', 'Hysteria'],
        ['hysteria2', 'Hysteria2'], ['xray-json', 'Xray JSON']];
    const previous = protocol.value;
    protocol.replaceChildren(...options.map(([value, label]) => {
      const option = document.createElement('option');
      option.value = value;
      option.textContent = label;
      return option;
    }));
    if (options.some(([value]) => value === previous)) protocol.value = previous;
  }

  function resetForm() {
    serverForm.reset();
    serverForm.elements.id.value = '';
    serverForm.elements.enabled.checked = true;
    document.getElementById('form-title').textContent = 'افزودن سرور';
    document.getElementById('cancel-edit').classList.add('hidden');
    updateProtocols();
  }

  function editServer(server) {
    serverForm.elements.id.value = server.id;
    serverForm.elements.name.value = server.name;
    serverForm.elements.countryCode.value = server.countryCode;
    engine.value = server.engine;
    updateProtocols();
    protocol.value = server.protocol;
    serverForm.elements.config.value = server.config;
    serverForm.elements.enabled.checked = server.enabled;
    document.getElementById('form-title').textContent = 'ویرایش سرور';
    document.getElementById('cancel-edit').classList.remove('hidden');
    serverForm.scrollIntoView({ behavior: 'smooth', block: 'start' });
  }

  function renderServers() {
    list.replaceChildren();
    if (servers.length === 0) {
      const empty = document.createElement('p');
      empty.className = 'hint';
      empty.textContent = 'هنوز سروری ثبت نشده است.';
      list.append(empty);
      return;
    }
    for (const server of servers) {
      const card = document.createElement('article');
      card.className = 'server-card';
      const head = document.createElement('div');
      head.className = 'server-head';
      const title = document.createElement('h3');
      title.textContent = server.name;
      const actions = document.createElement('div');
      actions.className = 'server-actions';
      const edit = document.createElement('button');
      edit.className = 'secondary';
      edit.textContent = 'ویرایش';
      edit.addEventListener('click', () => editServer(server));
      const remove = document.createElement('button');
      remove.className = 'danger';
      remove.textContent = 'حذف';
      remove.addEventListener('click', async () => {
        if (!window.confirm(`سرور «${server.name}» حذف شود؟`)) return;
        try {
          await request(`/api/admin/servers/${encodeURIComponent(server.id)}`, { method: 'DELETE' });
          await loadServers();
          message('سرور حذف شد.');
        } catch (error) {
          message(error.message, true);
        }
      });
      actions.append(edit, remove);
      head.append(title, actions);
      const meta = document.createElement('p');
      meta.className = 'meta';
      const country = countries.find((item) => item.countryCode === server.countryCode);
      meta.textContent = `${country ? countryFlag(country.countryCode) + ' ' + country.name + ' · ' : ''}${server.countryCode} · ${server.engine} · ${server.protocol} · ${server.enabled ? 'فعال' : 'غیرفعال'}`;
      card.append(head, meta);
      list.append(card);
    }
  }

  async function loadServers() {
    servers = await request('/api/admin/servers');
    renderServers();
  }

  loginForm.addEventListener('submit', async (event) => {
    event.preventDefault();
    const button = loginForm.querySelector('button');
    button.disabled = true;
    try {
      const result = await request('/api/admin/login', {
        method: 'POST',
        body: JSON.stringify({
          username: loginForm.elements.username.value,
          password: loginForm.elements.password.value,
        }),
      });
      token = result.token;
      sessionStorage.setItem(tokenKey, token);
      loginForm.reset();
      showDashboard();
      await loadCountries();
      await loadServers();
      message('وارد شدید.');
    } catch (error) {
      message(error.message, true);
    } finally {
      button.disabled = false;
    }
  });

  serverForm.addEventListener('submit', async (event) => {
    event.preventDefault();
    const button = serverForm.querySelector('button[type="submit"]');
    button.disabled = true;
    const id = serverForm.elements.id.value;
    const payload = {
      name: serverForm.elements.name.value,
      countryCode: serverForm.elements.countryCode.value,
      engine: engine.value,
      protocol: protocol.value,
      config: serverForm.elements.config.value,
      enabled: serverForm.elements.enabled.checked,
    };
    try {
      await request(id ? `/api/admin/servers/${encodeURIComponent(id)}` : '/api/admin/servers', {
        method: id ? 'PUT' : 'POST',
        body: JSON.stringify(payload),
      });
      resetForm();
      await loadServers();
      message('سرور به‌صورت امن ذخیره شد.');
    } catch (error) {
      message(error.message, true);
    } finally {
      button.disabled = false;
    }
  });

  countryForm.addEventListener('submit', async (event) => {
    event.preventDefault();
    const button = countryForm.querySelector('button[type="submit"]');
    button.disabled = true;
    const code = countryForm.elements.countryCode.value.trim().toUpperCase();
    const payload = { name: countryForm.elements.name.value.trim(), enabled: countryForm.elements.enabled.checked };
    try {
      await request(editingCountryCode
        ? `/api/admin/countries/${encodeURIComponent(editingCountryCode)}`
        : '/api/admin/countries', {
        method: editingCountryCode ? 'PUT' : 'POST',
        body: JSON.stringify({ ...payload, countryCode: code }),
      });
      const wasEditing = Boolean(editingCountryCode);
      resetCountryForm();
      await loadCountries();
      await loadServers();
      message(wasEditing ? 'اطلاعات کشور بروزرسانی شد.' : 'کشور اضافه شد.');
    } catch (error) { message(error.message, true); }
    finally { button.disabled = false; }
  });

  document.getElementById('cancel-country-edit').addEventListener('click', resetCountryForm);
  document.getElementById('refresh-countries').addEventListener('click', () =>
    loadCountries().then(() => message('فهرست کشورها بروزرسانی شد.')).catch((error) => message(error.message, true)));
  document.getElementById('cancel-edit').addEventListener('click', resetForm);
  document.getElementById('logout').addEventListener('click', () => {
    token = '';
    servers = [];
    sessionStorage.removeItem(tokenKey);
    showDashboard();
    renderServers();
    message('از پنل خارج شدید.');
  });
  engine.addEventListener('change', updateProtocols);
  updateProtocols();
  showDashboard();
  if (token) loadCountries().then(() => loadServers()).catch((error) => message(error.message, true));
})();
